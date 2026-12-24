import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/app.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/app_router.dart';
import 'package:freepiv/core/history/history_service.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/dev/sample_images.dart';
import 'package:freepiv/features/fanbox/logic.dart';
import 'package:freepiv/features/novel/presentation/detail/widgets/novel_series_block.dart';
import 'package:freepiv/features/novel/presentation/reader/novel_reader_page.dart';
import 'package:freepiv/features/pixivision/logic.dart';
import 'package:freepiv/features/ranking/logic/ranking_logic.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/fanbox.dart';
import 'package:freepiv/ui/compositions/pixiv_image.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/memory_history.dart';
import 'support/pilot_harness.dart' show phoneSize, settlePilot;

/// The app itself, with its router, on sample data.
Future<void> _mount(WidgetTester tester, {Map<Object, Override> overrides = const {}, Size size = phoneSize}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await AppSettings.initialize(store: SampleSettingsStore(sampleSettings));
  historyRepository = useMemoryHistory();
  pixivApi = samplePixivApiFor(sampleAccount);
  pixivAccountNotifier.value = sampleAccount;
  addTearDown(() => pixivAccountNotifier.value = null);
  pixivImageOverride = sampleImageProvider;
  addTearDown(() => pixivImageOverride = null);
  AppRouter.router.go('/');
  await tester.pumpWidget(
    FreepivApp(
      windowController: FrostWindowController(minimumSize: const Size(320, 480)),
      overrides: [
        ...{...sampleOverrideMap, ...overrides}.values,
      ],
    ),
  );
  await settlePilot(tester);
}

Future<void> _open(WidgetTester tester, String location) async {
  unawaited(AppRouter.router.push(location));
  await _settle(tester);
}

/// Lets the history finish its own work too.
Future<void> _settle(WidgetTester tester) async {
  await settlePilot(tester);
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
  await settlePilot(tester, frames: 6);
}

/// Every text on screen between the bars, with its place.
Map<String, double> _seen(WidgetTester tester) => {
  for (final element in find.byType(RichText).hitTestable().evaluate())
    if ((element.renderObject! as RenderBox).localToGlobal(Offset.zero).dy case final y when y > 90 && y < tester.view.physicalSize.height - 90)
      (element.widget as RichText).text.toPlainText(): y,
};

void main() {
  testWidgets('reading on to the next novel shows in the series of the page it began from', (tester) async {
    await _mount(tester);
    await _open(tester, AppLocations.novel(70000));
    final series = find.byType(NovelSeriesBlock, skipOffstage: false);
    // Every row has the room of a bar; only a novel begun shows one.
    int bars() => [
      for (final bar in find.descendant(of: series, matching: find.byType(FrostProgressBar, skipOffstage: false)).evaluate())
        if (bar.findAncestorWidgetOfExactType<Opacity>()!.opacity == 1) bar,
    ].length;
    expect(bars(), 0);

    await _open(tester, AppLocations.novelReader(70000));
    NovelReaderContentState reader() => tester.state<NovelReaderContentState>(find.byType(NovelReaderContent));
    reader().controller!.goToEnd();
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('reader-end-next')));
    await _settle(tester);
    expect(tester.widget<NovelReaderContent>(find.byType(NovelReaderContent)).detail.novel.id, 70001);
    reader().controller!.nextScreen();
    await _settle(tester);

    AppRouter.router.pop();
    await _settle(tester);
    expect(find.byType(NovelReaderContent), findsNothing);
    expect(bars(), 2, reason: 'the novel it began with, and the one read on to');
  });

  group('a failed refresh', () {
    const failure = 'offline';
    final article = AppLocations.pixivisionArticle('https://www.pixivision.net/en/a/9000');
    final ranking = AppLocations.ranking(kind: AppRankingKind.novel);

    for (final (name, location) in [('an article', article), ('a ranking', ranking)]) {
      for (final pulled in [false, true]) {
        testWidgets('of $name ${pulled ? 'pulled' : 'by key'} says so and keeps the page', (tester) async {
          var fails = false;
          await _mount(
            tester,
            overrides: {
              pixivisionArticleProvider: pixivisionArticleProvider.overrideWith(
                (ref, url) async => fails ? throw StateError(failure) : samplePixivisionDocument(url),
              ),
              rankingProvider: rankingProvider.overrideWith(() => _Ranking(() => fails)),
            },
          );
          await _open(tester, location);
          final before = _seen(tester);
          expect(before, isNotEmpty);
          fails = true;
          if (pulled) {
            await tester.flingFrom(const Offset(195, 300), const Offset(0, 400), 1500);
          } else {
            await tester.sendKeyEvent(LogicalKeyboardKey.f5);
          }
          // The pull's line shows its result for a moment.
          var said = false;
          for (var frame = 0; frame < 30; frame++) {
            await tester.pump(const Duration(milliseconds: 100));
            said = said || find.textContaining(t.frost.refreshFailed).evaluate().isNotEmpty;
            expect(find.text(t.frost.refreshComplete), findsNothing);
          }
          expect(said, isTrue);
          if (pulled && location == article) expect('${tester.takeException()}', contains(failure));
          await settlePilot(tester, frames: 20);
          final after = _seen(tester);
          expect({for (final text in before.keys) text: after[text]}, before);
        });
      }
    }

    test('of a FANBOX collection keeps its pages, and the next one still loads', () async {
      final api = _Fanbox();
      final container = ProviderContainer(overrides: [fanboxApiProvider.overrideWith((ref) async => api)]);
      addTearDown(container.dispose);
      const location = (section: FanboxSection.home, creatorId: '', query: '');
      final feed = fanboxBrowseProvider(location);
      container.listen(feed, (_, _) {});
      List<String> posts() => [for (final entry in container.read(feed).value!.entries) (entry as FanboxPostEntry).post.id];

      await container.read(feed.future);
      expect(posts(), ['5001']);
      api.fails = true;
      container.invalidate(feed);
      await expectLater(container.read(feed.future), throwsStateError);
      expect(posts(), ['5001']);
      api.fails = false;
      await container.read(feed.notifier).loadMore();
      expect(posts(), ['5001', '5002']);
      expect(container.read(feed).hasError, isFalse);
    });
  });
}

class _Ranking extends SampleRanking {
  _Ranking(this.fails);

  final bool Function() fails;

  @override
  RankingNovelListSource createNovelSource(NovelRankingMode mode, DateTime? date) => _Novels(fails, mode: mode, date: date);
}

class _Novels extends RankingNovelListSource {
  _Novels(this.fails, {required super.mode, super.date});

  final bool Function() fails;

  @override
  Future<NovelPageResult> loadFirstPage() async => fails() ? throw StateError('offline') : NovelPageResult(novels: sampleNovels(), rankingNovels: const []);
}

/// A feed of two pages.
class _Fanbox implements FanboxApi {
  bool fails = false;

  @override
  Future<FanboxPostPage> getPosts({required FanboxFeed feed}) async =>
      fails ? throw StateError('offline') : FanboxPostPage(posts: [sampleFanboxPost('5001')], nextUrl: 'next');

  @override
  Future<FanboxPostPage> getNextPosts({required String url}) async => FanboxPostPage(posts: [sampleFanboxPost('5002')]);

  @override
  void dispose() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
