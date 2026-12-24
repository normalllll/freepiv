import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'login_logic.dart';
import 'session_key.dart';

import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:freepiv/core/downloads/download_file_system.dart';
import 'package:freepiv/core/downloads/download_manager.dart';
import 'package:freepiv/core/downloads/download_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freepiv/app/drafts.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/services/app_settings_providers.dart';
import 'package:freepiv/core/utils/text_format.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/error.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/fanbox.dart';

part 'logic.g.dart';

@Riverpod(keepAlive: true)
Future<Box<String>> fanboxStore(Ref ref) => Hive.openBox<String>('fanbox');

class FanboxSignedOut implements Exception {}

/// One quiet second try for a lost connection or a FANBOX server error. An
/// answer such as a denial, a missing post or an unreadable one would be the
/// same again, so it shows at once and waits for the reader to retry.
Duration? fanboxRetry(int retryCount, Object error) => switch (error) {
  _ when retryCount > 0 => null,
  PixivError(kind: PixivErrorKind.httpClient) => const Duration(seconds: 1),
  PixivError(:final status?) when status >= 500 => const Duration(seconds: 1),
  _ => null,
};

@riverpod
class FanboxOperation extends _$FanboxOperation {
  /// An operation of another FANBOX session neither holds this one up nor
  /// reports here.
  @override
  Future<void> build(String scope) async {
    ref.watch(fanboxSessionLifeProvider);
  }

  Future<bool> run(Future<void> Function() operation) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    try {
      await operation();
      if (ref.mounted) state = const AsyncData(null);
      return true;
    } catch (error, stack) {
      if (ref.mounted) state = AsyncError(error, stack);
      return false;
    }
  }
}

/// The key a session registers with FANBOX and the account it does so for. A
/// secret, kept beside the session and only ever sent as signatures.
class FanboxStoredKey {
  const FanboxStoredKey({required this.key, required this.userId, this.registered = false});

  final String key;
  final String userId;

  /// Whether FANBOX is known to have taken it.
  final bool registered;

  FanboxStoredKey get taken => FanboxStoredKey(key: key, userId: userId, registered: true);
}

/// What signing in on FANBOX's page in the app allows the session: having a
/// key of its own, once FANBOX asks for one.
class FanboxBrowserAccess {
  const FanboxBrowserAccess({this.key});

  final FanboxStoredKey? key;
}

/// The stored FANBOX session and what goes with it: the only place either is
/// kept. The key belongs to one session of one account; another sign-in and
/// signing out drop it.
@Riverpod(keepAlive: true)
class FanboxSession extends _$FanboxSession {
  static const _sessionKey = 'session';
  static const _accessKey = 'session_access';

  int _revision = 0;

  /// The session each replaced one goes back to.
  final _signedInAs = <String, String>{};
  Object _signIn = Object();

  @override
  Future<String?> build() async => (await ref.watch(fanboxStoreProvider.future)).get(_sessionKey);

  /// The sign-in under way, another object after each sign-in and sign-out.
  /// What began in one must not store anything in the next.
  Object get signInToken => _signIn;

  /// The session [session] was signed in as: itself, unless FANBOX has
  /// replaced it since.
  String signedInAs(String session) => _signedInAs[session] ?? session;

  /// What the current session's sign-in allows it; null when it was not made
  /// on FANBOX's page in the app.
  Future<FanboxBrowserAccess?> browserAccess() async {
    final store = await ref.read(fanboxStoreProvider.future);
    final stored = store.get(_accessKey);
    if (stored == null) return null;
    try {
      final json = jsonDecode(stored) as Map<String, Object?>;
      if (json['session'] != store.get(_sessionKey)) return null;
      return FanboxBrowserAccess(
        key: json['key'] == null
            ? null
            : FanboxStoredKey(key: json['key']! as String, userId: json['userId']! as String, registered: json['registered']! as bool),
      );
    } catch (_) {
      return null;
    }
  }

  /// Keeps [access] with the current session, or drops what it has; false
  /// when that is no longer the sign-in [signIn].
  Future<bool> storeBrowserAccess(FanboxBrowserAccess? access, {required Object signIn}) async {
    final store = await ref.read(fanboxStoreProvider.future);
    final session = store.get(_sessionKey);
    if (!ref.mounted || !identical(signIn, _signIn) || session == null) return false;
    await (access == null ? store.delete(_accessKey) : store.put(_accessKey, _accessJson(session, access)));
    return true;
  }

