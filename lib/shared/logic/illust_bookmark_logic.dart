import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/api.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'illust_bookmark_logic.g.dart';

/// An illustration or a novel, as bookmarks tell them apart.
typedef BookmarkWork = ({int id, bool novel});

/// What this account's scope knows of a work's bookmark: what to show, and
/// whether that is what Pixiv holds or only what a change on its way expects.
@immutable
class WorkBookmark {
  const WorkBookmark({required this.bookmarked, required this.confirmed, this.restrict, this.tags, this.pending = false});

  /// Whether the work shows as bookmarked.
  final bool bookmarked;

  /// Whether [bookmarked], [restrict] and [tags] are what Pixiv holds: read
  /// from it, or written to it here.
  final bool confirmed;

  /// How it is bookmarked, and with which tags, where known.
  final Restrict? restrict;
  final List<String>? tags;

  /// A change is on its way; another waits for it.
  final bool pending;

  @override
  bool operator ==(Object other) =>
      other is WorkBookmark &&
      other.bookmarked == bookmarked &&
      other.confirmed == confirmed &&
      other.restrict == restrict &&
      listEquals(other.tags, tags) &&
      other.pending == pending;

  @override
  int get hashCode => Object.hash(bookmarked, confirmed, restrict, tags == null ? null : Object.hashAll(tags!), pending);
}

/// The bookmarks this account changed or read here, by work. Every card,
/// list row, detail page and options dialog of a work shows and changes the
/// one entry, so a control that closed and opened again, or one built from
/// a model loaded before a change, shows the change. The provider lives in
/// the account's scope, so another account never sees it.
///
/// A read of Pixiv takes a [BookmarkRead] ticket when it starts. Its answer
/// is taken in only when no change of the work started or ended since and
/// no read that started later was taken in first, so neither a read that
/// was under way during a change nor an older of two reads replaces what is
/// known.
final workBookmarksProvider = NotifierProvider<WorkBookmarks, Map<BookmarkWork, WorkBookmark>>(WorkBookmarks.new);

/// When a read of one work's bookmark started: the changes made to the work
/// by then, and its place among the reads of the work.
typedef BookmarkRead = ({int changes, int read});

class WorkBookmarks extends Notifier<Map<BookmarkWork, WorkBookmark>> {
  /// Changes started and ended, per work.
  final Map<BookmarkWork, int> _changes = {};

  /// Reads started, and the latest one taken in, per work.
  final Map<BookmarkWork, int> _reads = {};
  final Map<BookmarkWork, int> _taken = {};

  /// The account this scope's bookmarks belong to.
  String? _account;

  /// Starts afresh for each account, even where one scope outlives a switch:
  /// a change or read still on its way for the last account lands nowhere.
  @override
  Map<BookmarkWork, WorkBookmark> build() {
    _changes.clear();
    _reads.clear();
    _taken.clear();
    final account = _account = pixivAccountNotifier.value?.user.id;
    void changed() {
      if (pixivAccountNotifier.value?.user.id != account) ref.invalidateSelf();
    }

    pixivAccountNotifier.addListener(changed);
    ref.onDispose(() => pixivAccountNotifier.removeListener(changed));
    return const {};
  }

  /// Whether this scope still serves [account], the one current now.
  bool servesAccount(String? account) => ref.mounted && account != null && account == _account && pixivAccountNotifier.value?.user.id == account;

  /// Starts a read of [work], for [observe].
  BookmarkRead startRead(BookmarkWork work) {
    final read = (_reads[work] ?? 0) + 1;
    _reads[work] = read;
    return (changes: _changes[work] ?? 0, read: read);
  }

  /// Takes in what Pixiv answered for [work] to the read [ticket] began, if
  /// nothing newer is known; returns what is known of the work afterwards.
  WorkBookmark? observe(BookmarkWork work, BookmarkRead ticket, WorkBookmarkDetail detail) {
    if (!ref.mounted) return null;
    final current = (_changes[work] ?? 0) == ticket.changes && ticket.read > (_taken[work] ?? 0) && !(state[work]?.pending ?? false);
    if (current) {
      _taken[work] = ticket.read;
      _set(work, _confirmed(detail));
    }
    return state[work];
  }

  /// Bookmarks [work] when it shows unbookmarked, or removes the bookmark
  /// when it shows bookmarked; [shown] is what a model loaded elsewhere says
  /// while nothing is known here. Adding always asks Pixiv first: a work
  /// bookmarked meanwhile, here or by another client, privately or with
  /// tags, stays as it is and only shows so, and when Pixiv cannot be asked
  /// nothing is written. A new bookmark is public and has no tags. [account]
  /// is the account the control belongs to.
  Future<void> toggle(BookmarkWork work, {required bool shown, required String account}) async {
    final known = state[work];
    if (known?.pending ?? false) return;
    final bookmarked = known?.bookmarked ?? shown;
    final change = _begin(work, known, bookmarked: !bookmarked, account: account);
    if (change == null) return;
    final api = pixivApi;
    try {
      if (bookmarked) {
        await api.postBookmarkDelete(id: work.id, isNovel: work.novel);
        _end(work, change, account, const WorkBookmark(bookmarked: false, confirmed: true));
        return;
      }
      final held = await _read(api, work);
      if (!_ongoing(work, change, account)) return;
      if (held.isBookmarked) {
        _end(work, change, account, _confirmed(held));
        return;
      }
      await api.postBookmarkAdd(
        id: work.id,
        options: BookmarkAddOptions(tags: const [], restrict: Restrict.public, isNovel: work.novel),
      );
      _end(work, change, account, const WorkBookmark(bookmarked: true, confirmed: true, restrict: Restrict.public, tags: []));
    } catch (_) {
      _end(work, change, account, known);
      rethrow;
    }
  }

