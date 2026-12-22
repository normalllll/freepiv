import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/app.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/app_router.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/search/presentation/search_filter_panel.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/pilot_harness.dart' show expectNoLayoutErrors, settlePilot;

const _words = 'landscape';

/// The results for [_words] in the whole app, opened from the home page.
Future<void> _boot(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await AppSettings.initialize(store: SampleSettingsStore(sampleSettings));
  pixivAccountNotifier.value = sampleAccount;
  addTearDown(() => pixivAccountNotifier.value = null);
  AppRouter.router.go(AppRoute.home.path);
  await tester.pumpWidget(
    FreepivApp(
      windowController: FrostWindowController(minimumSize: const Size(300, 480)),
      overrides: sampleOverrides,
    ),
  );
  await settlePilot(tester);
  AppRouter.router.push(AppLocations.search(AppSearchKind.illust, _words));
  await settlePilot(tester, frames: 15);
}

Finder _picker(String label) => find.byWidgetPredicate((widget) => widget is FrostPicker && widget.label == label);

Future<void> _openCustomDate(WidgetTester tester) async {
  await tester.tap(find.byWidgetPredicate((widget) => widget is FrostButton && widget.label == t.common.filter).hitTestable());
  await settlePilot(tester);
  await tester.tap(_picker(t.search.filters.date));
  await settlePilot(tester);
  await tester.tap(find.text(t.search.date.custom, findRichText: true).hitTestable().last);
  await settlePilot(tester);
}

void _expectActionsIn(WidgetTester tester, Size size) {
  for (final label in [t.common.cancel, t.common.apply]) {
    expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
    final rect = tester.getRect(find.text(label));
    expect((Offset.zero & size).contains(rect.topLeft) && (Offset.zero & size).contains(rect.bottomRight), isTrue, reason: '$label at $rect');
  }
}

void main() {
  for (final (size, anchored) in [(const Size(1147, 717), true), (const Size(725, 483), false)]) {
    testWidgets('at ${size.width.toInt()} by ${size.height.toInt()} a custom date is chosen with Cancel and Apply in view', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      await _boot(tester, size);
      await _openCustomDate(tester);
      expect(find.byType(FrostDialog), anchored ? findsNothing : findsOneWidget);
      _expectActionsIn(tester, size);

      await tester.ensureVisible(find.byType(FrostDateRangePicker));
      await settlePilot(tester, frames: 3);
      await tester.tap(find.byType(FrostDateRangePicker));
      await settlePilot(tester);
      final now = DateTime.now();
      final month = find.textContaining('${DateTime(now.year, now.month - 1).year}').hitTestable();
      expect(month, findsWidgets, reason: 'the months are named');
      // Two days of last month, on the left.
      for (final day in ['8', '10']) {
        await tester.tap(find.text(day).hitTestable().first);
        await settlePilot(tester, frames: 3);
      }
      // The wheel reaches the calendar's own actions, which leave the form open.
      final apply = find.text(t.common.apply);
      for (var turn = 0; turn < 12 && apply.hitTestable().evaluate().length < 2; turn++) {
        if (apply.evaluate().length < 2) break;
        tester.binding.handlePointerEvent(
          PointerScrollEvent(kind: PointerDeviceKind.mouse, position: tester.getCenter(month.first), scrollDelta: const Offset(0, 80)),
        );
        await settlePilot(tester, frames: 3);
      }
      await tester.tap(apply.hitTestable().last);
      await settlePilot(tester);
      expect(find.byType(SearchFilterPanel), findsOneWidget);
      expect(find.text(t.search.date.rangeRequired), findsNothing);
      _expectActionsIn(tester, size);
      await tester.tap(find.text(t.common.apply).hitTestable());
      await settlePilot(tester);
      expect(find.byType(SearchFilterPanel), findsNothing);
      final from = DateTime(now.year, now.month - 1, 8), to = DateTime(now.year, now.month - 1, 10);
      expect(tester.widget<FrostFilterChip>(find.byType(FrostFilterChip)).value, t.search.date.range(start: searchDateText(from), end: searchDateText(to)));
      expectNoLayoutErrors(tester);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