  /// Goes on with [session], which FANBOX replaced the current one with; the
  /// key and what was begun stay. False when that is no longer the sign-in
  /// [signIn].
  Future<bool> replaceWith(String session, {required Object signIn}) async {
    final store = await ref.read(fanboxStoreProvider.future);
    final access = await browserAccess();
    final current = store.get(_sessionKey);
    if (!ref.mounted || !identical(signIn, _signIn) || current == null) return false;
    _signedInAs[session] = signedInAs(current);
    final write = store.putAll({_sessionKey: session, if (access != null) _accessKey: _accessJson(session, access)});
    state = AsyncData(session);
    await write;
    return true;
  }

  static String _accessJson(String session, FanboxBrowserAccess access) => jsonEncode({
    'session': session,
    if (access.key case final key?) ...{'userId': key.userId, 'key': key.key, 'registered': key.registered},
  });

  void _endSignIn() {
    _signIn = Object();
    _signedInAs.clear();
  }

  /// Signs in with [input], a session or its file. [inBrowser] says it comes
  /// from a sign-in just made on FANBOX's page in the app.
  Future<bool> signIn(String input, {bool Function()? canCommit, bool inBrowser = false}) async {
    final revision = ++_revision;
    var session = input.trim();
    if (session.startsWith('{')) {
      final json = jsonDecode(session) as Map<String, Object?>;
      session = (json['session_id'] ?? json['session']) as String? ?? '';
    }
    if (session.startsWith('FANBOXSESSID=')) session = session.substring('FANBOXSESSID='.length);
    final api = ref.read(fanboxClientProvider)(session, ref.read(proxySettingsProvider));
    try {
      await api.validateSession();
      final store = await ref.read(fanboxStoreProvider.future);
      if (!ref.mounted || revision != _revision || canCommit?.call() == false) return false;
      final another = session != store.get(_sessionKey);
      if (another) {
        _endSignIn();
        unawaited(store.delete(_accessKey));
      }
      await store.putAll({
        _sessionKey: session,
        if (inBrowser && (another || !store.containsKey(_accessKey))) _accessKey: _accessJson(session, const FanboxBrowserAccess()),
      });
      if (ref.mounted && revision == _revision) state = AsyncData(session);
      return ref.mounted && revision == _revision;
    } finally {
      api.dispose();
    }
  }

  Future<void> signOut() async {
    ++_revision;
    await ref.read(fanboxWebLoginProvider.notifier).clearBrowser(() async {
      final store = await ref.read(fanboxStoreProvider.future);
      _endSignIn();
      await store.deleteAll([_sessionKey, _accessKey]);
      if (ref.mounted) state = const AsyncData(null);
    });
  }
}

/// One FANBOX session, from signing in to signing out or switching: what is
/// tied to the session rather than to the Pixiv account, such as drafts and
/// operations under way, lives as long as it does. Signing in to FANBOX
/// again, as anyone, starts a new one; a session FANBOX replaces does not.
class FanboxSessionLife {
  /// Drafts written in this session.
  final drafts = AppDrafts();
}

final fanboxSessionLifeProvider = Provider<FanboxSessionLife>((ref) {
  final sessions = ref.watch(fanboxSessionProvider.notifier);
  ref.watch(
    fanboxSessionProvider.select(
      (session) => switch (session.value) {
        final value? => sessions.signedInAs(value),
        null => null,
      },
    ),
  );
  return FanboxSessionLife();
});

/// Makes the client of one session.
final fanboxClientProvider = Provider<FanboxApi Function(String session, AppProxySettings proxy)>(
  (ref) =>
      (session, proxy) => FanboxApi(session: session, proxy: proxy.activeUrl, language: LocaleSettings.currentLocale.languageTag, acceptInvalidCerts: false),
);

