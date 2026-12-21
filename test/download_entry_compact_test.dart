import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/app.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/app_router.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/downloads/presentation/download_entry.dart';
import 'package:freepiv/features/downloads/presentation/download_flight.dart';
import 'package:freepiv/features/downloads/presentation/downloads_page.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/ui/compositions/work_actions.dart';
import 'package:freepiv/ui/custom/download_flight_token.dart';
import 'package:frost_ui/frost_ui.dart';

/// A phone window in the bottom-bar layout.
const _phone = Size(395, 793);

Future<void> _settle(WidgetTester tester, {int frames = 12}) async {
  for (var frame = 0; frame < frames; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _mount(WidgetTester tester, {Size size = _phone}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await AppSettings.initialize(store: SampleSettingsStore({...sampleSettings}));
  pixivAccountNotifier.value = sampleAccount;
  addTearDown(() => pixivAccountNotifier.value = null);
  AppRouter.router.go(AppRoute.home.path);
  await tester.pumpWidget(
    FreepivApp(
      windowController: FrostWindowController(minimumSize: const Size(320, 480)),
      overrides: sampleOverrides,
    ),
  );
  await _settle(tester);
}

FrostShell _shell(WidgetTester tester) => tester.widget<FrostShell>(find.byType(FrostShell));

FrostNavDestination _me(WidgetTester tester) => _shell(tester).destinations.singleWhere((destination) => destination.label == t.navigation.me);

/// The bookmark buttons whose centre lies between the page header and the
/// bottom bar.
List<Element> _onScreenHearts(WidgetTester tester) {
  final window = Rect.fromLTRB(
    0,
    tester.getRect(find.byType(FrostPageHeader).first).bottom,
    _phone.width,
    tester.getRect(find.byType(DownloadStatusDestination)).top,
  );
  return find
      .byType(AppCardBookmarkButton)
      .evaluate()
      .where((element) => window.contains(tester.getCenter(find.byElementPredicate((e) => e == element))))
      .toList();
}

void main() {
  testWidgets('the bottom bar has no entry over the page: every bookmark button on screen takes its own tap', (tester) async {
    await _mount(tester);
    expect(find.byType(FrostShellTaskButton), findsNothing);
    expect(find.byType(DownloadEntryButton), findsNothing, reason: 'nothing hidden is left behind to take a flight');
    expect(_shell(tester).taskEntry!.visible, isFalse);

    // Scrolled so the cards sit just above the bar, where the entry rested.
    for (final offset in [0.0, 240.0, 480.0]) {
      if (offset > 0) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -240));
        await _settle(tester, frames: 6);
      }
      final hearts = _onScreenHearts(tester);
      expect(hearts, isNotEmpty);
      for (final heart in hearts) {
        final button = find.descendant(of: find.byElementPredicate((e) => e == heart), matching: find.byType(FrostButton));
        expect(button.hitTestable(), findsOneWidget, reason: 'the heart at ${tester.getCenter(button)} receives the tap');
      }
    }
  });

  testWidgets('Me carries the download status, spoken as such, and leads to Downloads', (tester) async {
    final handle = tester.ensureSemantics();
    await _mount(tester);
    final activity = downloadActivityOf(sampleDownloadTasks);
    final me = _me(tester);
    expect(me.badge, activity.badge);
    expect(me.badgeTone, FrostCountBadgeTone.negative, reason: 'the sample has a failure');
    expect(me.progress, activity.progress);
    final status = activity.statusLabel(t)!;
    expect(status, t.settings.downloads.badgeFailures(count: activity.failed));
    // One merged target: the destination with its count, and what the count means.
    final node = tester.getSemantics(find.descendant(of: find.byType(DownloadStatusDestination), matching: find.byType(MergeSemantics))).getSemanticsData();
    expect(node.label, startsWith(t.navigation.me));
    expect(node.hint, status, reason: 'the count is announced as download status');

    await tester.tap(find.byType(DownloadStatusDestination));
    await _settle(tester);
    expect(AppRouter.currentUri.path, AppRoute.me.path);
    final row = find.widgetWithText(FrostListRow, t.navigation.downloads);
    await tester.ensureVisible(row);
    await _settle(tester, frames: 4);
    await tester.tap(row.hitTestable());
    await _settle(tester);
    expect(AppRouter.currentUri.path, AppRoute.downloads.path);
    expect(find.byType(DownloadsPage), findsOneWidget);
    expect(find.byType(FrostShellTaskButton), findsNothing, reason: 'Downloads itself has nothing over its list');
    handle.dispose();
  });

  testWidgets('a flight lands on Me while the bar shows, and nothing flies while a page covers it', (tester) async {
    await _mount(tester);
    DownloadFlight.launch(origin: const Rect.fromLTWH(200, 300, 48, 48));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(DownloadFlightToken), findsOneWidget);
    await _settle(tester, frames: 8);
    expect(find.byType(DownloadFlightToken), findsNothing);

    AppRouter.router.push(AppRoute.downloads.path).ignore();
    await _settle(tester);
    DownloadFlight.launch(origin: const Rect.fromLTWH(200, 300, 48, 48));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(DownloadFlightToken), findsNothing, reason: 'the bar under the page is not a target');
  });

  testWidgets('widening brings the sidebar entry back, and Me drops the count it carried', (tester) async {
    await _mount(tester);
    expect(_me(tester).badge, greaterThan(0));
    tester.view.physicalSize = const Size(1147, 717);
    await _settle(tester);
    expect(_shell(tester).taskEntry!.visible, isTrue);
    expect(find.byType(FrostShellTaskButton), findsOneWidget);
    expect(_me(tester).badge, 0);
    expect(find.byType(DownloadStatusDestination), findsNothing);

    tester.view.physicalSize = _phone;
    await _settle(tester);
    expect(find.byType(FrostShellTaskButton), findsNothing);
    expect(_me(tester).badge, greaterThan(0));
  });

  for (final (name, size, target) in [
    ('the bottom bar\'s Me', _phone, DownloadStatusDestination),
    ('the sidebar entry', const Size(1147, 717), DownloadEntryButton),
  ]) {
    testWidgets('$name bounces through its landing and settles back', (tester) async {
      await _mount(tester, size: size);
      final scale = find.descendant(of: find.byType(target), matching: find.byType(ScaleTransition)).first;
      double value() => tester.widget<ScaleTransition>(scale).scale.value;
      expect(value(), 1);
      // Without an origin only the landing plays.
      DownloadFlight.launch(origin: null);
      final seen = <double>[];
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull);
        seen.add(value());
      }
      expect(seen.reduce((a, b) => a > b ? a : b), greaterThan(1.05), reason: 'it grows mid-landing');
      expect(seen.every((scale) => scale >= 1 && scale <= 1.12), isTrue);
      await _settle(tester, frames: 4);
      expect(value(), 1);
    });
  }

  testWidgets('a saved download offers the way to the downloads page', (tester) async {
    await _mount(tester);
    toastDownloadSaved('C:/Downloads/freepiv/1_p0.png');
    await tester.pump();
    await _settle(tester, frames: 3);
    expect(find.text(t.illust.toast.downloadComplete(name: '1_p0.png')), findsOneWidget);
    await tester.tap(find.text(t.downloadEntry.viewDownloads));
    await _settle(tester);
    expect(AppRouter.currentUri.path, AppRoute.downloads.path);
  });
}