  /// Bookmarks [work] with [restrict] and [tags], or replaces both when it is
  /// bookmarked already, which keeps its place in the list.
  Future<void> save(BookmarkWork work, {required Restrict restrict, required List<String> tags, required String account}) async {
    final known = state[work];
    if (known?.pending ?? false) return;
    final change = _begin(work, known, bookmarked: true, account: account);
    if (change == null) return;
    final api = pixivApi;
    try {
      await api.postBookmarkAdd(
        id: work.id,
        options: BookmarkAddOptions(tags: tags, restrict: restrict, isNovel: work.novel),
      );
      _end(work, change, account, WorkBookmark(bookmarked: true, confirmed: true, restrict: restrict, tags: List.unmodifiable(tags)));
    } catch (_) {
      _end(work, change, account, known);
      rethrow;
    }
  }

  /// Starts a change of [work] that shows it [bookmarked] at once; null when
  /// [account] is not the one this scope serves.
  int? _begin(BookmarkWork work, WorkBookmark? known, {required bool bookmarked, required String account}) {
    if (!servesAccount(account)) return null;
    final change = (_changes[work] ?? 0) + 1;
    _changes[work] = change;
    _set(work, WorkBookmark(bookmarked: bookmarked, confirmed: false, restrict: known?.restrict, tags: known?.tags, pending: true));
    return change;
  }

  bool _ongoing(BookmarkWork work, int change, String account) => servesAccount(account) && _changes[work] == change;

  /// Ends the change of [work] numbered [change] with [result], or with
  /// nothing known when null. A read that began before now no longer counts.
  void _end(BookmarkWork work, int change, String account, WorkBookmark? result) {
    if (!_ongoing(work, change, account)) return;
    _changes[work] = change + 1;
    if (result == null) {
      state = Map.unmodifiable({...state}..remove(work));
    } else {
      _set(work, result);
    }
  }

  static Future<WorkBookmarkDetail> _read(PixivApi api, BookmarkWork work) async =>
      (work.novel ? await api.getNovelBookmarkDetail(novelId: work.id) : await api.getIllustBookmarkDetail(illustId: work.id)).bookmarkDetail;

  static WorkBookmark _confirmed(WorkBookmarkDetail detail) => WorkBookmark(
    bookmarked: detail.isBookmarked,
    confirmed: true,
    restrict: detail.isBookmarked ? detail.restrict : null,
    tags: detail.isBookmarked
        ? List.unmodifiable([
            for (final tag in detail.tags)
              if (tag.isRegistered) tag.name,
          ])
        : null,
  );

  void _set(BookmarkWork work, WorkBookmark bookmark) => state = Map.unmodifiable({...state, work: bookmark});
}

class IllustBookmarkArgs {
  final String? accountId;
  final int illustId;
  final bool isBookmarked;
  final bool isNovel;

  const IllustBookmarkArgs({required this.accountId, required this.illustId, required this.isBookmarked, required this.isNovel});

  @override
  bool operator ==(Object other) {
    return identical(this, other) || other is IllustBookmarkArgs && other.accountId == accountId && other.illustId == illustId && other.isNovel == isNovel;
  }

  @override
  int get hashCode => Object.hash(accountId, illustId, isNovel);
}

class IllustBookmarkState {
  final int illustId;
  final bool isBookmarked;
  final bool isNovel;
  final bool updating;

  const IllustBookmarkState({required this.illustId, required this.isBookmarked, required this.isNovel, this.updating = false});
}

/// One work's bookmark for a control: what [workBookmarksProvider] knows of
/// it, or what the control's model says while nothing is known.
@riverpod
class IllustBookmark extends _$IllustBookmark {
  BookmarkWork get _work => (id: args.illustId, novel: args.isNovel);

  @override
  IllustBookmarkState build(IllustBookmarkArgs args) {
    final known = ref.watch(workBookmarksProvider.select((bookmarks) => bookmarks[_work]));
    return IllustBookmarkState(
      illustId: args.illustId,
      isBookmarked: known?.bookmarked ?? args.isBookmarked,
      isNovel: args.isNovel,
      updating: known?.pending ?? false,
    );
  }

  /// See [WorkBookmarks.toggle].
  Future<void> toggle() async {
    final account = args.accountId;
    if (account == null) return;
    await ref.read(workBookmarksProvider.notifier).toggle(_work, shown: args.isBookmarked, account: account);
  }

  /// See [WorkBookmarks.save].
  Future<void> save({required Restrict restrict, required List<String> tags}) async {
    final account = args.accountId;
    if (account == null) return;
    await ref.read(workBookmarksProvider.notifier).save(_work, restrict: restrict, tags: tags, account: account);
  }
}