@riverpod
Future<FanboxApi> fanboxApi(Ref ref) async {
  final proxy = ref.watch(proxySettingsProvider);
  await ref.read(fanboxSessionProvider.future);
  if (!ref.mounted) throw FanboxSignedOut();
  // Not the session itself: one FANBOX replaces goes on in the same client.
  ref.watch(fanboxSessionLifeProvider);
  final session = ref.read(fanboxSessionProvider).value;
  if (session == null) throw FanboxSignedOut();
  final api = ref.read(fanboxClientProvider)(session, proxy);
  ref.onDispose(api.dispose);
  return api;
}

enum FanboxSection {
  home,
  supporting,
  following,
  recommended,
  pixiv,
  plans,
  searchCreators,
  searchTags,
  tag,
  creatorPosts,
  creatorPlans,
  notices,
  messages,
  bookmarks,
}

typedef FanboxLocation = ({FanboxSection section, String creatorId, String query});

sealed class FanboxEntry {
  const FanboxEntry();
}

class FanboxPostEntry extends FanboxEntry {
  const FanboxPostEntry(this.post);
  final FanboxPost post;
}

/// A post saved in the local bookmarks, loaded on its own when shown.
class FanboxBookmarkEntry extends FanboxEntry {
  const FanboxBookmarkEntry(this.postId);
  final String postId;
}

class FanboxCreatorEntry extends FanboxEntry {
  const FanboxCreatorEntry(this.creator);
  final FanboxCreator creator;
}

class FanboxPlanEntry extends FanboxEntry {
  const FanboxPlanEntry(this.plan);
  final FanboxPlan plan;
}

class FanboxTagEntry extends FanboxEntry {
  const FanboxTagEntry(this.tag);
  final FanboxTag tag;
}

class FanboxNoticeEntry extends FanboxEntry {
  const FanboxNoticeEntry(this.notice);
  final FanboxNotice notice;
}

class FanboxCollection {
  const FanboxCollection(this.entries, {this.nextUrl, this.nextPage, this.loadingMore = false, this.error});
  final List<FanboxEntry> entries;
  final String? nextUrl;
  final int? nextPage;
  final bool loadingMore;
  final Object? error;
  bool get hasMore => nextUrl != null || nextPage != null;
}

@Riverpod(keepAlive: true)
class FanboxBrowseSelection extends _$FanboxBrowseSelection {
  @override
  FanboxLocation build() => (section: FanboxSection.home, creatorId: '', query: '');
  void select(FanboxLocation location) => state = location;
}

@Riverpod(retry: fanboxRetry)
class FanboxBrowse extends _$FanboxBrowse {
  int _revision = 0;
  @override
  Future<FanboxCollection> build(FanboxLocation location) async {
    final retention = ref.keepAlive();
    Timer? expiry;
    ref.onCancel(() => expiry = Timer(const Duration(minutes: 10), retention.close));
    ref.onResume(() => expiry?.cancel());
    ref.onDispose(() => expiry?.cancel());

    ++_revision;
    if (location.section == FanboxSection.bookmarks) {
      // Each bookmark loads in its own row (fanboxPostProvider), so a slow or
      // removed post holds up or fails only that row.
      final ids = await ref.watch(fanboxBookmarksProvider.future);
      return FanboxCollection(List.unmodifiable([for (final id in ids) FanboxBookmarkEntry(id)]));
    }
    return fanboxRead(ref, (api) => _fetch(api, location, null, 1));
  }

  Future<void> loadMore() async {
    // A failed refresh keeps the pages there were, and they go on.
    final current = state.isLoading ? null : state.value;
    if (current == null || current.loadingMore || !current.hasMore) return;
    final revision = _revision;
    state = AsyncData(FanboxCollection(current.entries, nextUrl: current.nextUrl, nextPage: current.nextPage, loadingMore: true));
    try {
      final next = await fanboxRead(ref, watch: false, (api) => _fetch(api, location, current.nextUrl, current.nextPage ?? 1));
      if (!ref.mounted || revision != _revision) return;
      final seen = <String>{};
      final entries = [...current.entries, ...next.entries].where((e) => seen.add(_key(e))).toList(growable: false);
      state = AsyncData(
        FanboxCollection(
          entries,
          nextUrl: next.nextUrl == current.nextUrl ? null : next.nextUrl,
          nextPage: next.nextPage == current.nextPage ? null : next.nextPage,
        ),
      );
    } catch (error) {
      if (ref.mounted && revision == _revision) {
        state = AsyncData(FanboxCollection(current.entries, nextUrl: current.nextUrl, nextPage: current.nextPage, error: error));
      }
    }
  }

