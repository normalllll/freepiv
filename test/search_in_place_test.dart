import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/app.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/app_router.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/search/logic/search_logic.dart';
import 'package:freepiv/features/search/presentation/app_search.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';

Future<void> _frames(WidgetTester tester) async {
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Submits [text] from the title bar search, as Enter there would.
Future<void> _submit(WidgetTester tester, String text) async {
  final element = tester.element(find.byType(AppTitleBarSearch, skipOffstage: false));
  final ref = element as WidgetRef;
  ref.read(appSearchSessionProvider).controller.text = text;
  AppSearchActions(ref, element).submit(type: SearchType.illust);
  await _frames(tester);
}

void main() {
  _resultsS1();
  for (final (name, location, firstWords) in [
    ('a result page', AppLocations.search(AppSearchKind.illust, 'miku'), 'miku'),
    ('a tag search', AppLocations.tagSearch('miku'), 'miku'),
  ]) {
    testWidgets('submitting on $name changes its words in place, in the app router', (tester) async {
      tester.view.physicalSize = const Size(1147, 717);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await AppSettings.initialize(store: SampleSettingsStore(sampleSettings));
      pixivAccountNotifier.value = sampleAccount;
      addTearDown(() => pixivAccountNotifier.value = null);
      AppRouter.router.go(AppRoute.home.path);
      await tester.pumpWidget(
        FreepivApp(
          windowController: FrostWindowController(minimumSize: const Size(320, 480)),
          overrides: sampleOverrides,
        ),
      );
      await _frames(tester);

      AppRouter.router.push(location);
      await _frames(tester);
      expect(AppRouter.rightNavigatorDepth, 1);
      expect(find.byKey(ValueKey(('illust', firstWords))), findsOneWidget);

      await _submit(tester, 'rin');
      expect(AppRouter.rightNavigatorDepth, 1, reason: 'no new result page');
      expect(AppRouter.currentUri.toString(), location, reason: 'the same page, not a replacement');
      expect(find.byKey(const ValueKey(('illust', 'rin'))), findsOneWidget, reason: 'its results now show the new words');
      expect(find.byKey(ValueKey(('illust', firstWords))), findsNothing);

      // Off the result pages a submission opens one.
      AppRouter.popRightNavigator();
      await _frames(tester);
      await _submit(tester, 'len');
      expect(AppRouter.currentUri.toString(), AppLocations.search(AppSearchKind.illust, 'len'));
      expect(AppRouter.rightNavigatorDepth, 1);
    });
  }
}

Future<void> _mountApp(WidgetTester tester, {Size size = const Size(1147, 717)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await AppSettings.initialize(store: SampleSettingsStore(sampleSettings));
  pixivAccountNotifier.value = sampleAccount;
  addTearDown(() => pixivAccountNotifier.value = null);
  AppRouter.router.go(AppRoute.home.path);
  await tester.pumpWidget(
    FreepivApp(
      windowController: FrostWindowController(minimumSize: const Size(320, 480)),
      overrides: sampleOverrides,
    ),
  );
  await _frames(tester);
}

Finder get _captionField => find.descendant(of: find.byType(FrostCaptionSearch), matching: find.byType(EditableText));

Finder get _headerField => find.descendant(of: find.byType(FrostSearchInput), matching: find.byType(EditableText));

String _captionType(WidgetTester tester) =>
    (tester.widget<FrostCaptionSearch>(find.byType(FrostCaptionSearch)).actions.single as FrostToolbarMenuButton).valueLabel!;

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(FrostTabBar), matching: find.text(label)).hitTestable().first);
  await _frames(tester);
}

void _resultsS1() {
  group('the active words and type', () {
    testWidgets('a search typed in the title bar on the Novels tab stays on Novels, and every search field shows the new words', (tester) async {
      await _mountApp(tester);
      AppRouter.router.push(AppLocations.search(AppSearchKind.illust, '樱花'));
      await _frames(tester);
      await _tapTab(tester, t.search.type.novel);
      expect(_captionType(tester), t.search.type.novel, reason: 'the title bar search names the tab shown');
      expect(tester.widget<EditableText>(_captionField).controller.text.trim(), '樱花');

      await tester.tap(_captionField);
      await tester.pump();
      await tester.enterText(_captionField, '海边');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _frames(tester);
      expect(find.byKey(const ValueKey(('novel', '海边'))), findsOneWidget, reason: 'still the novels');
      expect(find.descendant(of: find.byType(FrostPageHeader), matching: find.text('海边')), findsWidgets);

      tester.view.physicalSize = const Size(390, 844);
      await _frames(tester);
      expect(tester.widget<EditableText>(_headerField).controller.text.trim(), '海边', reason: 'the narrow header search shows the words searched');
      expect(find.byKey(const ValueKey(('novel', '海边'))), findsOneWidget);

      tester.view.physicalSize = const Size(1147, 717);
      await _frames(tester);
      expect(tester.widget<EditableText>(_captionField).controller.text.trim(), '海边');
      expect(_captionType(tester), t.search.type.novel);
    });

    testWidgets('returning to a result page shows its words again, and a query being typed is left alone', (tester) async {
      await _mountApp(tester);
      AppRouter.router.push(AppLocations.search(AppSearchKind.novel, '海边'));
      await _frames(tester);
      AppRouter.router.push(AppLocations.search(AppSearchKind.user, 'rin'));
      await _frames(tester);
      expect(tester.widget<EditableText>(_captionField).controller.text.trim(), 'rin');
      expect(_captionType(tester), t.search.type.user);
      AppRouter.popRightNavigator();
      await _frames(tester);
      expect(tester.widget<EditableText>(_captionField).controller.text.trim(), '海边');
      expect(_captionType(tester), t.search.type.novel);

      await tester.tap(_captionField);
      await tester.pump();
      await tester.enterText(_captionField, 'half typed');
      await tester.pump();
      await _tapTab(tester, t.search.type.illustManga);
      expect(tester.widget<EditableText>(_captionField).controller.text.trim(), 'half typed', reason: 'the edit under way stays');
    });

    testWidgets('a recent search chosen in the title bar keeps the tab shown', (tester) async {
      await _mountApp(tester);
      // Searched from the title bar, so it is a recent search.
      await tester.tap(_captionField);
      await tester.pump();
      await tester.enterText(_captionField, '樱花');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await _frames(tester);
      await _tapTab(tester, t.search.type.novel);
      await tester.tap(_captionField);
      await tester.pump();
      await tester.enterText(_captionField, '');
      await _frames(tester);
      await tester.tap(find.descendant(of: find.byType(FrostSearchSuggestionRow), matching: find.text('樱花')).hitTestable().first);
      await _frames(tester);
      expect(find.byKey(const ValueKey(('novel', '樱花'))), findsOneWidget);
      expect(AppRouter.rightNavigatorDepth, 1);
    });
  });
}
