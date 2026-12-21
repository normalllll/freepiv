import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/app.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/app_router.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/downloads/presentation/download_entry.dart';
import 'package:frost_ui/frost_ui.dart';

const _key = 'downloadEntryPosition';

Future<void> _mountPhone(WidgetTester tester, SampleSettingsStore store) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await AppSettings.initialize(store: store);
  pixivAccountNotifier.value = sampleAccount;
  addTearDown(() => pixivAccountNotifier.value = null);
  AppRouter.router.go(AppRoute.home.path);
  await tester.pumpWidget(
    FreepivApp(
      windowController: FrostWindowController(minimumSize: const Size(320, 480)),
      overrides: sampleOverrides,
    ),
  );
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

FrostShellTaskEntry _entry(WidgetTester tester) => tester.widget<FrostShell>(find.byType(FrostShell)).taskEntry!;

void main() {
  test('the floating position the shell keeps is read back and saved', () async {
    final store = SampleSettingsStore({
      _key: {'edge': 'start', 'fraction': .25},
    });
    await AppSettings.initialize(store: store);
    final entry = appDownloadTaskEntry(sidebar: false);
    expect(entry.initialFloatingPosition, const FrostFloatingEntryPosition(edge: FrostFloatingEntryEdge.start, fraction: .25));

    entry.onFloatingPositionChanged!(const FrostFloatingEntryPosition(edge: FrostFloatingEntryEdge.end, fraction: .6));
    expect(store.values[_key], {'edge': 'end', 'fraction': .6});

    // The next launch reads it back.
    await AppSettings.initialize(store: SampleSettingsStore(store.values));
    expect(appDownloadTaskEntry(sidebar: false).initialFloatingPosition, const FrostFloatingEntryPosition(fraction: .6));
  });

  test('an unreadable saved position falls back to the default corner', () async {
    await AppSettings.initialize(
      store: SampleSettingsStore({
        _key: {'edge': 'left', 'fraction': 3},
      }),
    );
    expect(appDownloadTaskEntry(sidebar: false).initialFloatingPosition, const FrostFloatingEntryPosition());
  });

  testWidgets('in the phone layout nothing floats, and the saved position is kept as it was', (tester) async {
    final store = SampleSettingsStore({
      ...sampleSettings,
      _key: {'edge': 'start', 'fraction': .5},
    });
    await _mountPhone(tester, store);
    expect(find.byType(FrostShellTaskButton), findsNothing);
    expect(_entry(tester).visible, isFalse);
    expect(_entry(tester).initialFloatingPosition, const FrostFloatingEntryPosition(edge: FrostFloatingEntryEdge.start, fraction: .5));
    expect(store.values[_key], {'edge': 'start', 'fraction': .5});
  });
}
