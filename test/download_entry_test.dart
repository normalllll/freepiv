import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/app/router/app_navigation.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router_shell.dart';
import 'package:freepiv/core/downloads/download_manager.dart';
import 'package:freepiv/core/downloads/download_models.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/downloads/presentation/download_entry.dart';
import 'package:freepiv/features/fanbox/logic.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:go_router/go_router.dart';

const _work = ArtworkSource(illustId: 101, title: 'Summer sketches');
const _creator = FanboxCreatorSource(creatorId: 'kite', title: 'Studio Kite');

var _clock = 0;

DownloadTaskSnapshot _task(
  String filename, {
  DownloadSource source = _work,
  DownloadStatus status = DownloadStatus.downloaded,
  SaveState saveState = SaveState.saved,
  double progress = 1,
  bool generated = false,
}) {
  final created = DateTime(2026, 10, 5, 12, 0, _clock++);
  return DownloadTaskSnapshot(
    id: filename,
    origin: ContentFile(generated ? generatedDownloadAddress('ugoira', filename) : Uri.parse('https://example.com/$filename')),
    source: source,
    title: filename,
    filename: filename,
    status: status,
    saveState: saveState,
    receivedBytes: 0,
    totalBytes: 100,
    progress: progress,
    localPath: null,
    error: null,
    log: null,
    createdAt: created,
    updatedAt: created,
  );
}

/// Retries that wait on [gate], then fail.
class _SlowFailingManager implements DownloadManager {
  _SlowFailingManager(this.tasks);

  final List<DownloadTaskSnapshot> tasks;
  final gate = Completer<void>();
  final retried = <String>[];

  @override
  bool canRemake(String jobId) => false;

  @override
  Future<List<DownloadTaskSnapshot>> listTasks({int? illustId, DownloadStatus? status, SaveState? saveState}) async => tasks;

