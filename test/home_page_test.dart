import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/block/block_list.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/discover/discover_sections.dart';
import 'package:freepiv/features/home/logic/home_logic.dart';
import 'package:freepiv/features/home/presentation/home_page.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:freepiv/ui/compositions/artwork_card.dart';
import 'package:freepiv/ui/compositions/content_rows.dart';
import 'package:freepiv/ui/compositions/pixiv_image.dart';
import 'package:freepiv/ui/compositions/work_actions.dart';
import 'package:freepiv/ui/compositions/user_card.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/pilot_harness.dart';
import 'support/work_fakes.dart';

/// A feed answering with [first], then failing or answering [next].
class _Feed extends HomeIllustListSource {
  _Feed(this.first, {this.next}) : super(illustType: IllustType.illust);

  final Future<IllustPageResult> Function() first;
  final Future<IllustPageResult> Function()? next;

  @override
  Future<IllustPageResult> loadFirstPage() => first();

  @override
  Future<IllustPageResult> loadNextPage(String nextUrl) => next!();
}

/// Novels that are still on their way.
class _NeverNovels extends HomeNovelListSource {
  @override
  Future<NovelPageResult> loadFirstPage() => Completer<NovelPageResult>().future;

  @override
  Future<NovelPageResult> loadNextPage(String nextUrl) => Completer<NovelPageResult>().future;
}

/// Users that are still on their way.
class _NeverUsers extends HomeUserListSource {
  @override
  Future<UserPageResult> loadFirstPage() => Completer<UserPageResult>().future;

  @override
  Future<UserPageResult> loadNextPage(String nextUrl) => Completer<UserPageResult>().future;
}

Future<void> _mountFeed(WidgetTester tester, HomeIllustListSource source, {Size size = desktopSize}) => mountPilotPage(
  tester,
  const HomePage(),
  size: size,
  overrides: {
    homeIllustSourceProvider: homeIllustSourceProvider.overrideWith((ref) {
      ref.onDispose(source.dispose);
      return source;
    }),
  },
);

/// Novels answering with [ranking] as the shelf and a few novels below.
class _RankedNovels extends HomeNovelListSource {
  _RankedNovels(this.ranking);

  final List<Novel> ranking;

  @override
  Future<NovelPageResult> loadFirstPage() async => NovelPageResult(novels: sampleNovels(count: 3), rankingNovels: ranking);

  @override
  Future<NovelPageResult> loadNextPage(String nextUrl) async => const NovelPageResult(novels: [], rankingNovels: []);
}

Future<void> _mountNovels(WidgetTester tester, List<Novel> ranking, {Size size = desktopSize, double textScale = 1}) async {
  await mountPilotPage(
    tester,
    const HomePage(),
    size: size,
    textScale: textScale,
    overrides: {homeNovelSourceProvider: homeNovelSourceProvider.overrideWith((ref) => _RankedNovels(ranking))},
  );
  // A narrow window at large text scrolls the tabs: bring Novels into view
  // first, so the tap lands on the tab and not on what lies under it.
  final tab = find.text(t.home.novels).first;
  await tester.ensureVisible(tab);
  await settlePilot(tester);
  await tester.tap(tab);
  await settlePilot(tester);
  expect(ProviderScope.containerOf(tester.element(find.byType(HomePage))).read(homeProvider), HomeType.novels, reason: 'the novels are shown');
}

Finder get _shelfCovers => find.descendant(of: find.byType(FrostShelf), matching: find.byType(FrostMediaCard));

void _goBack() {}

Widget _column(Widget row) => SingleChildScrollView(
  child: FrostContentColumn(maxWidth: FrostMetrics.readingMaxWidth, child: row),
);

