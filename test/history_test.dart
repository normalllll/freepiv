import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/core.dart';
import 'package:freepiv/core/history/history_database.dart';
import 'package:freepiv/core/history/history_models.dart';
import 'package:freepiv/core/history/history_repository.dart';
import 'package:freepiv/core/history/history_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/history/history_actions.dart';
import 'package:freepiv/features/illust/logic/illust_detail_logic.dart';
import 'package:freepiv/features/illust/presentation/illust_detail_page.dart';
import 'package:freepiv/features/novel/logic/novel_detail_logic.dart';
import 'package:freepiv/features/novel/logic/reading_progress.dart';
import 'package:freepiv/features/novel/presentation/detail/novel_detail_page.dart';
import 'package:freepiv/features/settings/presentation/settings_page.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:go_router/go_router.dart';

import 'support/account_fakes.dart';
import 'support/memory_history.dart';
import 'support/pilot_harness.dart';

HistoryEntry _entry(int workId, DateTime at, {HistoryWorkKind kind = HistoryWorkKind.illust, String title = 'A work'}) => HistoryEntry(
  kind: kind,
  workId: workId,
  title: title,
  authorId: 2000,
  authorName: 'Sample artist',
  thumbnailUrl: '',
  xRestrict: 0,
  aiGenerated: false,
  viewedAt: at,
  width: kind.isNovel ? null : 1000,
  height: kind.isNovel ? null : 1400,
  pageCount: kind.isNovel ? null : 1,
  textLength: kind.isNovel ? 9000 : null,
);

final _day = DateTime.utc(2026, 11, 1);

Future<List<int>> _ids(HistoryRepository history, String account, {bool novels = false}) async => [
  for (final entry in await history.list(account, novels: novels)) entry.workId,
];