  @override
  Future<void> retry(String jobId) async {
    retried.add(jobId);
    await gate.future;
    throw StateError('offline');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('activity', () {
    test('no record has nothing to list and no count', () {
      final activity = downloadActivityOf(const []);
      expect(activity.items, isEmpty);
      expect(activity.badge, 0);
    });

    test('finished history alone is listed, without a count', () {
      final activity = downloadActivityOf([_task('a.png')]);
      expect(activity.items, hasLength(1));
      expect(activity.badge, 0);
      expect(activity.progress, isNull);
    });

    test('a creator being collected is listed before any file', () {
      expect(downloadActivityOf(const [], collecting: [(source: _creator, posts: 3, startedAt: DateTime(2026, 10, 5))]).items, hasLength(1));
    });

    test('the count is what is still going, with the overall progress', () {
      final activity = downloadActivityOf([
        _task('a.png'),
        _task('b.png', status: DownloadStatus.running, saveState: SaveState.none, progress: .5),
        _task('c.png', status: DownloadStatus.queued, saveState: SaveState.none, progress: 0),
      ]);
      expect(activity.badge, 2);
      expect(activity.badgeTone, FrostCountBadgeTone.accent);
      expect(activity.progress, closeTo(.25, .001));
    });

    test('failures take the count over, in the negative tone', () {
      final activity = downloadActivityOf([
        _task('b.png', status: DownloadStatus.running, saveState: SaveState.none, progress: .5),
        _task('f.png', status: DownloadStatus.failed, saveState: SaveState.none, progress: 0),
        _task('g.png', status: DownloadStatus.downloaded, saveState: SaveState.failed),
      ]);
      expect(activity.badge, 2);
      expect(activity.badgeTone, FrostCountBadgeTone.negative);
    });
  });

  group('shell', () {
    // Whether the entry's panel was still up when each page was pushed.
    final panelUpAtPush = <bool>[];

    Future<void> mount(
      WidgetTester tester,
      List<DownloadTaskSnapshot> tasks, {
      DownloadManager? manager,
      Size size = const Size(1147, 717),
      double textScale = 1,
      Stream<List<DownloadTaskSnapshot>>? updates,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      panelUpAtPush.clear();
      final key = GlobalKey<NavigatorState>();
      final router = GoRouter(
        routes: [
          ShellRoute(
            navigatorKey: key,
            observers: [_PushProbe(() => panelUpAtPush.add(find.byType(DownloadEntryPanel).evaluate().isNotEmpty))],
            builder: (context, state, child) => RouterShell(
              location: state.uri,
              selectedIndex: 0,
              routeDepth: 0,
              onBack: () {},
              onBackToFirst: () {},
              onDestinationSelected: (_) {},
              onSecondarySelected: (route) => GoRouter.of(context).push(route.path),
              child: child,
            ),
            routes: [
              GoRoute(
                path: AppRoute.home.path,
                builder: (_, _) => const SizedBox.expand(key: ValueKey('page')),
              ),
              GoRoute(path: AppRoute.downloads.path, builder: (_, state) => Text('downloads ${state.uri}')),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            downloadTasksProvider.overrideWith((ref) => updates ?? Stream.value(tasks)),
            fanboxDownloadsProvider.overrideWithValue(const {}),
            if (manager != null) downloadManagerProvider.overrideWithValue(manager),
          ],
          child: TranslationProvider(
            child: FrostApp.router(config: freepivFrostConfig, routerConfig: router, title: 'freepiv'),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    FrostShell shell(WidgetTester tester) => tester.widget<FrostShell>(find.byType(FrostShell));

    testWidgets('without records the sidebar still has the one entry', (tester) async {
      await mount(tester, const []);
      expect(shell(tester).taskEntry!.visible, isTrue);
      expect(find.byType(FrostShellTaskButton), findsOneWidget);
      expect(shell(tester).destinations.map((destination) => destination.label), isNot(contains(t.navigation.downloads)));
    });

    testWidgets('the bottom-bar layout builds no entry over the page; the sidebar has the button', (tester) async {
      late Widget floating, sidebar;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            floating = appDownloadTaskEntry(sidebar: false).builder(context, FrostShellTaskEntryPlacement.floating);
            sidebar = appDownloadTaskEntry(sidebar: true).builder(context, FrostShellTaskEntryPlacement.sidebar);
            return const SizedBox.shrink();
          },
        ),
      );
      expect(floating, isNot(isA<DownloadEntryButton>()));
      expect(sidebar, isA<DownloadEntryButton>());
      expect(appDownloadTaskEntry(sidebar: false).visible, isFalse);
      expect(appDownloadTaskEntry(sidebar: true).visible, isTrue);
      expect(appDownloadTaskEntry(sidebar: true, hidden: true).visible, isFalse);
    });

    for (final locale in AppLocale.values) {
      testWidgets('${locale.name}: Downloads is whole beside its count and progress, and the page edge stays put', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        await tester.runAsync(() => LocaleSettings.setLocale(locale));
        addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.enUs));
        final running = _task('b.png', status: DownloadStatus.running, saveState: SaveState.none, progress: .5);
        final failed = _task('f.png', status: DownloadStatus.failed, saveState: SaveState.none, progress: 0);
        await AppSettings.initialize(store: SampleSettingsStore({...sampleSettings, 'sidebarExpanded': true}));
        addTearDown(() => AppSettings.initialize(store: SampleSettingsStore(sampleSettings)));
        final updates = StreamController<List<DownloadTaskSnapshot>>();
        addTearDown(updates.close);
        await mount(tester, const [], updates: updates.stream);
        final edges = <double>{};
        for (final (tasks, badge) in [
          (<DownloadTaskSnapshot>[], 0),
          ([running], 1),
          ([running, failed], 1),
        ]) {
          updates.add(tasks);
          await tester.pumpAndSettle();
          expect(tester.widget<FrostShellTaskButton>(find.byType(FrostShellTaskButton)).badge, badge);
          expect(shell(tester).taskEntry!.sidebarLabel, t.navigation.downloads);
          final label = find.descendant(
            of: find.byType(FrostShellTaskButton),
            matching: find.byWidgetPredicate((widget) => widget is RichText && widget.text.toPlainText() == t.navigation.downloads),
          );
          final paragraph = tester.renderObject<RenderParagraph>(label);
          expect(paragraph.getMaxIntrinsicWidth(double.infinity), lessThanOrEqualTo(paragraph.size.width + .5));
          edges.add(tester.getRect(find.byKey(const ValueKey('page'))).left);
        }
        expect(edges, hasLength(1));
        debugDefaultTargetPlatformOverride = null;
      });
    }

    testWidgets('the entry carries the count', (tester) async {
      await mount(tester, [
        _task('b.png', status: DownloadStatus.running, saveState: SaveState.none, progress: .5),
        _task('f.png', status: DownloadStatus.failed, saveState: SaveState.none, progress: 0),
      ]);
      final entry = shell(tester).taskEntry!;
      expect(entry.visible, isTrue);
      final button = tester.widget<FrostShellTaskButton>(find.byType(FrostShellTaskButton));
      expect(button.badge, 1);
      expect(button.badgeTone, FrostCountBadgeTone.negative);
      expect(appDestinationIndexForPath(AppRoute.downloads.path), isNull);
    });

    for (final (label, tasks, offered) in [
      ('only a GIF that cannot be made again', [_task('g.gif', status: DownloadStatus.failed, saveState: SaveState.none, progress: 0, generated: true)], false),
      (
        'such a GIF and a failed download',
        [
          _task('g.gif', status: DownloadStatus.failed, saveState: SaveState.none, progress: 0, generated: true),
          _task('f.png', status: DownloadStatus.failed, saveState: SaveState.none, progress: 0),
        ],
        true,
      ),
    ]) {
      testWidgets('the panel offers Retry failed only for what it can retry: $label', (tester) async {
        await mount(tester, tasks, manager: _SlowFailingManager(tasks));
        await tester.tap(find.byType(FrostShellTaskButton));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(FrostButton, t.downloadEntry.retryFailed), offered ? findsWidgets : findsNothing);
      });
    }

    testWidgets('Retry failed in the panel runs once at a time and says when it fails', (tester) async {
      final failed = _task('f.png', status: DownloadStatus.failed, saveState: SaveState.none, progress: 0);
      final manager = _SlowFailingManager([failed]);
      await mount(tester, [failed], manager: manager);
      await tester.tap(find.byType(FrostShellTaskButton));
      await tester.pumpAndSettle();
      FrostButton retryFailed() => tester.widget<FrostButton>(find.widgetWithText(FrostButton, t.downloadEntry.retryFailed).hitTestable().first);
      retryFailed().onPressed!();
      await tester.pump();
      expect(retryFailed().onPressed, isNull, reason: 'busy while it runs');
      expect(manager.retried, ['f.png']);
      manager.gate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining(t.settings.downloads.actionFailed), findsOneWidget);
      expect(retryFailed().onPressed, isNotNull, reason: 'it can be tried again');
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('the sidebar entry opens its panel, and a row opens that item', (tester) async {
      await mount(tester, [_task('b.png', status: DownloadStatus.running, saveState: SaveState.none, progress: .5)]);
      await tester.tap(find.byType(FrostShellTaskButton));
      await tester.pumpAndSettle();
      expect(find.byType(DownloadEntryPanel), findsOneWidget);
      expect(find.text('Files 1 · Active 1 · Saved 0').hitTestable(), findsOneWidget);
      expect(find.text('50%').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Summer sketches'));
      await tester.pumpAndSettle();
      expect(find.byType(DownloadEntryPanel), findsNothing);
      expect(find.text('downloads ${AppLocations.downloads(item: _work.key)}'), findsOneWidget);
    });

    testWidgets('the sidebar panel keeps one size, empty or full, and lists every item', (tester) async {
      Future<Size> opened(List<DownloadTaskSnapshot> tasks) async {
        await mount(tester, tasks);
        await tester.tap(find.byType(FrostShellTaskButton));
        await tester.pumpAndSettle();
        return tester.getSize(find.byType(DownloadEntryPanel));
      }

      final empty = await opened(const []);
      expect(find.text(t.settings.downloads.noTasks).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      final items = [
        for (var index = 0; index < 12; index++)
          DownloadTaskSnapshot(
            id: 'file$index',
            origin: ContentFile(Uri.parse('https://example.com/file$index')),
            source: ArtworkSource(illustId: 200 + index, title: 'Work $index'),
            title: 'file$index',
            filename: 'file$index',
            status: DownloadStatus.downloaded,
            saveState: SaveState.saved,
            receivedBytes: 2048,
            totalBytes: 2048,
            progress: 1,
            localPath: null,
            error: null,
            log: null,
            createdAt: DateTime(2026, 10, 5, 12, 0, index),
            updatedAt: DateTime(2026, 10, 5, 12, 0, index),
          ),
      ];
      await tester.pumpWidget(const SizedBox());
      final full = await opened(items);
      expect(full, empty);
      expect(tester.takeException(), isNull);
      final list = tester.state<ScrollableState>(find.descendant(of: find.byType(FrostLoadingScrollView), matching: find.byType(Scrollable)).first).position;
      expect(list.maxScrollExtent, greaterThan(0));
      list.jumpTo(list.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('Work 0').hitTestable(), findsOneWidget, reason: 'the oldest of twelve is reachable');
    });

    testWidgets('the panel lists items in the downloads page order and counts every state of file', (tester) async {
      DownloadTaskSnapshot of(int work, String name, DownloadStatus status, {SaveState saveState = SaveState.none, double progress = 0}) => _task(
        name,
        source: ArtworkSource(illustId: work, title: 'Work $work'),
        status: status,
        saveState: saveState,
        progress: progress,
      );
      await mount(tester, [
        of(1, 'done.png', DownloadStatus.downloaded, saveState: SaveState.saved, progress: 1),
        of(2, 'queued.png', DownloadStatus.queued),
        of(3, 'paused.png', DownloadStatus.paused, progress: .3),
        of(4, 'running.png', DownloadStatus.running, progress: .5),
        of(5, 'cancelled.png', DownloadStatus.cancelled),
        of(6, 'failed.png', DownloadStatus.failed),
        // A work still downloading one file after another failed.
        of(7, 'mixed-ok.png', DownloadStatus.running, progress: .2),
        of(7, 'mixed-bad.png', DownloadStatus.failed),
      ]);
      await tester.tap(find.byType(FrostShellTaskButton));
      await tester.pumpAndSettle();
      final labels = t.settings.downloads;
      expect(
        find.text('${labels.files} 8 · ${labels.active} 4 · ${labels.saved} 1').hitTestable(),
        findsOneWidget,
        reason: 'paused files are active, as their items are',
      );
      expect(find.text(' · ${labels.failed} 2').hitTestable(), findsOneWidget);
      expect(find.text(' · ${labels.cancelled} 1').hitTestable(), findsOneWidget);
      final titles = tester
          .widgetList<FrostTaskRow>(find.descendant(of: find.byType(DownloadEntryPanel), matching: find.byType(FrostTaskRow)))
          .map((row) => row.title);
      expect(titles.take(3), ['Work 6', 'Work 5', 'Work 7'], reason: 'failed and cancelled first, then what is running, as on the downloads page');
      final mixed = tester.widget<FrostTaskRow>(find.widgetWithText(FrostTaskRow, 'Work 7'));
      expect(mixed.detail, contains(labels.filesFailed(count: 1)), reason: 'a failure shows while the rest goes on');
      expect(mixed.actions.map((action) => action.label), [t.common.retry], reason: 'and it can be retried');
    });

    for (final (name, size, textScale) in [
      ('the sidebar\'s anchored panel', const Size(1147, 717), 1.0),
      ('the sidebar\'s anchored panel at large text', const Size(1147, 717), 2.0),
    ]) {
      testWidgets('$name closes before a row or See all opens the downloads page', (tester) async {
        await mount(
          tester,
          [_task('b.png', status: DownloadStatus.running, saveState: SaveState.none, progress: .5)],
          size: size,
          textScale: textScale,
        );
        for (final (target, location) in [
          (find.text('Summer sketches'), AppLocations.downloads(item: _work.key)),
          (find.text(t.downloadEntry.viewAll), AppRoute.downloads.path),
        ]) {
          await tester.tap(find.byType(FrostShellTaskButton));
          await tester.pumpAndSettle();
          expect(find.byType(DownloadEntryPanel), findsOneWidget);
          await tester.ensureVisible(target.hitTestable());
          await tester.pumpAndSettle();
          await tester.tap(target.hitTestable());
          await tester.pumpAndSettle();
          expect(find.byType(DownloadEntryPanel), findsNothing);
          expect(find.text('downloads $location'), findsOneWidget);
          expect(panelUpAtPush.last, isFalse, reason: 'the panel was closed before the page opened');
          GoRouter.of(tester.element(find.text('downloads $location'))).pop();
          await tester.pumpAndSettle();
        }
        expect(panelUpAtPush, everyElement(isFalse));
      });
    }
  });
}

/// Reports every push over a page on the navigator it watches.
class _PushProbe extends NavigatorObserver {
  _PushProbe(this.onPush);

  final VoidCallback onPush;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // The first page comes up before anything is laid out.
    if (previousRoute != null) onPush();
  }
}
