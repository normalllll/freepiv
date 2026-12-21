import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/core/downloads/download_models.dart';
import 'package:freepiv/features/downloads/logic.dart';
import 'package:freepiv/features/downloads/presentation/download_entry.dart';
import 'package:freepiv/features/downloads/presentation/downloads_page.dart';
import 'package:freepiv/features/fanbox/logic.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/pilot_harness.dart';

var _clock = 0;

DownloadTaskSnapshot _task(
  String name, {
  int illust = 1,
  String? title,
  DownloadStatus status = DownloadStatus.downloaded,
  SaveState saveState = SaveState.saved,
  double progress = 1,
  String? path,
  String? error,
}) {
  final created = DateTime(2026, 11, 7, 10, 0, _clock++);
  return DownloadTaskSnapshot(
    id: name,
    origin: ArtworkPage(illustId: illust, pageIndex: 0),
    source: ArtworkSource(illustId: illust, title: title ?? 'Work $illust', subtitle: 'Artist'),
    title: title ?? 'Work $illust',
    filename: name,
    status: status,
    saveState: saveState,
    receivedBytes: 10,
    totalBytes: 100,
    progress: progress,
    localPath: path,
    error: error,
    log: null,
    createdAt: created,
    updatedAt: created,
  );
}

Future<void> _mount(
  WidgetTester tester,
  Stream<List<DownloadTaskSnapshot>> tasks, {
  Size size = desktopSize,
  double textScale = 1,
  String? focus,
  Map<String, FanboxCollecting> collecting = const {},
}) => mountPilotPage(
  tester,
  DownloadsPage(focusItem: focus),
  size: size,
  textScale: textScale,
  overrides: {
    downloadTasksProvider: downloadTasksProvider.overrideWith((ref) => tasks),
    fanboxDownloadsProvider: fanboxDownloadsProvider.overrideWithValue(collecting),
  },
);

/// A section tab, tapped as a person would.
Finder _tab(String label) => find.descendant(of: find.byType(FrostTabBar), matching: find.text(label));

List<String?> _cards(WidgetTester tester) => tester.widgetList<DownloadItemCard>(find.byType(DownloadItemCard)).map((card) => card.item.source.title).toList();