void main() {
  late HistoryRepository history;

  setUp(() async {
    history = useMemoryHistory();
    await AppSettings.initialize(store: SampleSettingsStore(accountSettings()));
  });

  group('repository', () {
    test('viewing the same work twice keeps one entry with the newer time and snapshot', () async {
      await history.record('1000', _entry(1, _day, title: 'Before'), limit: HistoryLimit.standard);
      await history.record('1000', _entry(1, _day.add(const Duration(hours: 1)), title: 'After'), limit: HistoryLimit.standard);

      final entries = await history.list('1000', novels: false);
      expect(entries, hasLength(1));
      expect(entries.single.title, 'After');
      expect(entries.single.viewedAt.isAtSameMomentAs(_day.add(const Duration(hours: 1))), isTrue);
    });

    test('an illustration and a novel of the same ID are different works', () async {
      await history.record('1000', _entry(1, _day), limit: HistoryLimit.standard);
      await history.record('1000', _entry(1, _day, kind: HistoryWorkKind.novel), limit: HistoryLimit.standard);

      expect(await _ids(history, '1000'), [1]);
      expect(await _ids(history, '1000', novels: true), [1]);
      expect(await history.count('1000'), 2);
    });

    test('the lists run from the last viewed, illustrations and manga apart from novels', () async {
      await history.record('1000', _entry(1, _day), limit: HistoryLimit.standard);
      await history.record('1000', _entry(2, _day.add(const Duration(minutes: 2)), kind: HistoryWorkKind.manga), limit: HistoryLimit.standard);
      await history.record('1000', _entry(3, _day.add(const Duration(minutes: 1)), kind: HistoryWorkKind.ugoira), limit: HistoryLimit.standard);
      await history.record('1000', _entry(4, _day, kind: HistoryWorkKind.novel), limit: HistoryLimit.standard);

      expect(await _ids(history, '1000'), [2, 3, 1]);
      expect(await _ids(history, '1000', novels: true), [4]);
    });

    test('going past the limit deletes the oldest entries of that account only', () async {
      const limit = HistoryLimit.fiveHundred;
      await history.record('1001', _entry(9000, _day), limit: limit);
      for (var index = 0; index < limit.count + 2; index++) {
        await history.record('1000', _entry(index, _day.add(Duration(minutes: index))), limit: limit);
      }

      expect(await history.count('1000'), limit.count);
      final kept = await _ids(history, '1000');
      expect(kept.first, limit.count + 1, reason: 'the newest stays first');
      expect(kept.last, 2, reason: 'the two oldest went');
      expect(await _ids(history, '1001'), [9000]);
    });

    test('counting what a lower limit deletes, and pruning to it, take one account alone', () async {
      for (var index = 0; index < 503; index++) {
        await history.record('1000', _entry(index, _day.add(Duration(minutes: index))), limit: HistoryLimit.tenThousand);
      }
      for (var index = 0; index < 501; index++) {
        await history.record('1001', _entry(index, _day.add(Duration(minutes: index))), limit: HistoryLimit.tenThousand);
      }

      expect(await history.countBeyond('1000', HistoryLimit.fiveHundred), 3);
      expect(await history.countBeyond('1001', HistoryLimit.fiveHundred), 1);
      expect(await history.countBeyond('1000', HistoryLimit.oneThousand), 0);
      await history.prune('1000', HistoryLimit.fiveHundred);
      expect(await history.count('1000'), 500);
      expect(await history.count('1001'), 501, reason: 'another account keeps its entries');
    });

    test('removing one entry and clearing touch only what they name', () async {
      await history.record('1000', _entry(1, _day), limit: HistoryLimit.standard);
      await history.record('1000', _entry(2, _day), limit: HistoryLimit.standard);
      await history.record('1001', _entry(1, _day), limit: HistoryLimit.standard);

      await history.remove('1000', HistoryWorkKind.illust, 1);
      expect(await _ids(history, '1000'), [2]);
      expect(await _ids(history, '1001'), [1]);

      await history.clear('1000');
      expect(await history.count('1000'), 0);
      expect(await _ids(history, '1001'), [1]);
    });

    test('removing a novel or clearing the history keeps where its novels were left off; resetting forgets that alone', () async {
      final progress = ReadingProgress(offset: 300, totalLength: 900, updatedAt: _day);
      await history.record('1000', _entry(7, _day, kind: HistoryWorkKind.novel), limit: HistoryLimit.standard);
      await history.record('1000', _entry(8, _day, kind: HistoryWorkKind.novel), limit: HistoryLimit.standard);
      await history.saveReadingProgress('1000', 7, progress);
      await history.saveReadingProgress('1000', 8, progress);
      await history.saveReadingProgress('1001', 7, progress);

      await history.remove('1000', HistoryWorkKind.novel, 7);
      expect((await history.readingProgress('1000', 7))?.offset, 300, reason: 'removing the row keeps the position');
      await history.clear('1000');
      expect(await history.count('1000'), 0);
      expect((await history.readingProgressOf('1000', [7, 8])).keys, unorderedEquals([7, 8]), reason: 'clearing keeps every position');

      await history.record('1000', _entry(9, _day), limit: HistoryLimit.standard);
      await history.clearReadingProgress('1000');
      expect(await history.readingProgressOf('1000', [7, 8]), isEmpty);
      expect(await _ids(history, '1000'), [9], reason: 'resetting positions keeps the history');
      expect(await history.readingProgress('1001', 7), isNotNull, reason: 'another account keeps its positions');
    });

    test('clearing an empty history keeps the positions too', () async {
      await history.saveReadingProgress('1000', 7, ReadingProgress(offset: 300, totalLength: 900, updatedAt: _day));
      await history.clear('1000');
      expect(await history.readingProgress('1000', 7), isNotNull);
    });
  });

  group('recording', () {
    test('a viewed illustration and novel are kept for the current account', () async {
      await recordIllustView(AppSettings.accounts.activeId, sampleIllusts(count: 1, kind: 'manga').single);
      await recordNovelView(AppSettings.accounts.activeId, sampleNovels(count: 1).single);

      final illust = (await history.list('1000', novels: false)).single;
      expect(illust.kind, HistoryWorkKind.manga);
      expect(illust.workId, 90000);
      expect(illust.title, 'Sample work 1');
      expect(illust.pageCount, 3);
      expect(illust.aspectRatio, 1);
      final novel = (await history.list('1000', novels: true)).single;
      expect(novel.workId, 70000);
      expect(novel.textLength, 12000);
    });

    test('the accounts keep their own history', () async {
      await recordIllustView(AppSettings.accounts.activeId, sampleIllusts(count: 1).single);
      AppSettings.accounts = AppSettings.accounts.activate(sampleSecondAccount, DateTime.now());
      await recordIllustView(AppSettings.accounts.activeId, sampleIllusts(count: 2).last);

      expect(await _ids(history, '1000'), [90000]);
      expect(await _ids(history, '1001'), [90001]);
    });

    test('turning recording off records nothing and deletes nothing', () async {
      await recordIllustView(AppSettings.accounts.activeId, sampleIllusts(count: 1).single);
      AppSettings.recordHistory = false;
      await recordIllustView(AppSettings.accounts.activeId, sampleIllusts(count: 2).last);
      await recordNovelView(AppSettings.accounts.activeId, sampleNovels(count: 1).single);

      expect(await _ids(history, '1000'), [90000]);
      expect(await history.count('1000'), 1);
      AppSettings.recordHistory = true;
      await recordNovelView(AppSettings.accounts.activeId, sampleNovels(count: 1).single);
      expect(await history.count('1000'), 2);
    });

    test('loading a work detail records nothing by itself, even after the account changed', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final illust = container.read(illustDetailProvider(IllustDetailArgs(illust: sampleIllusts(count: 1).single)).future);
      final novel = container.read(novelDetailProvider(NovelDetailArgs(novel: sampleNovels(count: 1).single)).future);
      AppSettings.accounts = AppSettings.accounts.activate(sampleSecondAccount, DateTime.now());
      await illust;
      await novel;
      await pumpEventQueue();
      expect(await history.count('1000'), 0);
      expect(await history.count('1001'), 0, reason: 'a load finishing under another account is not its visit');
    });

    test('a visit is noted in the account it was made in, whichever is current when it is written', () async {
      final visit = recordIllustView('1000', sampleIllusts(count: 1).single);
      AppSettings.accounts = AppSettings.accounts.activate(sampleSecondAccount, DateTime.now());
      await visit;
      expect(await _ids(history, '1000'), [90000]);
      expect(await history.count('1001'), 0);
    });
    test('nothing is recorded while signed out', () async {
      AppSettings.accounts = AppSettings.accounts.deactivated();
      await recordIllustView(AppSettings.accounts.activeId, sampleIllusts(count: 1).single);

      expect(await history.count('1000'), 0);
    });

    test('an unknown stored limit means the standard one', () async {
      await AppSettings.initialize(
        store: SampleSettingsStore({
          ...accountSettings(),
          'historyLimit': 'forever',
          'historyLimits': {'1000': 'forever'},
        }),
      );
      expect(AppSettings.historyLimit, HistoryLimit.standard);
      expect(AppSettings.historyLimitOf('1000'), HistoryLimit.standard);
    });

    test('a limit saved for the device applies to each account until it chooses its own', () async {
      await AppSettings.initialize(store: SampleSettingsStore({...accountSettings(), 'historyLimit': HistoryLimit.tenThousand.name}));
      expect(AppSettings.historyLimitOf('1000'), HistoryLimit.tenThousand);
      expect(AppSettings.historyLimitOf('1001'), HistoryLimit.tenThousand);
      AppSettings.setHistoryLimit('1000', HistoryLimit.fiveHundred);
      expect(AppSettings.historyLimitOf('1000'), HistoryLimit.fiveHundred);
      expect(AppSettings.historyLimitOf('1001'), HistoryLimit.tenThousand, reason: 'another account keeps the saved limit');
      expect(AppSettings.historyLimit, HistoryLimit.tenThousand);
    });

    test('a later visit in another account keeps to that account\'s limit, not the current one\'s', () async {
      AppSettings.setHistoryLimit('1000', HistoryLimit.fiveHundred);
      for (var index = 0; index < 600; index++) {
        await history.record('1001', _entry(index, _day.add(Duration(minutes: index))), limit: HistoryLimit.tenThousand);
      }
      await recordIllustView('1001', sampleIllusts(count: 1).single);
      expect(await history.count('1001'), 601);
    });
  });

  test('signing out of an account deletes its browsing history and its search history', () async {
    final apis = FakeAccountApis();
    addTearDown(apis.restore);
    history = historyRepository;
    final book = AppSettings.accounts;
    AppSettings.accounts = book.withEntry(book.entry('1001')!.copyWith(searchHistory: const ['cat', 'miku']));
    await history.record('1001', _entry(1, _day), limit: HistoryLimit.standard);
    await history.record('1000', _entry(2, _day), limit: HistoryLimit.standard);
    expect(AppSettings.accounts.entry('1001')!.searchHistory, ['cat', 'miku']);

    await removePixivAccount('1001');

    expect(await history.count('1001'), 0);
    expect(AppSettings.accounts.entry('1001'), isNull, reason: 'the search history is part of the stored account');
    expect(await _ids(history, '1000'), [2]);
    expect(AppSettings.accounts.entry('1000')!.searchHistory, isEmpty);
  });

  test('removing an account forgets its reading positions too, with or without a history, and only its own', () async {
    final apis = FakeAccountApis();
    addTearDown(apis.restore);
    history = historyRepository;
    final progress = ReadingProgress(offset: 300, totalLength: 900, updatedAt: _day);
    await history.saveReadingProgress('1001', 7, progress);
    await history.saveReadingProgress('1000', 7, progress);
    expect(await history.count('1001'), 0, reason: 'no history, only a position');

    await removePixivAccount('1001');

    expect(await history.readingProgress('1001', 7), isNull);
    expect(await history.readingProgress('1000', 7), isNotNull);
  });

  test('a visit or a position written late for a removed account keeps nothing', () async {
    final apis = FakeAccountApis();
    addTearDown(apis.restore);
    history = historyRepository;
    final saving = saveReadingProgress('1001', 7, offset: 300, totalLength: 900);
    final removing = removePixivAccount('1001');
    // Issued once the account left the book, before another one is current.
    final late = saveReadingProgress('1001', 8, offset: 300, totalLength: 900);
    final visit = recordIllustView('1001', sampleIllusts(count: 1).single);
    await Future.wait([saving, removing, late, visit]);

    expect(await history.readingProgressOf('1001', [7, 8]), isEmpty);
    expect(await history.count('1001'), 0);
  });

  group('settings', () {
    Future<void> openHistory(WidgetTester tester) async {
      await mountPilotPage(tester, const SettingsPage(), settings: accountSettings());
      await tester.tap(find.text(t.history.title).first);
      await settlePilot(tester, frames: 4);
    }

    Future<void> seed(WidgetTester tester, Future<void> Function(HistoryRepository history) fill) async {
      await tester.runAsync(() => fill(historyRepository));
    }

    Future<int> count(WidgetTester tester, String account) async => (await tester.runAsync(() => historyRepository.count(account)))!;

    Future<void> chooseLimit(WidgetTester tester, HistoryLimit limit) async {
      await tester.tap(find.byType(FrostPicker<HistoryLimit>));
      await settlePilot(tester, frames: 6);
      await tester.tap(find.text('${limit.count}').last);
      await settlePilot(tester, frames: 6);
    }

    Future<void> fillPast500(HistoryRepository history) async {
      for (var index = 0; index < 502; index++) {
        await history.record('1000', _entry(index, _day.add(Duration(minutes: index))), limit: HistoryLimit.tenThousand);
      }
    }

    testWidgets('the section sits between Downloads and Accounts and has the switch, the limit and the clear row', (tester) async {
      await mountPilotPage(tester, const SettingsPage(), size: phoneSize, settings: accountSettings());
      final rows = tester
          .widgetList<FrostListRow>(find.descendant(of: find.byType(FrostGroupedSection), matching: find.byType(FrostListRow)))
          .map((row) => row.title);
      expect(rows.toList(), [
        t.settings.theme.title,
        t.settings.language.title,
        t.settings.images.title,
        t.settings.proxy.title,
        t.settings.downloads.title,
        t.history.title,
        t.block.title,
        t.settings.account.title,
      ]);

      await openHistory(tester);
      expect(find.text(t.history.record), findsOneWidget);
      expect(find.text(t.history.limit), findsOneWidget);
      expect(find.text(t.history.clear), findsOneWidget);
      expect(AppSettings.recordHistory, isTrue, reason: 'on by default');
      expect(AppSettings.historyLimit, HistoryLimit.standard);
    });

    testWidgets('Manage accounts still opens Accounts', (tester) async {
      await mountPilotPage(tester, const SettingsPage(openAccount: true), size: phoneSize, settings: accountSettings());
      expect(find.text(t.accounts.add), findsOneWidget);
      expect(find.text(t.history.record), findsNothing);
    });

    testWidgets('the switch turns recording off and on', (tester) async {
      await openHistory(tester);
      await tester.tap(find.text(t.history.record));
      await settlePilot(tester, frames: 4);
      expect(AppSettings.recordHistory, isFalse);
      await tester.tap(find.text(t.history.record));
      await settlePilot(tester, frames: 4);
      expect(AppSettings.recordHistory, isTrue);
    });

    testWidgets('lowering the limit names how many entries go; cancelling keeps the limit and the entries', (tester) async {
      await openHistory(tester);
      await seed(tester, fillPast500);

      await chooseLimit(tester, HistoryLimit.fiveHundred);
      expect(find.text(t.history.lowerLimitMessage(count: 2)), findsOneWidget);
      await tester.tap(find.text(t.frost.cancel).last);
      await settlePilot(tester, frames: 6);

      expect(AppSettings.historyLimit, HistoryLimit.standard);
      expect(await count(tester, '1000'), 502);
    });

    testWidgets('confirming applies the lower limit and deletes the oldest entries at once', (tester) async {
      await openHistory(tester);
      await seed(tester, fillPast500);

      await chooseLimit(tester, HistoryLimit.fiveHundred);
      await tester.tap(find.text(t.history.lowerLimitConfirm).last);
      await settlePilot(tester, frames: 6);

      expect(AppSettings.historyLimitOf('1000'), HistoryLimit.fiveHundred);
      expect(await count(tester, '1000'), 500);
    });

    testWidgets('a limit nothing exceeds applies without a question', (tester) async {
      await openHistory(tester);
      await seed(tester, (history) => history.record('1000', _entry(1, _day), limit: HistoryLimit.standard));

      await chooseLimit(tester, HistoryLimit.fiveHundred);

      expect(find.text(t.history.lowerLimitTitle), findsNothing);
      expect(AppSettings.historyLimitOf('1000'), HistoryLimit.fiveHundred);
      expect(await count(tester, '1000'), 1);
    });

    testWidgets('clearing asks first and clears the current account only', (tester) async {
      await openHistory(tester);
      await seed(tester, (history) async {
        await history.record('1000', _entry(1, _day), limit: HistoryLimit.standard);
        await history.record('1001', _entry(2, _day), limit: HistoryLimit.standard);
      });

      await tester.tap(find.text(t.history.clear));
      await settlePilot(tester, frames: 6);
      expect(await count(tester, '1000'), 1, reason: 'nothing happens before the confirmation');
      await tester.tap(find.text(t.history.clearConfirm).last);
      await settlePilot(tester, frames: 6);

      expect(await count(tester, '1000'), 0);
      expect(await count(tester, '1001'), 1);
    });

    Future<ReadingProgress?> position(WidgetTester tester, String account, int novelId) async =>
        tester.runAsync<ReadingProgress?>(() => historyRepository.readingProgress(account, novelId));

    testWidgets('clearing says reading positions stay, and keeps them', (tester) async {
      await openHistory(tester);
      await seed(tester, (history) async {
        await history.record('1000', _entry(7, _day, kind: HistoryWorkKind.novel), limit: HistoryLimit.standard);
        await history.saveReadingProgress('1000', 7, ReadingProgress(offset: 300, totalLength: 900, updatedAt: _day));
      });
      await tester.tap(find.text(t.history.clear));
      await settlePilot(tester, frames: 6);
      expect(find.text(t.history.clearMessage), findsOneWidget);
      await tester.tap(find.text(t.history.clearConfirm).last);
      await settlePilot(tester, frames: 6);
      expect(await count(tester, '1000'), 0);
      expect((await position(tester, '1000', 7))?.offset, 300);
    });

    testWidgets('resetting reading positions asks first, forgets this account\'s positions and keeps its history', (tester) async {
      await openHistory(tester);
      await seed(tester, (history) async {
        await history.record('1000', _entry(7, _day, kind: HistoryWorkKind.novel), limit: HistoryLimit.standard);
        await history.saveReadingProgress('1000', 7, ReadingProgress(offset: 300, totalLength: 900, updatedAt: _day));
        await history.saveReadingProgress('1001', 7, ReadingProgress(offset: 300, totalLength: 900, updatedAt: _day));
      });
      await tester.tap(find.text(t.history.resetProgress));
      await settlePilot(tester, frames: 6);
      expect(find.text(t.history.resetProgressMessage), findsOneWidget);
      await tester.tap(find.text(t.frost.cancel).last);
      await settlePilot(tester, frames: 6);
      expect(await position(tester, '1000', 7), isNotNull, reason: 'cancelling keeps them');

      await tester.tap(find.text(t.history.resetProgress));
      await settlePilot(tester, frames: 6);
      await tester.tap(find.text(t.history.resetProgressConfirm).last);
      await settlePilot(tester, frames: 6);
      expect(await position(tester, '1000', 7), isNull);
      expect(await position(tester, '1001', 7), isNotNull, reason: 'another account keeps its positions');
      expect(await count(tester, '1000'), 1, reason: 'the history stays');
    });

    testWidgets('lowering the limit counts and deletes this account\'s entries only, and leaves the others\' limit', (tester) async {
      await openHistory(tester);
      await seed(tester, (history) async {
        await fillPast500(history);
        for (var index = 0; index < 510; index++) {
          await history.record('1001', _entry(index, _day.add(Duration(minutes: index))), limit: HistoryLimit.tenThousand);
        }
      });
      expect(find.text(t.history.limitScope), findsOneWidget);
      await chooseLimit(tester, HistoryLimit.fiveHundred);
      expect(find.text(t.history.lowerLimitMessage(count: 2)), findsOneWidget, reason: 'the other account\'s ten are not counted');
      await tester.tap(find.text(t.history.lowerLimitConfirm).last);
      await settlePilot(tester, frames: 6);
      expect(await count(tester, '1000'), 500);
      expect(await count(tester, '1001'), 510);
      expect(AppSettings.historyLimitOf('1001'), HistoryLimit.standard);
      await tester.runAsync(() => recordIllustView('1001', sampleIllusts(count: 1).single));
      expect(await count(tester, '1001'), 511, reason: 'its later visits keep to its own limit');
    });
  });

  test('the history strings exist in all four languages', () => expectLocalesComplete(['history', 'me']));

  group('visits', () {
    Future<void> settleWrites(WidgetTester tester) => tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));

    Future<DateTime?> viewed(WidgetTester tester, {required bool novels}) async =>
        (await tester.runAsync(() => historyRepository.list('1000', novels: novels)))!.firstOrNull?.viewedAt;

    Future<void> leaveAndReturn(WidgetTester tester, Type page) async {
      GoRouter.of(tester.element(find.byType(page))).go('/elsewhere');
      await settlePilot(tester);
      GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).go('/');
      await settlePilot(tester);
      await settleWrites(tester);
    }

    testWidgets('a kept novel notes one visit however its page rebuilds or reloads, and another when entered again', (tester) async {
      final novel = sampleNovels(count: 1).single;
      await mountPilotPage(
        tester,
        NovelDetailPage(novel: novel),
        settings: accountSettings(),
        history: history,
      );
      await settleWrites(tester);
      final first = await viewed(tester, novels: true);
      expect(first, isNotNull);

      final container = ProviderScope.containerOf(tester.element(find.byType(NovelDetailPage)));
      await tester.runAsync(() => container.read(novelDetailProvider(NovelDetailArgs(novel: novel)).notifier).reload());
      await settlePilot(tester);
      await settleWrites(tester);
      expect(await viewed(tester, novels: true), first, reason: 'reloading is no visit');

      await leaveAndReturn(tester, NovelDetailPage);
      expect((await viewed(tester, novels: true))!.isAfter(first!), isTrue, reason: 'the novel stayed loaded, yet entering again is a visit');
    });

    testWidgets('an illustration page notes its visit once', (tester) async {
      await mountPilotPage(
        tester,
        IllustDetailPage(illust: sampleIllusts(count: 1).single),
        settings: accountSettings(),
        history: history,
      );
      await settleWrites(tester);
      final first = await viewed(tester, novels: false);
      expect(first, isNotNull);
      await tester.pump(const Duration(milliseconds: 50));
      await settleWrites(tester);
      expect(await viewed(tester, novels: false), first);
    });

    testWidgets('with recording off a kept novel is not noted, yet where it was left off still comes back', (tester) async {
      final novel = sampleNovels(count: 1).single;
      await tester.runAsync(() => history.saveReadingProgress('1000', novel.id, ReadingProgress(offset: 300, totalLength: 900, updatedAt: _day)));
      await mountPilotPage(
        tester,
        NovelDetailPage(novel: novel),
        settings: {...accountSettings(), 'recordHistory': false},
        history: history,
      );
      await settleWrites(tester);
      await leaveAndReturn(tester, NovelDetailPage);
      expect(await viewed(tester, novels: true), isNull);
      final container = ProviderScope.containerOf(tester.element(find.byType(NovelDetailPage)));
      final progress = await tester.runAsync(() => container.read(novelReadingProgressProvider(novel.id).future));
      expect(progress?.offset, 300);
    });
  });

  group('resetting reading positions', () {
    Widget shown() => Consumer(
      builder: (context, ref, _) => Column(
        children: [
          FrostText(switch (ref.watch(novelReadingProgressProvider(7))) {
            AsyncData(:final value) => 'at ${value?.offset}',
            _ => 'reading',
          }),
          FrostButton(label: 'reset', onPressed: () => unawaited(confirmResetReadingProgress(context))),
        ],
      ),
    );

    Future<void> reset(WidgetTester tester) async {
      await tester.tap(find.text('reset'));
      await settlePilot(tester, frames: 6);
      await tester.tap(find.text(t.history.resetProgressConfirm).last);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await settlePilot(tester, frames: 6);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await settlePilot(tester, frames: 2);
    }

    testWidgets('a position already shown is read again and goes', (tester) async {
      await tester.runAsync(() => history.saveReadingProgress('1000', 7, ReadingProgress(offset: 300, totalLength: 900, updatedAt: _day)));
      await mountPilotPage(tester, shown(), settings: accountSettings(), history: history);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await settlePilot(tester, frames: 2);
      expect(find.text('at 300'), findsOneWidget);
      await reset(tester);
      expect(find.text('at null'), findsOneWidget);
    });

    testWidgets('a position still being read when it is reset does not come back', (tester) async {
      final slow = _SlowHistory();
      addTearDown(slow.close);
      historyRepository = slow;
      await tester.runAsync(() => slow.saveReadingProgress('1000', 7, ReadingProgress(offset: 300, totalLength: 900, updatedAt: _day)));
      slow.gate = Completer<void>();
      await mountPilotPage(tester, shown(), settings: accountSettings(), history: slow);
      expect(find.text('reading'), findsOneWidget);
      final first = slow.gate!;
      slow.gate = null;
      await reset(tester);
      first.complete();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await settlePilot(tester, frames: 2);
      expect(find.text('at 300'), findsNothing, reason: 'the read that began before the reset is not shown');
      expect(find.text('at null'), findsOneWidget);
    });
  });
}

/// A history in memory whose position reads wait for [gate] while it is set.
class _SlowHistory extends HistoryRepository {
  _SlowHistory() : super(HistoryDatabase.withExecutor(NativeDatabase.memory()));

  Completer<void>? gate;

  @override
  Future<ReadingProgress?> readingProgress(String account, int novelId) async {
    final waiting = gate;
    final read = await super.readingProgress(account, novelId);
    if (waiting != null) await waiting.future;
    return read;
  }
}
