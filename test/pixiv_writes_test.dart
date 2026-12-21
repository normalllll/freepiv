import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/route_activity.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/me/logic/account_edit_logic.dart';
import 'package:freepiv/features/me/presentation/account_edit_pages.dart';
import 'package:freepiv/features/me/presentation/following_page.dart';
import 'package:freepiv/features/novel/domain/novel_text.dart';
import 'package:freepiv/features/novel/domain/reader_model.dart';
import 'package:freepiv/features/novel/logic/novel_detail_logic.dart';
import 'package:freepiv/features/novel/logic/novel_marker_logic.dart';
import 'package:freepiv/features/novel/presentation/detail/novel_detail_page.dart';
import 'package:freepiv/features/novel/presentation/reader/novel_reader_page.dart';
import 'package:freepiv/features/series/series_page.dart';
import 'package:freepiv/features/series/watchlist_page.dart';
import 'package:freepiv/features/settings/presentation/settings_page.dart';
import 'package:freepiv/features/user_detail/logic/user_detail_logic.dart';
import 'package:freepiv/features/user_detail/presentation/user_detail_page.dart';
import 'package:freepiv/features/user_detail/presentation/user_identity_header.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/shared/logic/bookmark_options_logic.dart';
import 'package:freepiv/shared/logic/bookmark_tags.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/api.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:freepiv/ui/compositions/bookmark_options.dart';
import 'package:freepiv/ui/compositions/work_actions.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:go_router/go_router.dart';

import 'support/pilot_harness.dart';

/// Records the writes and answers the lists; any other request fails.
class _Api implements PixivApi {
  final writes = <String>[];
  final restricts = <Restrict>[];
  Object? failure;

  /// While set, writes wait for it; its error fails them.
  Completer<void>? gate;
  BookmarkAddOptions? bookmark;
  UserProfileEdit? profile;
  UserWorkspaceEdit? workspace;

  Future<String> _write(String name) async {
    if (gate case final gate?) await gate.future;
    if (failure case final failure?) throw failure;
    writes.add(name);
    return '';
  }

  @override
  Future<String> postBookmarkAdd({required int id, required BookmarkAddOptions options}) {
    bookmark = options;
    return _write('bookmark add $id');
  }

  @override
  Future<String> postBookmarkDelete({required int id, required bool isNovel}) => _write('bookmark delete $id');

  @override
  Future<String> postFollowAdd({required int userId, required Restrict restrict}) => _write('follow $userId ${restrict.name}');

  @override
  Future<String> postWatchlistAdd({required int seriesId, required bool isNovel}) => _write('watch $seriesId novel=$isNovel');

  @override
  Future<String> postWatchlistDelete({required int seriesId, required bool isNovel}) => _write('unwatch $seriesId novel=$isNovel');

  @override
  Future<String> postNovelMarkerAdd({required int novelId, required int page}) => _write('marker $page');

  @override
  Future<String> postNovelMarkerDelete({required int novelId}) => _write('marker delete');

  @override
  Future<String> postAiShowSettings({required SearchAiMode mode}) => _write('ai ${mode.name}');

  @override
  Future<String> postUserProfileEdit({required UserProfileEdit edit}) {
    profile = edit;
    return _write('profile');
  }

  @override
  Future<String> postUserWorkspaceEdit({required UserWorkspaceEdit edit}) {
    workspace = edit;
    return _write('workspace');
  }

