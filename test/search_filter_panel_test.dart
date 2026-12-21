import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/features/search/logic/search_logic.dart';
import 'package:freepiv/features/search/presentation/search_filter_panel.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/pilot_harness.dart';

/// Opens the filters as the result page does, from a button; returns what
/// Apply handed over, one entry per Apply.
Future<List<SearchFilterState>> _open(
  WidgetTester tester,
  SearchType type,
  Size size, {
  double textScale = 1,
  SearchFilterState filter = const SearchFilterState(),
}) async {
  final applied = <SearchFilterState>[];
  await mountPilotPage(
    tester,
    Builder(
      builder: (context) => FrostButton(
        label: 'Open filters',
        onPressed: () => unawaited(showSearchFilters(context, type: type, filter: filter, onApply: applied.add)),
      ),
    ),
    size: size,
    textScale: textScale,
  );
  await tester.tap(find.text('Open filters'));
  await settlePilot(tester);
  return applied;
}

Finder _picker(String label) => find.byWidgetPredicate((widget) => widget is FrostPicker && widget.label == label);

/// Opens [field]'s menu with a real tap and taps [option] in it.
Future<void> _choose(WidgetTester tester, String field, String option) async {
  await tester.ensureVisible(_picker(field));
  await settlePilot(tester, frames: 2);
  await tester.tap(_picker(field));
  await settlePilot(tester);
  final choice = find.text(option, findRichText: true).hitTestable();
  expect(choice, findsWidgets, reason: '$option shows in the open $field menu');
  await tester.tap(choice.last);
  await settlePilot(tester);
}

