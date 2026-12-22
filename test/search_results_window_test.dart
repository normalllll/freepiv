import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/app.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/app_router.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/search/presentation/search_filter_panel.dart';
import 'package:freepiv/features/search/presentation/widgets/search_box/search_box.dart';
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

Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  await settlePilot(tester, frames: 15);
}

/// [text] on the page in view, in a field or on its own.
Finder _painted(String text) => find.byWidgetPredicate(
  (widget) => switch (widget) {
    EditableText() => widget.controller.text.trim() == text,
    RichText() => widget.text.toPlainText() == text,
    _ => false,
  },
);

Finder get _header => find.byType(FrostPageHeader);
Finder get _field => find.descendant(of: find.byType(SearchBox), matching: find.byType(EditableText));

/// What the field holds, without the space it keeps after a word.
String _typed(WidgetTester tester) => tester.widget<EditableText>(_field).controller.text.trim();

/// Whether the field shows all of its text.
bool _whole(WidgetTester tester) {
  final editable = tester.state<EditableTextState>(_field).renderEditable;
  return editable.getMaxIntrinsicWidth(double.infinity) <= editable.size.width + .5;
}

/// The words of the headings screen readers find.
List<String> _headings(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.flagsCollection.isHeader) labels.add(data.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return labels;
}

Finder _button(String label) => find.bySemanticsLabel(RegExp('^${RegExp.escape(label)}')).hitTestable();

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
  // Whether words fit is a matter of the font the app shows them in.
  setUpAll(() => (FontLoader('Noto Sans JP')..addFont(rootBundle.load('assets/fonts/NotoSansJP-Subset.ttf'))).load());

  for (final width in [305.0, 395.0]) {
    testWidgets('at ${width.toInt()} wide the words show once, whole, in the field, which is the page heading too', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      final semantics = tester.ensureSemantics();
      await _boot(tester, Size(width, 793));
      expect(_painted(_words), findsOneWidget);
      expect(_typed(tester), _words);
      expect(_whole(tester), isTrue);
      expect(_headings(tester).where((label) => label.contains(_words)), hasLength(1));
      final back = FrostScope.labelsOf(tester.element(_header)).back;
      for (final label in [back, t.search.filters.sort, t.common.filter]) {
        expect(
          find.descendant(of: _header, matching: _button(label)),
          findsWidgets,
          reason: label,
        );
      }
      for (final label in [t.search.type.illustManga, t.search.type.novel, t.search.type.user]) {
        final tab = find.descendant(of: find.byType(FrostTabBar).hitTestable(), matching: find.text(label));
        await tester.ensureVisible(tab);
        await settlePilot(tester, frames: 3);
        final paragraph = tester.renderObject<RenderParagraph>(find.descendant(of: tab, matching: find.byType(RichText), matchRoot: true).first);
        expect(paragraph.getMaxIntrinsicWidth(double.infinity), lessThanOrEqualTo(paragraph.size.width + .5), reason: '$label is whole');
      }
      expectNoLayoutErrors(tester);

      // Typing leaves the page and its heading alone, and a new width keeps
      // what is typed and the focus.
      await tester.tap(_field);
      await settlePilot(tester);
      await tester.enterText(_field, 'night sky');
      await settlePilot(tester);
      expect(_headings(tester), contains(_words));
      await _resize(tester, Size(width + 60, 793));
      expect(_typed(tester), 'night sky');
      expect(tester.widget<EditableText>(_field).focusNode.hasFocus, isTrue);
      expectNoLayoutErrors(tester);
      semantics.dispose();
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('a wide window names the page in its title row, and a narrow one again only in the field', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final semantics = tester.ensureSemantics();
    await _boot(tester, const Size(1147, 717));
    expect(find.byType(SearchBox), findsNothing);
    expect(tester.widget<FrostPageHeader>(_header).title, isNotNull);
    expect(find.bySemanticsLabel(_words), findsOneWidget);
    await _resize(tester, const Size(395, 793));
    expect(_painted(_words), findsOneWidget);
    expect(_typed(tester), _words);
    expect(_headings(tester), contains(_words));
    await _resize(tester, const Size(1147, 717));
    expect(find.byType(SearchBox), findsNothing);
    expect(find.bySemanticsLabel(_words), findsOneWidget);
    expectNoLayoutErrors(tester);
    semantics.dispose();
    debugDefaultTargetPlatformOverride = null;
  });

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