  String _key(FanboxEntry entry) => switch (entry) {
    FanboxPostEntry(:final post) => 'post:${post.id}',
    FanboxBookmarkEntry(:final postId) => 'post:$postId',
    FanboxCreatorEntry(:final creator) => 'creator:${creator.creatorId}',
    FanboxPlanEntry(:final plan) => 'plan:${plan.id}',
    FanboxTagEntry(:final tag) => 'tag:${tag.name}',
    FanboxNoticeEntry(:final notice) => 'notice:${notice.id}',
  };

  Future<FanboxCollection> _fetch(FanboxApi api, FanboxLocation location, String? cursor, int page) async {
    // A search without words is refused by FANBOX; a link can still ask for one.
    if (location.section case FanboxSection.searchCreators || FanboxSection.searchTags when location.query.trim().isEmpty) return const FanboxCollection([]);
    switch (location.section) {
      case FanboxSection.home:
      case FanboxSection.supporting:
      case FanboxSection.creatorPosts:
      case FanboxSection.tag:
        final feed = switch (location.section) {
          FanboxSection.supporting => const FanboxFeed.supporting(),
          FanboxSection.creatorPosts => FanboxFeed.creator(creatorId: location.creatorId),
          FanboxSection.tag => FanboxFeed.tag(tag: location.query, creatorId: location.creatorId.isEmpty ? null : location.creatorId, page: page),
          _ => const FanboxFeed.home(),
        };
        final result = cursor == null ? await api.getPosts(feed: feed) : await api.getNextPosts(url: cursor);
        return FanboxCollection(result.posts.map(FanboxPostEntry.new).toList(growable: false), nextUrl: result.nextUrl, nextPage: result.nextPage);
      case FanboxSection.following:
      case FanboxSection.recommended:
      case FanboxSection.pixiv:
        final list = switch (location.section) {
          FanboxSection.following => FanboxCreatorList.following,
          FanboxSection.pixiv => FanboxCreatorList.pixiv,
          _ => FanboxCreatorList.recommended,
        };
        return FanboxCollection((await api.getCreators(list: list)).map(FanboxCreatorEntry.new).toList(growable: false));
      case FanboxSection.searchCreators:
        final result = await api.searchCreators(keyword: location.query, page: page);
        return FanboxCollection(result.creators.map(FanboxCreatorEntry.new).toList(growable: false), nextPage: result.nextPage);
      case FanboxSection.searchTags:
        return FanboxCollection(_named(await api.searchTags(keyword: location.query)).map(FanboxTagEntry.new).toList(growable: false));
      case FanboxSection.plans:
      case FanboxSection.creatorPlans:
        return FanboxCollection(
          (await api.getPlans(creatorId: location.section == FanboxSection.plans ? null : location.creatorId)).map(FanboxPlanEntry.new).toList(growable: false),
        );
      case FanboxSection.notices:
        final result = cursor == null ? await api.getNotices() : await api.getNextNotices(url: cursor);
        return FanboxCollection(result.notices.map(FanboxNoticeEntry.new).toList(growable: false), nextUrl: result.nextUrl);
      case FanboxSection.messages:
        return FanboxCollection((await api.getMessages()).map(FanboxNoticeEntry.new).toList(growable: false));
      case FanboxSection.bookmarks:
        return const FanboxCollection([]);
    }
  }
}

/// The tags that have a name to show and open. An answer that names none of
/// its tags is one that could not be read, not an empty one.
List<FanboxTag> _named(List<FanboxTag> tags) {
  final named = [
    for (final tag in tags)
      if (tag.name.trim().isNotEmpty) tag,
  ];
  if (named.isEmpty && tags.isNotEmpty) throw const FormatException('FANBOX tags without names');
  return named;
}