  @override
  Future<IllustPageResult> getUserIllustBookmarkPage({required int userId, required Restrict restrict}) async {
    restricts.add(restrict);
    return const IllustPageResult(illusts: [], rankingIllusts: []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #setAccount) return null;
    if (invocation.memberName == #account) return sampleAccount.copyWith(accessToken: 'refreshed by the client');
    throw StateError('unexpected request: ${invocation.memberName}');
  }
}

late _Api _api;

Finder _field(int index) => find.descendant(of: find.byType(FrostTextField).at(index), matching: find.byType(EditableText));

const _ownId = 1000;

UserDetailResult _detail(int id) => UserDetailResult(
  user: UserInfo(id: id, name: 'Name', account: 'name', profileImageUrls: sampleUserDetail.user.profileImageUrls, comment: 'Bio', isFollowed: false),
  profile: sampleUserDetail.profile,
  profilePublicity: sampleUserDetail.profilePublicity,
  workspace: sampleUserDetail.workspace,
);

const _sectioned = 'First part.\n[newpage]\nSecond part.\n[newpage]\nThird part.';

WebviewNovel _text(String body, {String? marker}) {
  final sample = sampleNovelText(70000);
  return WebviewNovel(
    id: sample.id,
    title: sample.title,
    userId: sample.userId,
    coverUrl: sample.coverUrl,
    tags: sample.tags,
    caption: sample.caption,
    cdate: sample.cdate,
    rating: sample.rating,
    text: body,
    marker: marker,
    illusts: const [],
    images: const [],
    glossaryItems: const [],
    replaceableItemIds: const [],
    aiType: 0,
    isOriginal: true,
  );
}

/// Opens the reader with its bars shown, the way a tap in the middle does.
Future<void> _openReader(WidgetTester tester, {String body = _sectioned, String? marker}) async {
  await mountPilotPage(
    tester,
    NovelReaderContent(
      detail: NovelDetailData(
        novel: sampleNovels(count: 1).single,
        webviewNovel: _text(body, marker: marker),
      ),
    ),
    observers: [appRootRouteActivity],
  );
  tester.state<NovelReaderContentState>(find.byType(NovelReaderContent)).chrome.show();
  await settlePilot(tester);
}

Future<void> _openOptions(WidgetTester tester, {bool bookmarked = false}) async {
  await mountPilotPage(tester, AppBookmarkOptionsButton(workId: 7, initiallyBookmarked: bookmarked));
  await tester.tap(find.byType(FrostButton));
  await settlePilot(tester);
}

/// The bookmark list as the app builds it, so its requests reach the fake API.
class _RealBookmarks extends UserIllustBookmarks {
  @override
  UserIllustBookmarkListSource build({required int userId, Restrict restrict = Restrict.public, BookmarkTagFilter tag = const BookmarkTagFilter.all()}) {
    final source = UserIllustBookmarkListSource(userId: userId, restrict: restrict, tag: tag);
    ref.onDispose(source.dispose);
    return source;
  }
}

void main() {
  setUp(() => pixivApi = _api = _Api());

  group('bookmark options', () {
    testWidgets('saves private with the chosen and the typed tags', (tester) async {
      await _openOptions(tester);
      expect(find.text(t.bookmarkOptions.remove), findsNothing, reason: 'nothing to remove yet');
      await tester.tap(find.text(t.privacy.private));
      await settlePilot(tester, frames: 3);
      await tester.tap(find.text('girl'));
      await settlePilot(tester, frames: 3);
      await tester.enterText(find.byType(EditableText), '#typed');
      await tester.tap(find.text(t.bookmarkOptions.save));
      await settlePilot(tester);

      expect(_api.writes, ['bookmark add 7']);
      expect(_api.bookmark!.restrict, Restrict.private);
      expect(_api.bookmark!.tags, unorderedEquals(['landscape', 'girl', 'typed']));
      expect(find.byType(FrostDialog), findsNothing, reason: 'closed once saved');
    });

    testWidgets('after a private save, a card heart built later from the old model shows it bookmarked and removes it', (tester) async {
      final heartShown = ValueNotifier(false);
      addTearDown(heartShown.dispose);
      await mountPilotPage(
        tester,
        ValueListenableBuilder(
          valueListenable: heartShown,
          builder: (context, shown, _) => Column(
            children: [
              const AppBookmarkOptionsButton(workId: 7, initiallyBookmarked: false),
              if (shown) const AppCardBookmarkButton(workId: 7, initiallyBookmarked: false),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(AppBookmarkOptionsButton));
      await settlePilot(tester);
      await tester.tap(find.text(t.privacy.private));
      await settlePilot(tester, frames: 3);
      await tester.tap(find.text(t.bookmarkOptions.save));
      await settlePilot(tester);
      // Every control of the work has closed; a new card comes from the old model.
      heartShown.value = true;
      await settlePilot(tester);
      final heart = find.descendant(of: find.byType(AppCardBookmarkButton), matching: find.byType(FrostButton));
      expect(tester.widget<FrostButton>(heart).selected, isTrue);
      await tester.tap(heart);
      await settlePilot(tester);
      expect(_api.writes, ['bookmark add 7', 'bookmark delete 7'], reason: 'the heart removes the private bookmark, it does not add a public one');
      expect(tester.widget<FrostButton>(heart).selected, isFalse);
    });

    testWidgets('a failure says why and leaves the dialog open', (tester) async {
      await _openOptions(tester);
      _api.failure = StateError('offline');
      await tester.tap(find.text(t.bookmarkOptions.save));
      await settlePilot(tester);
      expect(find.byType(FrostDialog), findsOneWidget);
    });

    testWidgets('a bookmarked work can be removed', (tester) async {
      await _openOptions(tester, bookmarked: true);
      await tester.tap(find.text(t.bookmarkOptions.remove));
      await settlePilot(tester);
      expect(_api.writes, ['bookmark delete 7']);
    });

    testWidgets('a failed read offers a retry, not a form', (tester) async {
      await mountPilotPage(
        tester,
        const AppBookmarkOptionsButton(workId: 7, initiallyBookmarked: false),
        overrides: {workBookmarkOptionsProvider: workBookmarkOptionsProvider.overrideWith((ref, key) async => throw StateError('offline'))},
      );
      await tester.tap(find.byType(FrostButton));
      await settlePilot(tester);
      expect(find.byType(FrostCompactMessage), findsOneWidget);
      expect(find.byType(FrostTextField), findsNothing);
    });

    testWidgets('fits a phone at double text size', (tester) async {
      await mountPilotPage(tester, const AppBookmarkOptionsButton(workId: 7, initiallyBookmarked: true), size: phoneSize, textScale: 2);
      await tester.tap(find.byType(FrostButton));
      await settlePilot(tester);
      expectNoLayoutErrors(tester);
    });
  });

  group('private lists', () {
    Finder tab(String label) => find.descendant(of: find.byType(FrostTabBar), matching: find.text(label));

    testWidgets("one's own bookmarks switch to private", (tester) async {
      await mountPilotPage(
        tester,
        UserDetailPage(userDetail: _detail(_ownId)),
        // The list itself, asking the fake API, instead of the sample list.
        overrides: {userIllustBookmarksProvider: userIllustBookmarksProvider.overrideWith2((_) => _RealBookmarks())},
      );
      await tester.tap(tab(t.user.tabs.bookmarks));
      await settlePilot(tester);
      expect(_api.restricts.last, Restrict.public);
      await tester.tap(find.text(t.privacy.private).hitTestable().first);
      await settlePilot(tester);
      expect(_api.restricts.last, Restrict.private);
    });

    Future<void> showTab(WidgetTester tester, String label) async {
      await tester.ensureVisible(tab(label));
      await settlePilot(tester);
      await tester.tap(tab(label));
      await settlePilot(tester);
    }

    Future<void> stick(WidgetTester tester) async {
      final outer = tester.state<NestedScrollViewState>(find.byType(NestedScrollView)).outerController;
      outer.jumpTo(outer.position.maxScrollExtent);
      await settlePilot(tester);
    }

    /// The toolbar of the selected section's choices, if there is one.
    Finder sectionToolbar() => find.ancestor(of: find.text(t.user.bookmarks.illustManga), matching: find.byType(FrostToolbar));

    testWidgets("wide: one's own Bookmarks and Following choices stick with the tabs", (tester) async {
      await mountPilotPage(
        tester,
        UserDetailPage(userDetail: _detail(_ownId)),
        overrides: {userIllustBookmarksProvider: userIllustBookmarksProvider.overrideWith2((_) => _RealBookmarks())},
      );
      await showTab(tester, t.user.tabs.bookmarks);
      await stick(tester);
      expect(find.descendant(of: sectionToolbar(), matching: find.text(t.user.bookmarks.novels)).hitTestable(), findsOneWidget);
      await tester.tap(find.text(t.privacy.private).hitTestable().first);
      await settlePilot(tester);
      expect(_api.restricts.last, Restrict.private);
      await showTab(tester, t.user.tabs.following);
      expect(sectionToolbar(), findsNothing, reason: 'each section shows its own choices');
      expect(find.text(t.privacy.private).hitTestable(), findsOneWidget);
      await showTab(tester, t.user.tabs.illustrations);
      expect(find.text(t.privacy.private), findsNothing, reason: 'a section without choices has none');
      expectNoLayoutErrors(tester);
    });

    testWidgets("narrow: one's own Bookmarks choices take a row under the stuck tabs", (tester) async {
      await mountPilotPage(tester, UserDetailPage(userDetail: _detail(_ownId)), size: phoneSize);
      await showTab(tester, t.user.tabs.bookmarks);
      await stick(tester);
      final tabs = tester.getRect(find.byType(FrostTabBar));
      final row = tester.getRect(sectionToolbar().first);
      expect(row.top, greaterThanOrEqualTo(tabs.bottom - 1), reason: 'a row of its own below the tabs');
      expect(
        find.descendant(of: sectionToolbar().first, matching: find.text(t.privacy.public)).hitTestable(),
        findsOneWidget,
        reason: 'visibility in the row',
      );
      // The kind, which does not fit beside them, is in the row's overflow menu.
      final semantics = tester.ensureSemantics();
      await tester.tap(find.descendant(of: sectionToolbar().first, matching: find.bySemanticsLabel(t.frost.more)).first);
      await settlePilot(tester);
      semantics.dispose();
      expect(find.text('${t.user.tabs.bookmarks} · ${t.user.bookmarks.illustManga}').hitTestable(), findsOneWidget);
      expectNoLayoutErrors(tester);
    });

    testWidgets("someone else's page has no such choice", (tester) async {
      await mountPilotPage(tester, UserDetailPage(userDetail: _detail(2000)));
      await tester.tap(tab(t.user.tabs.bookmarks));
      await settlePilot(tester);
      expect(find.text(t.privacy.private), findsNothing);
      await tester.tap(tab(t.user.tabs.following));
      await settlePilot(tester);
      expect(find.text(t.privacy.private), findsNothing);
    });

    testWidgets('Following asks for the list chosen', (tester) async {
      final asked = <Restrict>[];
      await mountPilotPage(
        tester,
        const FollowingPage(),
        overrides: {userFollowingUsersProvider: userFollowingUsersProvider.overrideWith2((_) => _RecordingFollowing(asked))},
      );
      expect(asked.last, Restrict.public);
      await tester.tap(find.text(t.privacy.private));
      await settlePilot(tester);
      expect(asked.last, Restrict.private);
    });
  });

  group('following privately', () {
    List<FrostMenuAction> choices(WidgetTester tester) => tester
        .widget<UserIdentityHeader>(find.byType(UserIdentityHeader))
        .more
        .whereType<FrostMenuSection>()
        .expand((section) => section.entries)
        .whereType<FrostMenuAction>()
        .toList();

    testWidgets('More follows privately; the Follow button stays public', (tester) async {
      await mountPilotPage(tester, UserDetailPage(userDetail: _detail(2000)));
      final private = choices(tester).singleWhere((action) => action.label == t.privacy.private);
      expect(private.checked, isFalse);
      private.onSelected!();
      await settlePilot(tester);
      expect(_api.writes, ['follow 2000 private']);
    });

    testWidgets('no choice on one\'s own page', (tester) async {
      await mountPilotPage(tester, UserDetailPage(userDetail: _detail(_ownId)));
      expect(choices(tester), isEmpty);
    });
  });

  group('series', () {
    testWidgets('a novel series shows its length and works, and follows up', (tester) async {
      await mountPilotPage(tester, const SeriesPage(kind: AppSeriesKind.novel, seriesId: 5));
      final series = sampleNovelSeries(5);
      expect(find.text(series.novelSeriesDetail.title), findsOneWidget, reason: 'the header does not repeat it');
      expect(find.text(t.series.title), findsOneWidget);
      expect(tester.widgetList<FrostMetaLine>(find.byType(FrostMetaLine)).first.items, contains(t.series.concluded));
      await tester.tap(find.text(t.series.watch));
      await settlePilot(tester);
      expect(_api.writes, ['watch 5 novel=true']);
      expect(find.text(t.series.watching), findsOneWidget);
    });

    testWidgets('at double text size the author gets the full width, under the cover', (tester) async {
      await mountPilotPage(tester, const SeriesPage(kind: AppSeriesKind.novel, seriesId: 5), size: phoneSize, textScale: 2);
      final series = sampleNovelSeries(5).novelSeriesDetail;
      final author = find.text(series.user.name).first;
      final title = find.text(series.title);
      expect(tester.getTopLeft(author).dy, greaterThan(tester.getTopLeft(title).dy));
      expect(tester.getTopLeft(author).dx, lessThan(tester.getTopLeft(title).dx), reason: 'not in the column beside the cover');
      expectNoLayoutErrors(tester);
    });

    testWidgets('a failed follow-up goes back', (tester) async {
      await mountPilotPage(tester, const SeriesPage(kind: AppSeriesKind.novel, seriesId: 5));
      _api.failure = StateError('offline');
      await tester.tap(find.text(t.series.watch));
      await settlePilot(tester);
      expect(find.text(t.series.watch), findsOneWidget);
    });

    testWidgets('the first episode opens from the series', (tester) async {
      await mountPilotPage(tester, const SeriesPage(kind: AppSeriesKind.manga, seriesId: 5));
      final first = sampleMangaSeries(5).illustSeriesFirstIllust!;
      await tester.tap(find.text(t.series.startFromFirst));
      await settlePilot(tester);
      expect(openedLocations.last, AppLocations.illust(first.id));
    });

    testWidgets('a followed manga series starts as followed', (tester) async {
      await mountPilotPage(tester, const SeriesPage(kind: AppSeriesKind.manga, seriesId: 5));
      await tester.tap(find.text(t.series.watching));
      await settlePilot(tester);
      expect(_api.writes, ['unwatch 5 novel=false']);
    });

    testWidgets('fits a phone at double text size', (tester) async {
      await mountPilotPage(tester, const SeriesPage(kind: AppSeriesKind.novel, seriesId: 5), size: phoneSize, textScale: 2);
      expectNoLayoutErrors(tester);
    });

    testWidgets('a novel in a series links to it from its page', (tester) async {
      final novel = sampleNovels().firstWhere((novel) => novel.series.id != null);
      await mountPilotPage(tester, NovelDetailPage(novel: novel));
      final header = find.widgetWithText(FrostListRow, novel.series.title!);
      expect(header, findsOneWidget);
      await tester.tap(header);
      await settlePilot(tester);
      expect(openedLocations.last, AppLocations.series(AppSeriesKind.novel, novel.series.id!));
    });
  });

  group('follow-ups', () {
    testWidgets('a row opens its series; a hidden one does not open', (tester) async {
      await mountPilotPage(tester, const WatchlistPage());
      final list = sampleWatchlist();
      expect(find.text(t.watchlist.unavailable), findsOneWidget);
      await tester.tap(find.text(t.watchlist.unavailable));
      await settlePilot(tester, frames: 3);
      expect(openedLocations, isEmpty);
      await tester.tap(find.text(list.first.title));
      await settlePilot(tester);
      expect(openedLocations.last, AppLocations.series(AppSeriesKind.manga, list.first.id));
    });

    testWidgets('a row can stop following up', (tester) async {
      await mountPilotPage(tester, const WatchlistPage());
      await tester.tap(find.text(t.series.watching).first);
      await settlePilot(tester);
      expect(_api.writes, ['unwatch 1 novel=false']);
    });

    testWidgets('fits a phone at double text size', (tester) async {
      await mountPilotPage(tester, const WatchlistPage(), size: phoneSize, textScale: 2);
      expectNoLayoutErrors(tester);
    });

    testWidgets('manga and novels are tabs; a swipe switches them', (tester) async {
      await mountPilotPage(tester, const WatchlistPage(), size: phoneSize);
      final tabs = tester.widget<FrostTabBar>(find.byType(FrostTabBar)).controller!;
      expect(find.text(t.watchlist.novels).hitTestable(), findsOneWidget);
      await tester.fling(find.byType(FrostTabView), const Offset(-300, 0), 2000);
      await settlePilot(tester);
      expect(tabs.index, 1);
    });
  });

  group('reading bookmark', () {
    test('sections are counted as Pixiv counts them', () {
      final model = ReaderModel(parseNovelText(_sectioned));
      expect(model.pageCount, 3);
      expect(model.pageOf(0), 1);
      expect(model.pageOf(model.offsetOfPage(2)), 2);
      expect(model.pageOf(model.offsetOfPage(3)), 3);
      expect(model.pageOf(model.offsetOfPage(99)), 3, reason: 'a bookmark past the end stays in the text');
    });

    test('the marker is read from its JSON', () {
      expect(parseNovelMarker('{"page":2}'), 2);
      expect(parseNovelMarker(null), isNull);
      expect(parseNovelMarker(''), isNull);
      expect(parseNovelMarker('not json'), isNull);
    });

    testWidgets('one press sets it at the section being read', (tester) async {
      await _openReader(tester);
      await tester.tap(find.byKey(const ValueKey('reader-marker')));
      await settlePilot(tester);
      expect(_api.writes, ['marker 1']);
    });

    testWidgets('a text of one section has no bookmark button', (tester) async {
      await _openReader(tester, body: 'Only one part.');
      expect(find.byKey(const ValueKey('reader-marker')), findsNothing);
    });

    testWidgets('once set, the menu removes it', (tester) async {
      await _openReader(tester, marker: '{"page":2}');
      await tester.tap(find.byKey(const ValueKey('reader-marker')));
      await settlePilot(tester, frames: 4);
      expect(find.text(t.novel.reader.markerJump(page: 2)), findsOneWidget);
      await tester.tap(find.text(t.novel.reader.markerRemove));
      await settlePilot(tester);
      expect(_api.writes, ['marker delete']);
    });
  });

  group('account forms', () {
    testWidgets('the profile submits the whole form, changed or not', (tester) async {
      await mountPilotPage(tester, const ProfileEditPage());
      final detail = sampleUserDetail;
      await tester.enterText(_field(0), 'New name');
      await settlePilot(tester, frames: 2);
      await tester.tap(find.text(t.profileEdit.save));
      await settlePilot(tester);

      final edit = _api.profile!;
      expect(edit.userName, 'New name');
      expect(edit.gender, 'unknown', reason: 'an empty gender is sent as unknown');
      expect(edit.addressId, detail.profile.addressId);
      expect(edit.jobId, detail.profile.jobId);
      expect(edit.webpage, detail.profile.webpage);
      expect(edit.twitter, detail.profile.twitterAccount ?? '');
      expect(edit.comment, detail.user.comment);
      expect(edit.birthday, detail.profile.birth, reason: 'the stored date, not one put together');
      expect(pixivAccountNotifier.value!.user.name, 'New name', reason: 'the account card reads the stored account');
      expect(pixivAccountNotifier.value!.accessToken, 'refreshed by the client', reason: 'a stale token would fail the next request');
    });

    testWidgets('nothing changed, nothing to save', (tester) async {
      await mountPilotPage(tester, const ProfileEditPage());
      await tester.tap(find.text(t.profileEdit.save));
      await settlePilot(tester);
      expect(_api.writes, isEmpty);
    });

    testWidgets('a nickname is required', (tester) async {
      await mountPilotPage(tester, const ProfileEditPage());
      await tester.enterText(_field(0), '   ');
      await settlePilot(tester, frames: 2);
      await tester.tap(find.text(t.profileEdit.save));
      await settlePilot(tester);
      expect(_api.writes, isEmpty);
      expect(find.text(t.profileEdit.nameRequired), findsOneWidget);
    });

    testWidgets('a region marked global asks for the country', (tester) async {
      await mountPilotPage(
        tester,
        const ProfileEditPage(),
        overrides: {
          profilePresetsProvider: profilePresetsProvider.overrideWith(
            (ref) async => ProfilePresets(
              addresses: [ProfileAddressPreset(id: sampleUserDetail.profile.addressId, name: 'Overseas', isGlobal: true)],
              countries: sampleProfilePresets.countries,
              jobs: sampleProfilePresets.jobs,
            ),
          ),
        },
      );
      expect(find.byWidgetPredicate((widget) => widget is FrostPicker<String> && widget.label == t.profileEdit.country), findsOneWidget);
    });

    testWidgets('the birthday shows its year, and Save ends at the fields\' edge', (tester) async {
      await mountPilotPage(tester, const ProfileEditPage());
      expect(sampleUserDetail.profile.birth, startsWith('1997-'));
      final birthday = tester.widget<FrostDatePicker>(find.byType(FrostDatePicker));
      expect(birthday.showsYear, isTrue);
      expect(birthday.help, isNull);
      final save = find.ancestor(of: find.text(t.profileEdit.save), matching: find.byType(FrostButton));
      expect(tester.getTopRight(save).dx, tester.getTopRight(find.byType(FrostTextField).first).dx);
    });

    testWidgets('a region the presets do not list reads as not set and can be chosen again', (tester) async {
      await mountPilotPage(tester, const ProfileEditPage());
      final region = tester.widget<FrostPicker<int>>(find.byWidgetPredicate((widget) => widget is FrostPicker<int> && widget.label == t.profileEdit.region));
      expect(region.value, sampleUserDetail.profile.addressId);
      expect(region.options.first.value, sampleUserDetail.profile.addressId);
      expect(region.options.first.label, t.profileEdit.notSet);
      expect(region.options.skip(1).map((option) => option.value), sampleProfilePresets.addresses.map((address) => address.id));
    });

    testWidgets('leaving with changes asks first', (tester) async {
      await mountPilotPage(tester, const ProfileEditPage());
      await tester.enterText(_field(0), 'Changed');
      await settlePilot(tester, frames: 2);
      expect(
        tester
            .widget<PopScope<Object?>>(
              find.ancestor(of: find.byType(FrostForm), matching: find.byWidgetPredicate((widget) => widget is PopScope<Object?>)).first,
            )
            .canPop,
        isFalse,
      );
    });

    testWidgets('the workspace submits all twelve fields', (tester) async {
      await mountPilotPage(tester, const WorkspaceEditPage());
      final workspace = sampleUserDetail.workspace;
      await tester.enterText(_field(0), 'New computer');
      await settlePilot(tester, frames: 2);
      await tester.tap(find.text(t.profileEdit.save));
      await settlePilot(tester);
      final edit = _api.workspace!;
      expect(edit.pc, 'New computer');
      expect(edit.monitor, workspace.monitor);
      expect(edit.tool, workspace.tool);
      expect(edit.chair, workspace.chair);
      expect(edit.comment, workspace.comment);
    });

    for (final (name, page, label) in [('profile', const ProfileEditPage(), 'profile'), ('workspace', const WorkspaceEditPage(), 'workspace')]) {
      testWidgets('$name: the fields take no edits while saving; a failure keeps them and a retry saves', (tester) async {
        await mountPilotPage(tester, page);
        await tester.enterText(_field(0), 'Edited');
        await settlePilot(tester, frames: 2);
        _api
          ..gate = Completer<void>()
          ..failure = StateError('offline');
        await tester.tap(find.text(t.profileEdit.save));
        await tester.pump();
        expect(find.byType(FrostTextField).at(1).hitTestable(), findsNothing, reason: 'saving freezes the fields');
        expect(tester.widget<EditableText>(_field(0)).focusNode.hasFocus, isFalse);
        _api.gate!.complete();
        await settlePilot(tester);
        expect(_api.writes, isEmpty);
        expect(find.byType(FrostTextField).at(1).hitTestable(), findsOneWidget);
        expect(tester.widget<EditableText>(_field(0)).controller.text, 'Edited', reason: 'a failed save keeps the edits');

        await tester.enterText(_field(1), 'More');
        await settlePilot(tester, frames: 2);
        _api
          ..gate = null
          ..failure = null;
        await tester.tap(find.text(t.profileEdit.save));
        await settlePilot(tester);
        expect(_api.writes, [label]);
        if (label == 'profile') {
          expect(_api.profile!.userName, 'Edited');
        } else {
          expect((_api.workspace!.pc, _api.workspace!.monitor), ('Edited', 'More'));
        }
        await tester.pumpAndSettle(const Duration(seconds: 6));
      });
    }

    group('taken away by a navigation', () {
      GoRouter router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(FrostForm)));

      Future<void> leaveAndReturn(WidgetTester tester) async {
        router(tester).go('/elsewhere');
        await settlePilot(tester);
        expect(find.byType(FrostForm), findsNothing);
        GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).go('/');
        await settlePilot(tester);
      }

      for (final (name, page) in [('profile', const ProfileEditPage()), ('workspace', const WorkspaceEditPage())]) {
        testWidgets('$name: unsaved edits come back when the page opens again', (tester) async {
          await mountPilotPage(tester, page);
          final original = tester.widget<EditableText>(_field(1)).controller.text;
          await tester.enterText(_field(0), 'Edited');
          await settlePilot(tester, frames: 2);
          await leaveAndReturn(tester);
          expect(tester.widget<EditableText>(_field(0)).controller.text, 'Edited');
          expect(tester.widget<EditableText>(_field(1)).controller.text, original);
          expect(_api.writes, isEmpty, reason: 'nothing is sent from a draft');
        });

        testWidgets('$name: a save that fails after the page went leaves the edits for next time, and nothing is sent again', (tester) async {
          await mountPilotPage(tester, page);
          await tester.enterText(_field(0), 'Edited');
          await settlePilot(tester, frames: 2);
          _api
            ..gate = Completer<void>()
            ..failure = StateError('offline');
          await tester.tap(find.text(t.profileEdit.save));
          await tester.pump();
          await leaveAndReturn(tester);
          _api.gate!.complete();
          await settlePilot(tester);
          expect(tester.takeException(), isNull);
          expect(tester.widget<EditableText>(_field(0)).controller.text, 'Edited');
          expect(_api.writes, isEmpty);
          await tester.pumpAndSettle(const Duration(seconds: 6));
        });

        testWidgets('$name: a save that succeeds after the page went leaves no draft behind', (tester) async {
          await mountPilotPage(tester, page);
          final original = tester.widget<EditableText>(_field(0)).controller.text;
          await tester.enterText(_field(0), 'Edited');
          await settlePilot(tester, frames: 2);
          _api.gate = Completer<void>();
          await tester.tap(find.text(t.profileEdit.save));
          await tester.pump();
          router(tester).go('/elsewhere');
          await settlePilot(tester);
          _api.gate!.complete();
          await settlePilot(tester);
          expect(tester.takeException(), isNull);
          expect(_api.writes, [name]);
          GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).go('/');
          await settlePilot(tester);
          expect(tester.widget<EditableText>(_field(0)).controller.text, original, reason: 'the page reads the account again, without a stale draft');
          await tester.pumpAndSettle(const Duration(seconds: 6));
        });

        testWidgets('$name: Back during a save leaves without asking, and the save still settles the edits', (tester) async {
          await mountPilotPage(tester, page);
          final original = tester.widget<EditableText>(_field(0)).controller.text;
          router(tester).go('/elsewhere');
          await settlePilot(tester);
          unawaited(GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).push('/'));
          await settlePilot(tester);
          await tester.enterText(_field(0), 'Edited');
          await settlePilot(tester, frames: 2);
          _api.gate = Completer<void>();
          await tester.tap(find.text(t.profileEdit.save));
          await tester.pump();
          await tester.binding.handlePopRoute();
          await settlePilot(tester);
          expect(find.text(t.profileEdit.discardTitle), findsNothing, reason: 'no discard question over a save under way');
          expect(find.byType(FrostForm), findsNothing);
          _api.gate!.complete();
          await settlePilot(tester);
          expect(tester.takeException(), isNull);
          expect(_api.writes, [name]);
          unawaited(GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).push('/'));
          await settlePilot(tester);
          expect(tester.widget<EditableText>(_field(0)).controller.text, original, reason: 'saved edits leave no draft');
          await tester.pumpAndSettle(const Duration(seconds: 6));
        });

        testWidgets('$name: a save that ends while another page is open above the editor leaves that page open', (tester) async {
          await mountPilotPage(tester, page);
          router(tester).go('/elsewhere');
          await settlePilot(tester);
          unawaited(GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).push('/'));
          await settlePilot(tester);
          await tester.enterText(_field(0), 'Edited');
          await settlePilot(tester, frames: 2);
          _api.gate = Completer<void>();
          await tester.tap(find.text(t.profileEdit.save));
          await tester.pump();
          unawaited(router(tester).push('/above'));
          await settlePilot(tester);
          _api.gate!.complete();
          await settlePilot(tester);
          expect(_api.writes, [name]);
          expect(find.text('opened /above'), findsOneWidget, reason: 'the page above stays');
          // Back on the editor, it still edits and saves.
          await tester.binding.handlePopRoute();
          await settlePilot(tester);
          expect(find.byType(FrostForm), findsOneWidget);
          await tester.enterText(_field(0), 'Again');
          await settlePilot(tester, frames: 2);
          expect(_saveButton(tester).onPressed, isNotNull);
          await tester.tap(find.text(t.profileEdit.save));
          await settlePilot(tester);
          expect(_api.writes, [name, name]);
          expect(name == 'profile' ? _api.profile!.userName : _api.workspace!.pc, 'Again');
          await tester.pumpAndSettle(const Duration(seconds: 6));
        });

        testWidgets('$name: edits whose save is under way come back waiting for it, are not saved twice, and end with it', (tester) async {
          await mountPilotPage(tester, page);
          final original = tester.widget<EditableText>(_field(0)).controller.text;
          await tester.enterText(_field(0), 'Edited');
          await settlePilot(tester, frames: 2);
          _api.gate = Completer<void>();
          await tester.tap(find.text(t.profileEdit.save));
          await tester.pump();
          await leaveAndReturn(tester);
          expect(tester.widget<EditableText>(_field(0)).controller.text, 'Edited');
          expect(_saveButton(tester).onPressed, isNull, reason: 'the edits are being saved already');
          expect(_busyFields(tester), isTrue);
          _api.gate!.complete();
          await settlePilot(tester);
          expect(tester.takeException(), isNull);
          expect(_api.writes, [name], reason: 'saved once');
          expect(_saveButton(tester).onPressed, isNull, reason: 'nothing left to save');
          await leaveAndReturn(tester);
          expect(tester.widget<EditableText>(_field(0)).controller.text, original, reason: 'no draft of what was saved');
          await tester.pumpAndSettle(const Duration(seconds: 6));
        });

        testWidgets('$name: a save that fails while its edits are back on the page leaves them to edit and save again', (tester) async {
          await mountPilotPage(tester, page);
          await tester.enterText(_field(0), 'Edited');
          await settlePilot(tester, frames: 2);
          _api
            ..gate = Completer<void>()
            ..failure = StateError('offline');
          await tester.tap(find.text(t.profileEdit.save));
          await tester.pump();
          await leaveAndReturn(tester);
          _api.gate!.complete();
          await settlePilot(tester);
          expect(tester.widget<EditableText>(_field(0)).controller.text, 'Edited');
          expect(_saveButton(tester).onPressed, isNotNull);
          expect(_busyFields(tester), isFalse);
          _api
            ..gate = null
            ..failure = null;
          await tester.enterText(_field(0), 'Newer');
          await settlePilot(tester, frames: 2);
          await tester.tap(find.text(t.profileEdit.save));
          await settlePilot(tester);
          expect(_api.writes, [name]);
          expect(name == 'profile' ? _api.profile!.userName : _api.workspace!.pc, 'Newer');
          await tester.pumpAndSettle(const Duration(seconds: 6));
        });
      }

      testWidgets('profile: edits come back over the profile as loaded again, field by field', (tester) async {
        var detail = sampleUserDetail;
        await mountPilotPage(
          tester,
          const ProfileEditPage(),
          overrides: {editableUserDetailProvider: editableUserDetailProvider.overrideWith((ref, userId) async => detail)},
        );
        await tester.enterText(_field(0), 'Edited');
        await settlePilot(tester, frames: 2);
        router(tester).go('/elsewhere');
        await settlePilot(tester);
        final user = sampleUserDetail.user;
        detail = UserDetailResult(
          user: UserInfo(
            id: user.id,
            name: user.name,
            account: user.account,
            profileImageUrls: user.profileImageUrls,
            comment: 'Bio from elsewhere',
            isFollowed: false,
          ),
          profile: sampleUserDetail.profile,
          profilePublicity: sampleUserDetail.profilePublicity,
          workspace: sampleUserDetail.workspace,
        );
        GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).go('/');
        await settlePilot(tester);
        expect(tester.widget<EditableText>(_field(0)).controller.text, 'Edited');
        expect(tester.widget<EditableText>(_field(3)).controller.text, 'Bio from elsewhere', reason: 'a field not edited here shows what was saved elsewhere');
      });
    });
    testWidgets('a failed read offers a retry', (tester) async {
      await mountPilotPage(
        tester,
        const WorkspaceEditPage(),
        overrides: {editableUserDetailProvider: editableUserDetailProvider.overrideWith((ref, userId) async => throw StateError('offline'))},
      );
      expect(find.byType(FrostErrorContent), findsOneWidget);
    });

    testWidgets('both fit a phone at double text size', (tester) async {
      await mountPilotPage(tester, const ProfileEditPage(), size: phoneSize, textScale: 2);
      expectNoLayoutErrors(tester);
      await mountPilotPage(tester, const WorkspaceEditPage(), size: phoneSize, textScale: 2);
      expectNoLayoutErrors(tester);
    });
  });

  group('AI works', () {
    FrostSwitch toggle(WidgetTester tester) => tester.widget<FrostSwitch>(
      find.descendant(
        of: find.ancestor(of: find.text(t.settings.account.showAi), matching: find.byType(FrostListRow)),
        matching: find.byType(FrostSwitch),
      ),
    );

    testWidgets('the setting is saved to the account', (tester) async {
      await mountPilotPage(tester, const SettingsPage());
      await tester.tap(find.text(t.settings.account.title).first);
      await settlePilot(tester);
      expect(toggle(tester).value, isTrue);
      await tester.tap(find.text(t.settings.account.showAi));
      await settlePilot(tester);
      expect(_api.writes, ['ai hide_']);
      expect(toggle(tester).value, isFalse);
    });

    testWidgets('a failure goes back', (tester) async {
      await mountPilotPage(tester, const SettingsPage());
      await tester.tap(find.text(t.settings.account.title).first);
      await settlePilot(tester);
      _api.failure = StateError('offline');
      await tester.tap(find.text(t.settings.account.showAi));
      await settlePilot(tester);
      expect(toggle(tester).value, isTrue);
    });

    testWidgets('stays off the page without an account', (tester) async {
      await mountPilotPage(tester, const SettingsPage(), signedIn: false);
      await tester.tap(find.text(t.settings.account.title).first);
      await settlePilot(tester);
      expect(find.text(t.settings.account.showAi), findsNothing);
    });
  });

  test('the routes resolve', () {
    expect(AppRoute.match(AppLocations.series(AppSeriesKind.manga, 5)), AppRoute.mangaSeries);
    expect(AppRoute.match(AppLocations.series(AppSeriesKind.novel, 5)), AppRoute.novelSeries);
    expect(AppRoute.match('/me/watchlist'), AppRoute.meWatchlist);
  });

  test(
    'the new strings exist in all four languages',
    () => expectLocalesComplete(['privacy', 'bookmarkOptions', 'series', 'watchlist', 'profileEdit', 'workspaceEdit']),
  );
}

class _RecordingFollowing extends UserFollowingUsers {
  _RecordingFollowing(this.asked);

  final List<Restrict> asked;

  @override
  UserFollowingListSource build({required int userId, Restrict restrict = Restrict.public}) {
    asked.add(restrict);
    final source = _EmptyFollowing(userId: userId, restrict: restrict);
    ref.onDispose(source.dispose);
    return source;
  }
}

class _EmptyFollowing extends UserFollowingListSource {
  _EmptyFollowing({required super.userId, required super.restrict});

  @override
  Future<UserPageResult> loadFirstPage() async => const UserPageResult(userPreviews: []);
}

FrostButton _saveButton(WidgetTester tester) =>
    tester.widget<FrostButton>(find.byWidgetPredicate((widget) => widget is FrostButton && widget.label == t.profileEdit.save).first);

/// Whether the form's fields take no input, as while a save is under way.
bool _busyFields(WidgetTester tester) =>
    tester.widgetList<AbsorbPointer>(find.ancestor(of: find.byType(FrostForm), matching: find.byType(AbsorbPointer))).any((absorb) => absorb.absorbing);