void main() {
  testWidgets('recommended works fill the feed with the ranking and Pixivision shelves above, each with its bookmark button', (tester) async {
    await mountPilotPage(tester, const HomePage());
    expect(find.byType(FrostShelf), findsNWidgets(2));
    expect(find.text(t.pixivision.title), findsOneWidget);
    expect(find.byType(DiscoverArticleCard), findsWidgets);
    expect(find.byType(AppArtworkCard), findsWidgets);
    // Shown on every card, whatever the input, filled where bookmarked.
    final cards = tester.widgetList(find.byType(AppArtworkCard)).length;
    expect(find.byType(AppCardBookmarkButton), findsNWidgets(cards));
    expect(
      find.descendant(of: find.byType(AppCardBookmarkButton), matching: find.byWidgetPredicate((widget) => widget is FrostButton && widget.selected == true)),
      findsWidgets,
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('empty: the feed says there is nothing recommended yet', (tester) async {
    await _mountFeed(tester, _Feed(() async => const IllustPageResult(illusts: [], rankingIllusts: [])));
    expect(find.text('No recommendations yet'), findsOneWidget);
    expect(find.byType(FrostShelf), findsNothing);
  });

  testWidgets('loading: placeholders the size of the cards stand in', (tester) async {
    final never = Completer<IllustPageResult>();
    await _mountFeed(tester, _Feed(() => never.future));
    expect(find.byType(AppArtworkWaterfallSkeleton), findsOneWidget);
    expect(find.byType(AppArtworkCard), findsNothing);
  });

  for (final size in [desktopSize, const Size(1800, 1100), phoneSize]) {
    testWidgets('loading: the Home skeleton has the loaded page\'s titles, shelf and columns at $size', (tester) async {
      final answer = Completer<IllustPageResult>();
      await _mountFeed(tester, _Feed(() => answer.future), size: size);
      expect(find.text(t.home.rankings), findsOneWidget);
      expect(find.text(t.home.seeMore), findsNWidgets(2), reason: 'rankings and Pixivision');
      expect(find.text(t.pixivision.title), findsOneWidget);
      expect(find.text(t.home.recommended), findsOneWidget);
      final shelf = find.descendant(of: find.byType(FrostShelf), matching: find.byType(AppArtworkCardSkeleton));
      expect(shelf, findsWidgets);
      final grid = find.descendant(of: find.byType(AppArtworkWaterfallSkeleton), matching: find.byType(AppArtworkCardSkeleton));

      Offset at(String label) => tester.getTopLeft(find.text(label).first);
      final (rankings, seeMore, pixivision, recommended) = (at(t.home.rankings), at(t.home.seeMore), at(t.pixivision.title), at(t.home.recommended));
      final tile = tester.getRect(shelf.first);
      final card = tester.getRect(grid.first);

      answer.complete(IllustPageResult(illusts: sampleIllusts(count: 12), rankingIllusts: sampleIllusts(count: 10)));
      await settlePilot(tester);
      expect(find.byType(AppArtworkCardSkeleton), findsNothing);
      expect(at(t.home.rankings), rankings);
      expect(at(t.home.seeMore), seeMore);
      expect(at(t.pixivision.title), pixivision);
      expect(at(t.home.recommended), recommended);
      final tiles = find.descendant(of: find.byType(FrostShelf), matching: find.byType(AppArtworkCard));
      expect(tester.getRect(tiles.first), tile);
      final cards = find.byWidgetPredicate((widget) => widget is AppArtworkCard && !widget.square);
      final loaded = tester.getRect(cards.first);
      expect((loaded.left, loaded.top, loaded.width), (card.left, card.top, card.width), reason: 'the same column edges and start');
      expectNoLayoutErrors(tester);
    });
  }

  testWidgets('loading: the Novels tab has its shelf of covers and novel rows, the Users tab its user rows', (tester) async {
    await mountPilotPage(
      tester,
      const HomePage(),
      overrides: {
        homeNovelSourceProvider: homeNovelSourceProvider.overrideWith((ref) => _NeverNovels()),
        homeUserSourceProvider: homeUserSourceProvider.overrideWith((ref) => _NeverUsers()),
      },
    );
    await tester.tap(find.text(t.home.novels).first);
    await settlePilot(tester);
    expect(find.text(t.home.rankings), findsOneWidget);
    expect(find.text(t.home.recommended), findsOneWidget);
    expect(find.descendant(of: find.byType(FrostShelf), matching: find.byType(AppArtworkCardSkeleton)), findsWidgets);
    expect(find.descendant(of: find.byType(AppNovelCardsSkeleton), matching: find.byType(AppNovelCard)), findsWidgets);
    await tester.tap(find.text(t.home.users).first);
    await settlePilot(tester);
    expect(find.descendant(of: find.byType(AppUserCardsSkeleton), matching: find.byType(AppUserCard)), findsWidgets);
    expectNoLayoutErrors(tester);
  });

  testWidgets('error: a feed that never loaded offers a retry over the page', (tester) async {
    var attempts = 0;
    await _mountFeed(
      tester,
      _Feed(() async {
        attempts++;
        if (attempts == 1) throw StateError('offline');
        return IllustPageResult(illusts: sampleIllusts(count: 4), rankingIllusts: const []);
      }),
    );
    expect(find.byType(FrostErrorContent), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await settlePilot(tester);
    expect(find.byType(AppArtworkCard), findsNWidgets(4));
  });

  testWidgets('partial failure: without a ranking the shelf is left out, and a failed next page keeps the works', (tester) async {
    await _mountFeed(
      tester,
      _Feed(
        () async => IllustPageResult(illusts: sampleIllusts(count: 4), rankingIllusts: const [], nextUrl: 'next'),
        next: () async => throw StateError('offline'),
      ),
    );
    expect(find.byType(FrostShelf), findsNothing);
    expect(find.byType(AppArtworkCard), findsNWidgets(4));
    expect(find.byType(FrostErrorContent), findsNothing, reason: 'the page-wide error is only for a feed that never loaded');
    expect(find.text('Retry'), findsOneWidget, reason: 'the next page retries in place');
  });

  group('both ranking shelves', () {
    /// Where the shelf's items may run: between its insets.
    (double, double) room(WidgetTester tester) {
      final shelf = tester.getRect(find.byType(FrostShelf).first);
      final inset = FrostMetrics.browseInset(shelf.width);
      return (shelf.left + inset, shelf.right - inset);
    }

    Future<void> showRanking(WidgetTester tester, {required bool novels, required double width}) async {
      final size = Size(width, 900);
      if (novels) {
        await _mountNovels(tester, sampleNovels(count: 6, title: longText), size: size);
      } else {
        await _mountFeed(
          tester,
          _Feed(() async => IllustPageResult(illusts: sampleIllusts(count: 4), rankingIllusts: sampleIllusts(count: 6))),
          size: size,
        );
      }
    }

    for (final novels in [false, true]) {
      // At 1376 the works stay just under their cap; at 1435 they reach it and
      // the row ends short of the grid's edge.
      for (final width in [960.0, 1147.0, 1376.0, 1435.0]) {
        testWidgets('${novels ? 'novels' : 'illustrations'}: six works fit ${width.toInt()} wide, the last whole within the grid with its heart in reach', (
          tester,
        ) async {
          await showRanking(tester, novels: novels, width: width);
          final cards = find.descendant(of: find.byType(FrostShelf).first, matching: find.byType(FrostMediaCard));
          expect(cards, findsNWidgets(6));
          final (start, end) = room(tester);
          final first = tester.getRect(cards.first), last = tester.getRect(cards.last);
          expect(first.left, moreOrLessEquals(start, epsilon: 0.5));
          expect(last.right, lessThanOrEqualTo(end + 0.01), reason: 'the last work is whole, not under the edge');
          if (width < 1400) expect(last.right, greaterThan(end - 1), reason: 'the row reaches the grid\'s edge');
          final heart = find.descendant(of: cards.last, matching: find.byType(AppCardBookmarkButton));
          expect(heart.hitTestable(), findsOneWidget);
          expect(tester.getRect(heart).right, lessThanOrEqualTo(end + 0.01));
          expectNoLayoutErrors(tester);
        });
      }
    }

    testWidgets('illustrations at 959 wide: each ranked title gets two lines inside the shelf, the feed keeps one', (tester) async {
      await showRanking(tester, novels: false, width: 959);
      final shelf = find.byType(FrostShelf).first;
      final footers = tester.widgetList<AppArtworkCardFooter>(find.descendant(of: shelf, matching: find.byType(AppArtworkCardFooter)));
      expect(footers, isNotEmpty);
      expect(footers.map((footer) => footer.titleLines).toSet(), {2});
      final shelfRect = tester.getRect(shelf);
      for (final card in find.descendant(of: shelf, matching: find.byType(FrostMediaCard)).evaluate()) {
        final rect = tester.getRect(find.byElementPredicate((element) => element == card));
        expect(rect.bottom, lessThanOrEqualTo(shelfRect.bottom + 0.01), reason: 'the shelf is as tall as its cards');
      }
      expect(find.descendant(of: shelf, matching: find.byType(AppCardBookmarkButton)).hitTestable(), findsWidgets);
      final feed = tester.widgetList<AppArtworkCard>(find.byType(AppArtworkCard)).where((card) => card.rank == null);
      expect(feed, isNotEmpty);
      expect(feed.map((card) => card.titleLines).toSet(), {1});
      expectNoLayoutErrors(tester);
    });

    testWidgets('a wide window caps the works at a size a lone one keeps', (tester) async {
      await showRanking(tester, novels: true, width: 1800);
      final six = tester.getSize(find.descendant(of: find.byType(FrostShelf).first, matching: find.byType(FrostMediaCard)).first).width;
      expect(six, lessThanOrEqualTo(212));
      await _mountNovels(tester, sampleNovels(count: 1), size: const Size(1800, 900));
      expect(tester.getSize(find.descendant(of: find.byType(FrostShelf).first, matching: find.byType(FrostMediaCard)).first).width, six);
    });
  });

  group('the novels\' ranking shelf', () {
    testWidgets('fills a wide window with six covers, each title on two lines beside its bookmark', (tester) async {
      await _mountNovels(tester, sampleNovels(count: 6, title: longText), size: const Size(1435, 900));
      expect(_shelfCovers, findsNWidgets(6));
      final widths = [for (final element in _shelfCovers.evaluate()) (element.renderObject! as RenderBox).size.width];
      expect(widths.first, greaterThan(150), reason: 'the covers use the room the window has');
      expect(widths.toSet(), hasLength(1));
      for (final footer in tester.widgetList<AppArtworkCardFooter>(find.descendant(of: find.byType(FrostShelf), matching: find.byType(AppArtworkCardFooter)))) {
        expect(footer.titleLines, 2);
      }
      expect(find.descendant(of: find.byType(FrostShelf), matching: find.byType(AppCardBookmarkButton)).hitTestable(), findsNWidgets(6));
      final cover = tester.getSize(find.descendant(of: _shelfCovers.first, matching: find.byType(AppPixivImage)).first);
      expect(cover.width / cover.height, moreOrLessEquals(AppNovelRow.coverRatio, epsilon: 0.01), reason: 'the cover keeps its shape');
      expectNoLayoutErrors(tester);
    });

    testWidgets('a lone novel is as wide as one of six, not wider', (tester) async {
      await _mountNovels(tester, sampleNovels(count: 6), size: const Size(1435, 900));
      final six = tester.getSize(_shelfCovers.first).width;
      await _mountNovels(tester, sampleNovels(count: 1), size: const Size(1435, 900));
      expect(tester.getSize(_shelfCovers.first).width, six);
    });

    testWidgets('keeps the ranks Pixiv gave when an author is blocked', (tester) async {
      await _mountNovels(tester, [for (var id = 1; id <= 4; id++) fakeNovel(id, by: 10 + id)]);
      AppSettings.blockList = const BlockList().withUser(const BlockedUser(id: 12, name: 'twelve'));
      await settlePilot(tester);
      final badges = [
        for (final badge in tester.widgetList<FrostBadge>(find.descendant(of: find.byType(FrostShelf), matching: find.byType(FrostBadge)))) badge.label,
      ];
      expect(badges, isNot(contains('2')));
      expect(badges.first, '1');
      expect(badges, contains('3'));
    });

    for (final size in [const Size(305, 803), const Size(395, 803)]) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('fits ${size.width.toInt()} wide at text $textScale with the bookmark in reach', (tester) async {
          await _mountNovels(
            tester,
            sampleNovels(count: 6, title: longText, author: longText),
            size: size,
            textScale: textScale,
          );
          expectNoLayoutErrors(tester);
          expect(find.descendant(of: _shelfCovers.first, matching: find.byType(AppCardBookmarkButton)).hitTestable(), findsOneWidget);
        });
      }
    }
  });

  testWidgets('long novel titles, author names and tags fit a phone at double text size', (tester) async {
    final novel = sampleNovels(count: 1).single;
    final long = Novel(
      id: novel.id,
      title: longText,
      caption: longText,
      restrict: 0,
      xRestrict: 0,
      isOriginal: true,
      imageUrls: novel.imageUrls,
      createDate: novel.createDate,
      tags: const [
        Tag(name: longText),
        Tag(name: longText),
      ],
      pageCount: 1,
      textLength: 123456,
      user: User(
        id: 1,
        name: longText,
        account: longText,
        profileImageUrls: const ProfileImageUrls(medium: ''),
      ),
      series: const Series(id: 1, title: longText),
      totalBookmarks: 0,
      isBookmarked: false,
      totalView: 0,
      visible: true,
      totalComments: 0,
      isMuted: false,
      isMypixivOnly: false,
      isXRestricted: false,
      novelAiType: 1,
    );
    await mountPilotPage(
      tester,
      _column(AppNovelRow(novel: long)),
      size: phoneSize,
      textScale: 2,
      locale: longestLocale,
    );
    expectNoLayoutErrors(tester);
    await mountPilotPage(
      tester,
      _column(
        AppUserCard(
          preview: UserPreview(
            user: User(
              id: 1,
              name: longText,
              account: longText,
              profileImageUrls: const ProfileImageUrls(medium: ''),
            ),
            illusts: sampleIllusts(count: 3),
            isMuted: false,
          ),
        ),
      ),
      size: phoneSize,
      textScale: 2,
      locale: longestLocale,
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('every section renders on a phone at double text size in each language', (tester) async {
    for (final locale in AppLocale.values) {
      for (final section in [0, 1, 2, 3]) {
        await mountPilotPage(tester, const HomePage(), size: phoneSize, textScale: 2, locale: locale);
        final label = [t.home.illustrations, t.home.manga, t.home.novels, t.home.users][section];
        await tester.ensureVisible(find.text(label).first);
        await tester.tap(find.text(label).first);
        await settlePilot(tester);
        expectNoLayoutErrors(tester);
      }
    }
  });

  testWidgets('a page pushed or popped above keeps the feed as built, and selecting Home again still scrolls it to the top', (tester) async {
    final canGoBack = ValueNotifier(false);
    final reselection = ValueNotifier((index: 0, sequence: 0));
    addTearDown(canGoBack.dispose);
    addTearDown(reselection.dispose);
    await mountPilotPage(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: canGoBack,
        // The shell's scope changes its back state as pages come and go.
        builder: (context, back, child) => FrostShellNavigationScope(
          ownsBackControl: false,
          canGoBack: back,
          goBack: _goBack,
          routeDepth: back ? 1 : 0,
          primaryReselection: reselection,
          child: child!,
        ),
        child: const HomePage(),
      ),
    );
    final card = tester.widget(find.byType(AppArtworkCard).first);

    canGoBack.value = true;
    await tester.pump();
    expect(tester.widget(find.byType(AppArtworkCard).first), same(card));
    canGoBack.value = false;
    await tester.pump();
    expect(tester.widget(find.byType(AppArtworkCard).first), same(card));

    final feed = find
        .descendant(of: find.byType(HomePage), matching: find.byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down))
        .first;
    await tester.drag(feed, const Offset(0, -600));
    await settlePilot(tester);
    final position = tester.state<ScrollableState>(feed).position;
    expect(position.pixels, greaterThan(0));
    reselection.value = (index: 0, sequence: 1);
    await settlePilot(tester);
    expect(position.pixels, 0);
  });

  test('the home strings exist in all four languages', () {
    expectLocalesComplete(['home', 'artworkCard', 'navigation', 'appSearch']);
  });
}