/// A loaded post stays for ten minutes after nothing shows it, like the
/// collections, so a bookmark row scrolled back into view is not fetched again.
/// A failed load is dropped as soon as nothing shows it, unless FANBOX waits
/// for the session's key: until the reader does something about that, another
/// request would only be refused again.
@Riverpod(retry: fanboxRetry)
Future<FanboxPost> fanboxPost(Ref ref, String id) async {
  final retention = ref.keepAlive();
  Timer? expiry;
  ref.onCancel(() => expiry = Timer(const Duration(minutes: 10), retention.close));
  ref.onResume(() => expiry?.cancel());
  ref.onDispose(() => expiry?.cancel());
  try {
    final post = await fanboxRead(ref, (api) => api.getPost(postId: id));
    if (ref.mounted) ref.read(fanboxSavedPostsProvider.notifier).describe(post).ignore();
    return post;
  } catch (error) {
    if (FanboxRefusal.of(error)?.concernsKey != true) retention.close();
    rethrow;
  }
}

@Riverpod(retry: fanboxRetry)
Future<FanboxCreator> fanboxCreator(Ref ref, String id) => fanboxRead(ref, (api) => api.getCreator(creatorId: id));
@Riverpod(retry: fanboxRetry)
Future<List<FanboxPlan>> fanboxPlans(Ref ref, String creatorId) => fanboxRead(ref, (api) => api.getPlans(creatorId: creatorId));
@Riverpod(retry: fanboxRetry)
Future<List<FanboxTag>> fanboxTags(Ref ref, String creatorId) async => _named(await fanboxRead(ref, (api) => api.getCreatorTags(creatorId: creatorId)));
@Riverpod(retry: fanboxRetry)
Future<FanboxSupport> fanboxSupport(Ref ref, String creatorId) => fanboxRead(ref, (api) => api.getCreatorSupport(creatorId: creatorId));
@riverpod
Future<Uint8List> fanboxMedia(Ref ref, String url) async => (await ref.watch(fanboxApiProvider.future)).getMediaBytes(url: url);

@Riverpod(retry: fanboxRetry)
class FanboxComments extends _$FanboxComments {
  bool _loading = false;
  @override
  Future<FanboxCommentPage> build(String postId) => fanboxRead(ref, (api) => api.getComments(postId: postId));
  Future<void> loadMore() async {
    // A failed refresh keeps the comments there were, and they go on.
    final current = state.isLoading ? null : state.value;
    final url = current?.nextUrl;
    if (_loading || current == null || url == null) return;
    _loading = true;
    try {
      final next = await fanboxRead(ref, watch: false, (api) => api.getNextComments(url: url));
      if (ref.mounted && !state.isLoading && identical(state.value, current)) {
        state = AsyncData(FanboxCommentPage(comments: [...current.comments, ...next.comments], nextUrl: next.nextUrl, canComment: next.canComment));
      }
    } finally {
      _loading = false;
    }
  }
}

@Riverpod(keepAlive: true)
class FanboxBookmarks extends _$FanboxBookmarks {
  Future<void> _pending = Future.value();
  @override
  Future<List<String>> build() async {
    final store = await ref.watch(fanboxStoreProvider.future);
    return (jsonDecode(store.get('bookmarks', defaultValue: '[]')!) as List<Object?>).cast<String>();
  }

  /// Saves [post], or removes it when it is saved.
  Future<void> toggle(FanboxPost post) => _change((current) {
    if (current.contains(post.id)) return _without(current, post.id);
    return [post.id, ...current];
  }, then: () => ref.read(fanboxSavedPostsProvider.notifier).describe(post));

  /// Removes a saved post, which need not have loaded.
  Future<void> remove(String id) => _change((current) => _without(current, id), then: () => ref.read(fanboxSavedPostsProvider.notifier).forget(id));

  List<String> _without(List<String> ids, String id) => [
    for (final other in ids)
      if (other != id) other,
  ];

  Future<void> _change(List<String> Function(List<String> current) change, {required Future<void> Function() then}) {
    final next = _pending.then((_) async {
      final changed = change(await future);
      final store = await ref.read(fanboxStoreProvider.future);
      await store.put('bookmarks', jsonEncode(changed));
      if (!ref.mounted) return;
      state = AsyncData(List.unmodifiable(changed));
      then().ignore();
    });
    _pending = next.catchError((Object _) {});
    return next;
  }
}

/// What a saved post was called when it was last seen, for its row while the
/// post itself cannot load.
class FanboxSavedPost {
  const FanboxSavedPost({required this.title, required this.creatorId, required this.creatorName});