void main() {
  for (final size in [desktopSize, phoneSize]) {
    final where = size == desktopSize ? 'desktop' : 'compact';

    testWidgets('$where: every filter label shows once and the panel lays out', (tester) async {
      await _open(tester, SearchType.illust, size);
      for (final label in [
        t.search.filters.target,
        t.search.filters.date,
        t.search.filters.bookmarks,
        t.search.filters.contentType,
        t.search.filters.ratio,
        t.searchPage.minWidth,
        t.searchPage.minHeight,
        t.search.filters.tool,
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expectNoLayoutErrors(tester);
    });

    testWidgets('$where: real taps choose the date, target and work type, and Apply hands them over once', (tester) async {
      final applied = await _open(tester, SearchType.illust, size);
      await _choose(tester, t.search.filters.date, t.search.date.today);
      await _choose(tester, t.search.filters.target, t.search.target.exactTags);
      await _choose(tester, t.search.filters.contentType, t.search.contentType.manga);
      expect(find.text(t.search.filters.title), findsOneWidget, reason: 'choosing keeps the filters open');
      expect(applied, isEmpty, reason: 'nothing is applied while choosing');
      await tester.tap(find.text(t.common.apply).hitTestable());
      await settlePilot(tester);
      expect(applied, hasLength(1));
      expect(
        (applied.single.datePreset, applied.single.target, applied.single.contentType),
        (SearchDatePreset.day, SearchTarget.exactMatchForTags, SearchContentType.manga),
      );
      expect(find.text(t.search.filters.title), findsNothing);
    });

    testWidgets('$where: Escape closes an open menu first, then the filters, and Cancel applies nothing', (tester) async {
      final applied = await _open(tester, SearchType.illust, size);
      await tester.tap(_picker(t.search.filters.date));
      await settlePilot(tester);
      expect(find.text(t.search.date.today, findRichText: true).hitTestable(), findsWidgets);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settlePilot(tester);
      expect(find.text(t.search.filters.title), findsOneWidget, reason: 'only the menu closed');
      await _choose(tester, t.search.filters.date, t.search.date.days7);
      await tester.tap(find.text(t.common.cancel).hitTestable());
      await settlePilot(tester);
      expect(find.text(t.search.filters.title), findsNothing);
      expect(applied, isEmpty);
    });

    testWidgets('$where: a custom date applies only with both days, and says so', (tester) async {
      final applied = await _open(tester, SearchType.illust, size);
      await _choose(tester, t.search.filters.date, t.search.date.custom);
      expect(find.text(t.search.date.rangeRequired), findsOneWidget);
      await tester.tap(find.text(t.common.apply).hitTestable());
      await settlePilot(tester);
      expect(applied, isEmpty);
    });
  }

  testWidgets('a custom range names its years, fits at double text size and applies', (tester) async {
    final applied = await _open(
      tester,
      SearchType.illust,
      phoneSize,
      textScale: 2,
      filter: SearchFilterState(datePreset: SearchDatePreset.custom, customStart: DateTime(2020, 12, 18), customEnd: DateTime(2021, 12, 18)),
    );
    expect(tester.widget<FrostDateRangePicker>(find.byType(FrostDateRangePicker)).showsYear, isTrue);
    expectNoLayoutErrors(tester);
    await tester.ensureVisible(find.text(t.common.apply));
    await tester.tap(find.text(t.common.apply).hitTestable());
    await settlePilot(tester);
    expect(applied.single.hasCustomRange, isTrue);
  });

  testWidgets('at 395 by 803 with every field shown, the fields scroll and Cancel and Apply stay whole in view', (tester) async {
    const size = Size(395, 803);
    await _open(
      tester,
      SearchType.illust,
      size,
      filter: SearchFilterState(datePreset: SearchDatePreset.custom, customStart: DateTime(2026, 1, 1), customEnd: DateTime(2026, 2, 1)),
    );
    for (final label in [t.common.cancel, t.common.apply]) {
      expect(find.text(label).hitTestable(), findsOneWidget, reason: '$label is reachable');
      final rect = tester.getRect(find.text(label));
      expect(rect.bottom, lessThanOrEqualTo(size.height));
      expect(rect.top, greaterThanOrEqualTo(0));
    }
    await tester.ensureVisible(_picker(t.searchPage.minHeight));
    await settlePilot(tester, frames: 2);
    expect(find.text(t.common.apply).hitTestable(), findsOneWidget, reason: 'still in view with the last field scrolled to');
    expectNoLayoutErrors(tester);
  });

  testWidgets('the novel panel lays out and has no illustration fields', (tester) async {
    await _open(tester, SearchType.novel, desktopSize);
    expect(find.text(t.search.filters.target), findsOneWidget);
    expect(find.text(t.search.filters.contentType), findsNothing);
    expectNoLayoutErrors(tester);
  });

  group('columns', () {
    double dx(WidgetTester tester, String label) => tester.getTopLeft(find.text(label)).dx;
    double dy(WidgetTester tester, String label) => tester.getTopLeft(find.text(label)).dy;

    testWidgets('a wide window has two columns in the agreed order', (tester) async {
      await _open(tester, SearchType.illust, desktopSize);
      expect(dy(tester, t.search.filters.target), dy(tester, t.search.filters.date));
      expect(dx(tester, t.search.filters.date), greaterThan(dx(tester, t.search.filters.target)));
      expect(dy(tester, t.search.filters.bookmarks), greaterThan(dy(tester, t.search.filters.target)));
      expect(dy(tester, t.search.filters.bookmarks), dy(tester, t.search.filters.contentType));
      expect(dy(tester, t.search.filters.ratio), dy(tester, t.search.filters.tool));
      expect(dy(tester, t.searchPage.minWidth), dy(tester, t.searchPage.minHeight));
      expect(dx(tester, t.search.filters.tool), dx(tester, t.search.filters.date));
      expectNoLayoutErrors(tester);
    });

    testWidgets('a narrow window has one column', (tester) async {
      await _open(tester, SearchType.illust, phoneSize);
      expect(dy(tester, t.search.filters.bookmarks), greaterThan(dy(tester, t.search.filters.date)));
      expect(dx(tester, t.search.filters.bookmarks), dx(tester, t.search.filters.date));
    });

    testWidgets('double text has one column on a wide window', (tester) async {
      await _open(tester, SearchType.illust, desktopSize, textScale: 2);
      expect(dy(tester, t.search.filters.bookmarks), greaterThan(dy(tester, t.search.filters.date)));
    });
  });

  group('in a popular preview', () {
    const kept = SearchFilterState(
      order: SearchOrder.popularPreview,
      contentType: SearchContentType.manga,
      ratio: SearchRatio.square,
      minWidth: 1000,
      tool: 'SAI',
    );

    test('the filters the preview leaves out are not listed as in effect, but named as kept', () {
      final active = activeSearchFilters(t, SearchType.illust, kept).map((chip) => chip.label);
      expect(active, isNot(contains(t.search.filters.contentType)));
      expect(active, isNot(contains(t.search.filters.tool)));
      expect(active, isNot(contains(t.search.filters.size)));
      expect(suspendedSearchFilters(t, SearchType.illust, kept), [t.search.contentType.manga, t.search.ratio.square, t.search.size.minWidth(px: 1000), 'SAI']);
    });

    test('going back to newest brings them back as in effect', () {
      final newest = kept.copyWith(order: SearchOrder.newest);
      final active = activeSearchFilters(t, SearchType.illust, newest).map((chip) => chip.value);
      expect(active, containsAll([t.search.contentType.manga, t.search.ratio.square, 'SAI']));
      expect(suspendedSearchFilters(t, SearchType.illust, newest), isEmpty);
    });

    testWidgets('the panel names them under its note', (tester) async {
      await _open(tester, SearchType.illust, desktopSize, filter: kept);
      expect(find.text(t.search.filters.previewNote), findsOneWidget);
      expect(find.textContaining('SAI'), findsOneWidget);
      expect(find.text(t.search.filters.contentType), findsNothing);
    });
  });

  group('the date in effect', () {
    test('a custom range shows the days it covers', () {
      final filter = SearchFilterState(datePreset: SearchDatePreset.custom, customStart: DateTime(2026, 1, 1), customEnd: DateTime(2026, 2, 1));
      final chip = activeSearchFilters(t, SearchType.illust, filter).single;
      expect(chip.value, t.search.date.range(start: '2026-01-01', end: '2026-02-01'));
      final options = filter.toOptions(DateTime(2026, 3, 1));
      expect((options.startDate, options.endDate), ('2026-01-01', '2026-02-01'));
    });

    test('a custom date without its days is not in effect, and sends none', () {
      const filter = SearchFilterState(datePreset: SearchDatePreset.custom);
      expect(activeSearchFilters(t, SearchType.illust, filter), isEmpty);
      final options = filter.toOptions(DateTime(2026, 3, 1));
      expect((options.startDate, options.endDate), (null, null));
    });
  });
}