void main() {
  testWidgets('All is the first tab and the default; in progress puts failures first; completed groups by day', (tester) async {
    await _mount(
      tester,
      Stream.value([
        _task('a.png', illust: 1, status: DownloadStatus.running, saveState: SaveState.none, progress: .4),
        _task('b.png', illust: 2, status: DownloadStatus.failed, saveState: SaveState.none, progress: 0, error: 'Connection reset'),
        _task('c.png', illust: 3, path: 'C:/Downloads/c.png'),
      ]),
    );
    final bar = tester.widget<FrostTabBar>(find.byType(FrostTabBar));
    expect(bar.tabs.map((tab) => tab.label), [t.downloadsPage.all, t.downloadsPage.unfinished, t.settings.downloads.completed]);
    expect(bar.controller!.index, 0, reason: 'All by default');
    List<String?> rows() => tester.widgetList<DownloadItemCard>(find.byType(DownloadItemCard)).map((row) => row.item.source.title).toList();
    expect(rows(), ['Work 2', 'Work 1', 'Work 3'], reason: 'what is in progress, then what is done');
    await tester.tap(_tab(t.downloadsPage.unfinished));
    await settlePilot(tester);
    expect(rows(), ['Work 2', 'Work 1']);
    await tester.tap(_tab(t.settings.downloads.completed));
    await settlePilot(tester);
    expect(tester.widgetList<DownloadItemCard>(find.byType(DownloadItemCard)).map((row) => row.item.source.title), ['Work 3']);
  });

  testWidgets('empty: each tab says there is nothing', (tester) async {
    await _mount(tester, Stream.value(const []));
    expect(find.text(t.downloadsPage.nothingDone), findsOneWidget, reason: 'All');
    await tester.tap(_tab(t.downloadsPage.unfinished));
    await settlePilot(tester);
    expect(find.text(t.downloadsPage.nothingUnfinished), findsOneWidget);
    await tester.tap(_tab(t.settings.downloads.completed));
    await settlePilot(tester);
    expect(find.text(t.downloadsPage.nothingDone), findsOneWidget);
  });

  testWidgets('the header More menu shows only its icon', (tester) async {
    await _mount(tester, Stream.value(const []));
    expectIconOnlyMore(tester);
  });

  testWidgets('loading: placeholder rows stand in', (tester) async {
    await _mount(tester, StreamController<List<DownloadTaskSnapshot>>().stream);
    expect(find.byType(FrostListRow), findsWidgets);
    expect(find.byType(DownloadItemCard), findsNothing);
  });

  testWidgets('error: records that could not be read offer a retry', (tester) async {
    await _mount(tester, Stream.error(StateError('database locked')));
    expect(find.byType(FrostErrorContent), findsOneWidget);
  });

  testWidgets('a failure after the records loaded shows above the list it keeps', (tester) async {
    final records = StreamController<List<DownloadTaskSnapshot>>();
    addTearDown(records.close);
    await _mount(tester, records.stream);
    records.add([_task('a.png', illust: 1, status: DownloadStatus.running, saveState: SaveState.none, progress: .4)]);
    await settlePilot(tester, frames: 3);
    records.addError(StateError('database locked'));
    await settlePilot(tester, frames: 3);
    expect(find.byType(FrostCompactMessage), findsOneWidget);
    expect(find.descendant(of: find.byType(FrostCompactMessage), matching: find.text(t.common.retry)), findsOneWidget);
    expect(tester.widgetList<DownloadItemCard>(find.byType(DownloadItemCard)).map((row) => row.item.source.title), ['Work 1']);
  });

  testWidgets('partial failure: a failed file shows its error in the open item while the others keep going', (tester) async {
    await _mount(
      tester,
      Stream.value([
        _task('ok.png', illust: 4, status: DownloadStatus.running, saveState: SaveState.none, progress: .5),
        _task('bad.png', illust: 4, status: DownloadStatus.failed, saveState: SaveState.none, progress: 0, error: 'HTTP 403'),
      ]),
      focus: const ArtworkSource(illustId: 4, title: 'Work 4').key,
    );
    expect(find.byType(DownloadFileRow), findsNWidgets(2), reason: 'the item the page was opened for is open');
    expect(find.textContaining('HTTP 403'), findsOneWidget);
  });

  testWidgets('/downloads?item= for a completed item opens All with that item open', (tester) async {
    const done = ArtworkSource(illustId: 3, title: 'Work 3');
    final location = Uri.parse(AppLocations.downloads(item: done.key));
    expect(location.path, AppRoute.downloads.path);
    await _mount(
      tester,
      Stream.value([
        _task('a.png', illust: 1, status: DownloadStatus.running, saveState: SaveState.none, progress: .4),
        _task('c.png', illust: 3, path: 'C:/Downloads/c.png'),
      ]),
      focus: location.queryParameters[AppRouteQuery.item],
    );
    expect(tester.widget<FrostTabBar>(find.byType(FrostTabBar)).controller!.index, 0, reason: 'All, where every item is');
    final rows = find.byType(DownloadItemCard).hitTestable();
    expect(tester.widgetList<DownloadItemCard>(rows).map((row) => row.item.source.title), ['Work 1', 'Work 3']);
    expect(tester.widgetList<DownloadItemCard>(rows).map((row) => row.open), [false, true], reason: 'the item is open');
    expect(find.byType(DownloadItemFilesView).hitTestable(), findsOneWidget);
  });

  testWidgets('long titles, file names and paths fit a phone at double text size', (tester) async {
    await _mount(
      tester,
      Stream.value([
        _task('$longText.png', illust: 5, title: longText, status: DownloadStatus.failed, saveState: SaveState.none, progress: 0, error: longText),
        _task('$longText-2.png', illust: 6, title: longText, path: 'C:/Users/$longText/Downloads/$longText.png'),
      ]),
      size: phoneSize,
      textScale: 2,
      focus: const ArtworkSource(illustId: 5, title: 'Work 5').key,
    );
    expectNoLayoutErrors(tester);
    // Three tabs at double size reach past a phone's width.
    tester.widget<FrostTabBar>(find.byType(FrostTabBar)).controller!.index = 2;
    await settlePilot(tester);
    expectNoLayoutErrors(tester);
  });

  group('an item the page was opened for', () {
    /// Many finished items above the target, so it starts out of view.
    List<DownloadTaskSnapshot> history(DownloadTaskSnapshot target, {int failures = 0}) => [
      target,
      for (var index = 0; index < failures; index++)
        _task('f$index.png', illust: 40 + index, status: DownloadStatus.failed, saveState: SaveState.none, progress: 0, error: 'Connection reset'),
      for (var index = 0; index < 10; index++) _task('d$index.png', illust: 60 + index, path: 'C:/Downloads/d$index.png'),
    ];

    Future<void> switchTabs(WidgetTester tester, String target) async {
      for (var pass = 0; pass < 3; pass++) {
        await tester.tap(_tab(t.downloadsPage.unfinished));
        await settlePilot(tester);
        expect(tester.takeException(), isNull);
        await tester.tap(_tab(t.downloadsPage.all));
        await settlePilot(tester);
        expect(tester.takeException(), isNull, reason: 'one item is one card in every tab, however often the tabs change');
        expect(_cards(tester), contains(target));
      }
    }

    for (final (name, target, failures) in [
      (
        'failed',
        _task('x.png', illust: 3, title: 'Sample work 3', status: DownloadStatus.failed, saveState: SaveState.none, progress: 0, error: 'HTTP 403'),
        0,
      ),
      (
        'failed, folded with other failures',
        _task('x.png', illust: 3, title: 'Sample work 3', status: DownloadStatus.failed, saveState: SaveState.none, progress: 0, error: 'HTTP 403'),
        4,
      ),
      ('active', _task('x.png', illust: 3, title: 'Sample work 3', status: DownloadStatus.running, saveState: SaveState.none, progress: .3), 0),
    ]) {
      testWidgets('$name: it stays open and in place across All, Unfinished and back', (tester) async {
        await _mount(
          tester,
          Stream.value(history(target, failures: failures)),
          size: phoneSize,
          focus: target.source.key,
        );
        expect(tester.takeException(), isNull);
        final card = find.byWidgetPredicate((widget) => widget is DownloadItemCard && widget.item.key == target.source.key);
        expect(tester.widget<DownloadItemCard>(card.first).open, isTrue);
        expect(card.hitTestable(), findsOneWidget, reason: 'brought into view on All');

        await tester.tap(_tab(t.downloadsPage.unfinished));
        await settlePilot(tester);
        expect(tester.takeException(), isNull);
        expect(tester.widgetList<DownloadItemCard>(card).map((card) => card.open), everyElement(isTrue), reason: 'open in the other tab too');
        await tester.tap(_tab(t.downloadsPage.all));
        await settlePilot(tester);
        await switchTabs(tester, 'Sample work 3');
        expect(card.hitTestable(), findsOneWidget);
      });
    }

    testWidgets('completed: it is revealed once, and returning to All does not scroll again', (tester) async {
      final target = _task('x.png', illust: 3, title: 'Sample work 3', path: 'C:/Downloads/x.png');
      final records = [
        for (var index = 0; index < 10; index++) _task('d$index.png', illust: 60 + index, path: 'C:/Downloads/d$index.png'),
        // Asked for first, so it is the last of the day.
      ]..insert(0, target);
      await _mount(tester, Stream.value(records), size: phoneSize, focus: target.source.key);
      final card = find.byWidgetPredicate((widget) => widget is DownloadItemCard && widget.item.key == target.source.key);
      expect(card.hitTestable(), findsOneWidget);
      final all = tester.state<ScrollableState>(find.ancestor(of: card.first, matching: find.byType(Scrollable)).first).position;
      expect(all.pixels, greaterThan(0), reason: 'scrolled down to it');
      all.jumpTo(0);
      await settlePilot(tester);
      await tester.tap(_tab(t.settings.downloads.completed));
      await settlePilot(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(_tab(t.downloadsPage.all));
      await settlePilot(tester);
      expect(tester.takeException(), isNull);
      expect(all.pixels, 0, reason: 'the reveal happened once');
    });
  });

  testWidgets('a creator collecting before its first file shows no made-up time, then its file\'s time', (tester) async {
    const creator = FanboxCreatorSource(creatorId: 'kite', title: 'Studio Kite');
    final records = StreamController<List<DownloadTaskSnapshot>>();
    addTearDown(records.close);
    await _mount(tester, records.stream, collecting: {'kite': (source: creator, posts: 0, startedAt: DateTime(2026, 11, 7, 9, 30))});
    records.add(const []);
    await settlePilot(tester, frames: 3);
    String detail() => tester.widget<FrostTaskRow>(find.descendant(of: find.byType(DownloadItemCard), matching: find.byType(FrostTaskRow)).first).detail!;
    expect(detail(), contains(downloadTimeLabel(DateTime(2026, 11, 7, 9, 30))), reason: 'when it was asked for');
    expect(detail(), isNot(contains('1970')));

    final file = DownloadTaskSnapshot(
      id: 'kite-1',
      origin: ContentFile(Uri.parse('https://example.com/1.png')),
      source: creator,
      title: '1.png',
      filename: '1.png',
      status: DownloadStatus.queued,
      saveState: SaveState.none,
      receivedBytes: 0,
      totalBytes: null,
      progress: 0,
      localPath: null,
      error: null,
      log: null,
      createdAt: DateTime(2026, 11, 7, 9, 31),
      updatedAt: DateTime(2026, 11, 7, 9, 31),
    );
    records.add([file]);
    await settlePilot(tester, frames: 3);
    expect(_cards(tester), ['Studio Kite'], reason: 'one item from collecting to its files');
    expect(detail(), contains(downloadTimeLabel(file.createdAt)));
  });

  testWidgets('an item still downloading says which of its files already failed, and Unfinished lists failures and cancellations', (tester) async {
    await _mount(
      tester,
      Stream.value([
        _task('ok.png', illust: 4, status: DownloadStatus.running, saveState: SaveState.none, progress: .5),
        _task('bad.png', illust: 4, status: DownloadStatus.failed, saveState: SaveState.none, progress: 0, error: 'HTTP 403'),
        _task('stop.png', illust: 5, status: DownloadStatus.cancelled, saveState: SaveState.none, progress: 0),
        _task('wait.png', illust: 6, status: DownloadStatus.queued, saveState: SaveState.none, progress: 0),
        _task('done.png', illust: 7, path: 'C:/Downloads/done.png'),
      ]),
    );
    final mixed = tester.widget<DownloadItemCard>(find.byWidgetPredicate((widget) => widget is DownloadItemCard && widget.item.source.title == 'Work 4'));
    expect(mixed.item.state, DownloadItemState.active);
    expect(
      tester.widget<FrostTaskRow>(find.descendant(of: find.byWidget(mixed), matching: find.byType(FrostTaskRow)).first).detail,
      contains(t.settings.downloads.filesFailed(count: 1)),
    );
    await tester.tap(_tab(t.downloadsPage.unfinished));
    await settlePilot(tester);
    expect(_cards(tester), ['Work 5', 'Work 4', 'Work 6'], reason: 'cancelled first, then running, then queued; nothing done');
  });

  test('the downloads strings exist in all four languages', () => expectLocalesComplete(['downloadsPage', 'downloadEntry', 'settings']));
}