  FanboxSavedPost.of(FanboxPost post) : title = post.title, creatorId = post.creatorId, creatorName = post.user.name;

  FanboxSavedPost.fromJson(Map<String, Object?> json)
    : title = json['title']! as String,
      creatorId = json['creatorId']! as String,
      creatorName = json['creatorName']! as String;

  final String title;
  final String creatorId;
  final String creatorName;

  Map<String, Object?> toJson() => {'title': title, 'creatorId': creatorId, 'creatorName': creatorName};
}

/// The names of the saved posts by post id, kept beside [FanboxBookmarks]. A
/// post saved before names were kept has none until it loads once.
@Riverpod(keepAlive: true)
class FanboxSavedPosts extends _$FanboxSavedPosts {
  static const _key = 'bookmark_names';

  @override
  Future<Map<String, FanboxSavedPost>> build() async {
    final store = await ref.watch(fanboxStoreProvider.future);
    final json = jsonDecode(store.get(_key, defaultValue: '{}')!) as Map<String, Object?>;
    return {for (final MapEntry(:key, :value) in json.entries) key: FanboxSavedPost.fromJson(value! as Map<String, Object?>)};
  }

  /// Keeps [post]'s name when it is saved, and drops it when it is not.
  Future<void> describe(FanboxPost post) async {
    final saved = (await ref.read(fanboxBookmarksProvider.future)).contains(post.id);
    if (!saved) return forget(post.id);
    final known = (await future)[post.id];
    if (known != null && known.title == post.title && known.creatorId == post.creatorId && known.creatorName == post.user.name) return;
    await _store((names) => {...names, post.id: FanboxSavedPost.of(post)});
  }

  Future<void> forget(String id) async {
    if ((await future).containsKey(id)) await _store((names) => {...names}..remove(id));
  }

  Future<void> _store(Map<String, FanboxSavedPost> Function(Map<String, FanboxSavedPost> names) change) async {
    final store = await ref.read(fanboxStoreProvider.future);
    if (!ref.mounted) return;
    final names = change(state.requireValue);
    state = AsyncData(names);
    await store.put(_key, jsonEncode(names));
  }
}

/// A creator being collected for download, with the posts read so far and
/// when the download was asked for.
typedef FanboxCollecting = ({FanboxCreatorSource source, int posts, DateTime startedAt});

bool _isFanboxHost(String host) => host == 'fanbox.cc' || host.endsWith('.fanbox.cc');

/// The headers a FANBOX download needs from the session (see
/// DownloadSessionHeaders): the stored session's cookie, for files on
/// FANBOX's own hosts, read each time a download starts.
Future<Map<String, String>> fanboxDownloadSessionHeaders(DownloadJob job) async {
  if (!_isFanboxHost(job.url.host)) return const {};
  final session = (await Hive.openBox<String>('fanbox')).get('session');
  if (session == null) throw DownloadException(t.fanbox.sessionExpired);
  return {'Cookie': 'FANBOXSESSID=$session'};
}

/// FANBOX downloads, run by the download manager like every other download.
///
/// Downloading a creator whole first collects their posts page by page,
/// queueing each post's files as soon as the post is read. The state is the
/// creators still being collected, by creator id, with how many posts were
/// read so far.
@Riverpod(keepAlive: true)
class FanboxDownloads extends _$FanboxDownloads {
  final _stopRequested = <String>{};
  int _sessionRevision = 0;

  @override
  Map<String, FanboxCollecting> build() {
    ref.listen(fanboxSessionProvider, (previous, next) {
      final sessions = ref.read(fanboxSessionProvider.notifier);
      String? signedInAs(String? session) => session == null ? null : sessions.signedInAs(session);
      if (previous?.hasValue == true && next.hasValue && signedInAs(previous?.value) != signedInAs(next.value)) {
        // Another account, or none: what the old session asked for stops.
        _sessionRevision++;
        unawaited(_cancelActiveDownloads());
      }
    });
    return const {};
  }

  /// Queues every image and file of [post]; returns how many were queued,
  /// none when all of them already are.
  Future<int> downloadPost(FanboxPost post, {required FanboxPostSource source}) => _enqueue(_postJobs(post, source: source));

  /// Downloads one image or attachment shown under [source]; completes once
  /// it is saved.
  Future<DownloadedFile> downloadFile({required String url, required String filename, required DownloadSource source, bool image = true}) {
    final uri = Uri.parse(url);
    return downloadManager.download(
      origin: ContentFile.of(uri),
      source: source,
      url: uri,
      filename: filename,
      networkOptions: _requestOptions,
      validation: image ? _imageValidation : const DownloadValidationOptions(),
      thumbnailUrl: image ? url : null,
    );
  }

  /// Collects every post of [source]'s creator that the session can read
  /// and queues its files, each under its post; returns how many were queued.
  /// Does nothing while the creator is already being collected.
  Future<int> downloadCreator(FanboxCreatorSource source) async {
    final creatorId = source.creatorId;
    if (state.containsKey(creatorId)) return 0;
    final revision = _sessionRevision;
    _stopRequested.remove(creatorId);
    final startedAt = DateTime.now();
    _setCollected(source, 0, startedAt);
    var queued = 0;
    var posts = 0;
    bool stopped() => !ref.mounted || _stopRequested.contains(creatorId) || revision != _sessionRevision;
    try {
      Future<T> read<T>(Future<T> Function(FanboxApi api) request) => fanboxRead(ref, watch: false, request);
      for (final url in await read((api) => api.getCreatorPostPages(creatorId: creatorId))) {
        if (stopped()) break;
        final page = await read((api) => api.getNextPosts(url: url));
        for (final summary in page.posts) {
          if (stopped()) break;
          if (summary.isRestricted) continue;
          final post = await read((api) => api.getPost(postId: summary.id));
          if (stopped()) break;
          queued += await _enqueue(
            _postJobs(
              post,
              source: source,
              part: DownloadPart(id: post.id, title: post.title),
            ),
          );
          _setCollected(source, ++posts, startedAt);
        }
      }
      return queued;
    } finally {
      _stopRequested.remove(creatorId);
      if (ref.mounted) state = Map.unmodifiable({...state}..remove(creatorId));
    }
  }

  /// Stops collecting [creatorId]'s posts; files already queued carry on
  /// unless cancelled themselves.
  void stopCollecting(String creatorId) {
    if (state.containsKey(creatorId)) _stopRequested.add(creatorId);
  }

  void _setCollected(FanboxCreatorSource source, int posts, DateTime startedAt) {
    if (ref.mounted) state = Map.unmodifiable({...state, source.creatorId: (source: source, posts: posts, startedAt: startedAt)});
  }

  Future<int> _enqueue(List<DownloadJob> jobs) async {
    if (jobs.isEmpty) return 0;
    try {
      return await downloadManager.enqueue(jobs);
    } on DownloadAlreadyQueued {
      return 0;
    }
  }

  Future<void> _cancelActiveDownloads() async {
    for (final task in await downloadManager.listTasks()) {
      if (task.source is FanboxSource && !task.isTerminal) await downloadManager.cancel(task.id);
    }
  }

  static const _requestOptions = DownloadNetworkOptions(headers: {'Referer': 'https://www.fanbox.cc/'});
  static const _imageValidation = DownloadValidationOptions(allowedContentTypes: ['image/*']);

  List<DownloadJob> _postJobs(FanboxPost post, {required FanboxSource source, DownloadPart? part}) {
    DownloadJob job(String url, String filename, {required bool image, String? thumbnailUrl}) {
      final uri = Uri.parse(url);
      return DownloadJob.create(
        origin: ContentFile.of(uri),
        source: source,
        part: part,
        url: uri,
        filename: safeDownloadFilename(filename),
        saveTarget: const SaveTarget.downloadsFolder(),
        networkOptions: _requestOptions,
        validation: image ? _imageValidation : const DownloadValidationOptions(),
        thumbnailUrl: thumbnailUrl,
      );
    }

    return [
      for (final block in post.blocks)
        ...switch (block) {
          FanboxBlock_Image(:final image) => [
            job(image.originalUrl, '${post.id}_${image.id}.${image.extension_}', image: true, thumbnailUrl: image.thumbnailUrl),
          ],
          FanboxBlock_File(:final file) => [job(file.url, '${post.id}_${file.id}_${file.name}.${file.extension_}', image: false)],
          _ => const <DownloadJob>[],
        },
    ];
  }
}
