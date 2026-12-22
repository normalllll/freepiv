import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/search/logic/search_logic.dart';
import 'package:freepiv/features/search/presentation/app_search.dart';
import 'package:freepiv/features/search/presentation/search_filter_panel.dart';
import 'package:freepiv/features/search/presentation/search_result_page.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:freepiv/ui/compositions/artwork_card.dart';
import 'package:freepiv/ui/compositions/user_card.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/pilot_harness.dart';

Future<void> _mount(WidgetTester tester, {SearchType type = SearchType.illust, Size size = desktopSize, double textScale = 1, SearchFiltersState? filters}) {
  sampleSearchRequests.clear();
  return mountPilotPage(
    tester,
    SearchResultPage(type: type, initialKeyword: 'miku', initialFilters: filters),
    size: size,
    textScale: textScale,
  );
}

/// Opens [field]'s menu in the filters with a real tap and taps [option].
Future<void> _choose(WidgetTester tester, String field, String option) async {
  final picker = find.byWidgetPredicate((widget) => widget is FrostPicker && widget.label == field);
  expect(picker, findsOneWidget, reason: field);
  await tester.ensureVisible(picker);
  await settlePilot(tester, frames: 2);
  await tester.tap(picker);
  await settlePilot(tester);
  final choice = find.text(option, findRichText: true).hitTestable();
  expect(choice, findsWidgets, reason: '$option shows in the open $field menu');
  await tester.tap(choice.last);
  await settlePilot(tester);
}

/// Opens the filters: from the tab row on a wide window, from the header on
/// a compact one.
Future<void> _openFilters(WidgetTester tester) async {
  final inRow = find.byWidgetPredicate((widget) => widget is FrostButton && widget.label == t.common.filter).hitTestable();
  final inHeader = find.descendant(of: find.byType(FrostPageHeader), matching: find.bySemanticsLabel(RegExp(t.common.filter))).hitTestable();
  await tester.tap(inRow.evaluate().isNotEmpty ? inRow.first : inHeader.first);
  await settlePilot(tester);
}

void main() {
  testWidgets('results load per tab under the words, with sort and filter for works only', (tester) async {
    await _mount(tester);
    expect(tester.widget<AppArtworkCard>(find.byType(AppArtworkCard).first).illust.id, sampleIllusts().first.id);
    expect(sampleSearchRequests.last, const SearchResultRequest(keyword: 'miku', filter: SearchFilterState()));
    await tester.tap(find.text(t.search.type.user));
    await settlePilot(tester);
    final users = sampleUserPreviews(count: 6);
    expect(tester.widget<AppUserCard>(find.byType(AppUserCard).first).preview.user.id, users.first.user.id);
    expect(find.text(users.first.user.name), findsOneWidget);
    final filter = tester.widgetList<FrostButton>(find.byType(FrostButton)).firstWhere((button) => button.label == t.common.filter);
    expect(filter.onPressed, isNull, reason: 'users have no filters');
    expect(filter.tooltip, t.searchPage.noUserFilters);
  });

  testWidgets('new words in place start the results again at the top', (tester) async {
    await _mount(tester);
    // The visible tab's results, scrolling down.
    Finder results() => find.byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down).hitTestable().first;
    await tester.drag(results(), const Offset(0, -300));
    await settlePilot(tester, frames: 4);
    double offset() => tester.state<ScrollableState>(results()).position.pixels;
    expect(offset(), greaterThan(0));
    tester.widget<AppSearchResultsScope>(find.byType(AppSearchResultsScope)).onSubmitted('rin', SearchType.illust);
    await settlePilot(tester);
    expect(sampleSearchRequests.last.keyword, 'rin');
    expect(offset(), 0);
  });

  testWidgets('the filter panel sends nothing until Apply, then every chosen value', (tester) async {
    await _mount(tester);
    final before = sampleSearchRequests.length;
    await _openFilters(tester);
    expect(find.byType(SearchFilterPanel), findsOneWidget);
    await _choose(tester, t.search.filters.target, t.search.target.exactTags);
    await _choose(tester, t.search.filters.date, t.search.date.days7);
    await _choose(tester, t.search.filters.bookmarks, t.search.bookmarks.tagged(count: 1000));
    await _choose(tester, t.search.filters.contentType, t.search.contentType.manga);
    await _choose(tester, t.search.filters.ratio, t.search.ratio.portrait);
    await _choose(tester, t.searchPage.minWidth, t.search.size.minWidth(px: 2000));
    await _choose(tester, t.searchPage.minHeight, t.search.size.minHeight(px: 1000));
    final tool = find.descendant(of: find.byType(SearchFilterPanel), matching: find.byType(EditableText));
    await tester.ensureVisible(tool);
    await tester.enterText(tool, 'SAI');
    await settlePilot(tester, frames: 2);
    expect(sampleSearchRequests.length, before, reason: 'nothing is searched while choosing');

    await tester.ensureVisible(find.text(t.common.apply));
    await tester.tap(find.text(t.common.apply));
    await settlePilot(tester);
    final filter = sampleSearchRequests.last.filter;
    expect(filter.target, SearchTarget.exactMatchForTags);
    expect(filter.datePreset, SearchDatePreset.week);
    expect(filter.bookmarkTotal, 1000);
    expect(filter.contentType, SearchContentType.manga);
    expect(filter.ratio, SearchRatio.portrait);
    expect(filter.minWidth, 2000);
    expect(filter.minHeight, 1000);
    expect(filter.tool, 'SAI');
    final options = filter.toOptions(DateTime(2026, 11, 7));
    expect(
      (options.startDate, options.endDate, options.bookmarkTotal, options.widthMin, options.heightMin, options.tool),
      ('2026-11-01', '2026-11-07', 1000, 2000, 1000, 'SAI'),
    );
    expect(find.byType(FrostFilterBar), findsOneWidget, reason: 'the filters in effect show over the results');

    await _openFilters(tester);
    final panel = find.byType(SearchFilterPanel);
    for (final value in [t.search.target.exactTags, t.search.date.days7, t.search.contentType.manga, 'SAI']) {
      expect(
        find.descendant(of: panel, matching: find.text(value, findRichText: true)),
        findsWidgets,
        reason: '$value is in effect',
      );
    }
  });

  testWidgets('a popular preview says it shows one batch', (tester) async {
    await _mount(
      tester,
      filters: const SearchFiltersState(illust: SearchFilterState(order: SearchOrder.popularPreview)),
    );
    expect(find.text(t.search.filters.previewNote), findsOneWidget);
    expect(sampleSearchRequests.last.filter.order, SearchOrder.popularPreview);
  });

  testWidgets('novel filters match by novel targets', (tester) async {
    await _mount(tester, type: SearchType.novel);
    await _openFilters(tester);
    await _choose(tester, t.search.filters.target, t.search.target.text);
    expect(find.byWidgetPredicate((widget) => widget is FrostPicker && widget.label == t.search.filters.contentType), findsNothing);
    await tester.tap(find.text(t.common.apply));
    await settlePilot(tester);
    expect(sampleSearchRequests.last.filter.novelTarget, SearchNovelTarget.text);
  });

  testWidgets('every tab fits a phone at double text size', (tester) async {
    await _mount(
      tester,
      size: phoneSize,
      textScale: 2,
      filters: const SearchFiltersState(illust: SearchFilterState(bookmarkTotal: 1000, ratio: SearchRatio.square)),
    );
    expectNoLayoutErrors(tester);
    for (final label in [t.search.type.novel, t.search.type.user]) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await settlePilot(tester);
      expectNoLayoutErrors(tester);
    }
  });

  testWidgets('on a phone the filters open as a sheet whose menus choose with real taps', (tester) async {
    await _mount(tester, size: phoneSize);
    await _openFilters(tester);
    expect(find.byType(FrostDialog), findsOneWidget, reason: 'the sheet keeps Cancel and Apply in view');
    await _choose(tester, t.search.filters.date, t.search.date.today);
    await tester.tap(find.text(t.common.apply).hitTestable());
    await settlePilot(tester);
    expect(sampleSearchRequests.last.filter.datePreset, SearchDatePreset.day);
  });

  testWidgets('a popular preview lists only the filters it sends, names the rest as kept, and Newest brings them back', (tester) async {
    await _mount(
      tester,
      filters: const SearchFiltersState(
        illust: SearchFilterState(order: SearchOrder.popularPreview, bookmarkTotal: 1000, contentType: SearchContentType.manga, tool: 'SAI'),
      ),
    );
    Iterable<String?> chips() => tester.widgetList<FrostFilterChip>(find.byType(FrostFilterChip)).map((chip) => chip.value);
    expect(chips(), [t.search.bookmarks.tagged(count: 1000)]);
    expect(find.text(t.search.filters.suspended(filters: [t.search.contentType.manga, 'SAI'].join(t.search.filters.listSeparator))), findsOneWidget);

    await tester.tap(find.byWidgetPredicate((widget) => widget is FrostToolbarMenuButton && widget.label == t.search.filters.sort));
    await settlePilot(tester);
    await tester.tap(find.text(t.search.sort.newest, findRichText: true).hitTestable().last);
    await settlePilot(tester);
    expect(chips(), containsAll([t.search.contentType.manga, 'SAI']));
    expect(find.textContaining(t.search.filters.suspended(filters: '')), findsNothing);
    final sent = sampleSearchRequests.last.filter;
    expect((sent.order, sent.contentType, sent.tool), (SearchOrder.newest, SearchContentType.manga, 'SAI'));
  });

  testWidgets('a custom date in effect shows the days it covers', (tester) async {
    await _mount(
      tester,
      filters: SearchFiltersState(
        illust: SearchFilterState(datePreset: SearchDatePreset.custom, customStart: DateTime(2026, 1, 1), customEnd: DateTime(2026, 2, 1)),
      ),
    );
    expect(tester.widget<FrostFilterChip>(find.byType(FrostFilterChip)).value, t.search.date.range(start: '2026-01-01', end: '2026-02-01'));
  });

  group('narrow windows', () {
    /// Whether the tab named [label] shows its whole name.
    bool whole(WidgetTester tester, String label) {
      final text = find.descendant(of: find.byType(FrostTabBar), matching: find.text(label));
      final paragraph = tester.renderObject<RenderParagraph>(find.descendant(of: text, matching: find.byType(RichText), matchRoot: true).first);
      return paragraph.getMaxIntrinsicWidth(double.infinity) <= paragraph.size.width + 0.5 && !paragraph.didExceedMaxLines;
    }

    Finder tab(String label) => find.descendant(of: find.byType(FrostTabBar), matching: find.text(label));

    for (final width in [305.0, 395.0]) {
      for (final textScale in [1.0, 1.5]) {
        testWidgets('at ${width.toInt()} wide, text at $textScale, a popular preview keeps every tab whole and reachable, with Sort and Filter in the header', (
          tester,
        ) async {
          await _mount(
            tester,
            size: Size(width, 803),
            textScale: textScale,
            filters: const SearchFiltersState(
              illust: SearchFilterState(order: SearchOrder.popularPreview, contentType: SearchContentType.manga),
            ),
          );
          expectNoLayoutErrors(tester);
          final sorts = find.byWidgetPredicate((widget) => widget is FrostToolbarMenuButton && widget.label == t.search.filters.sort);
          expect(
            find.descendant(of: find.byType(FrostPageHeader), matching: sorts).evaluate().length,
            sorts.evaluate().length,
            reason: 'no Sort in the tab row',
          );
          for (final label in [t.search.type.illustManga, t.search.type.novel, t.search.type.user]) {
            await tester.ensureVisible(tab(label));
            await settlePilot(tester, frames: 3);
            expect(tab(label).hitTestable(), findsOneWidget, reason: label);
            expect(whole(tester, label), isTrue, reason: '$label is not cut short');
          }
          await tester.tap(tab(t.search.type.novel).hitTestable());
          await settlePilot(tester);
          expect(whole(tester, t.search.type.novel), isTrue);
          expectNoLayoutErrors(tester);
          final header = find.byType(FrostPageHeader);
          expect(
            find.descendant(of: header, matching: find.bySemanticsLabel(RegExp(t.search.filters.sort))),
            findsWidgets,
            reason: 'Sort is reachable and named',
          );
          expect(find.descendant(of: header, matching: find.bySemanticsLabel(RegExp(t.common.filter))), findsWidgets);
        });
      }
    }

    testWidgets('the Novels tab chosen on a wide window stays whole and chosen at 395 wide', (tester) async {
      await _mount(tester);
      await tester.tap(tab(t.search.type.novel));
      await settlePilot(tester);
      tester.widget<AppSearchResultsScope>(find.byType(AppSearchResultsScope)).onSubmitted('海边', SearchType.novel);
      await settlePilot(tester);
      tester.view.physicalSize = const Size(395, 803);
      await settlePilot(tester);
      expect(tester.widget<FrostTabBar>(find.byType(FrostTabBar)).controller!.index, 1);
      expect(tab(t.search.type.novel).hitTestable(), findsOneWidget);
      expect(whole(tester, t.search.type.novel), isTrue);
      expectNoLayoutErrors(tester);
    });

    testWidgets('the preview notes keep a gap before the first result', (tester) async {
      await _mount(
        tester,
        size: const Size(395, 803),
        filters: const SearchFiltersState(
          illust: SearchFilterState(order: SearchOrder.popularPreview, tool: 'SAI'),
        ),
      );
      final notes = tester.getRect(find.byKey(const ValueKey('search-preview-notes')));
      final lastNote = tester.getRect(find.textContaining('SAI'));
      final card = tester.getRect(find.byType(AppArtworkCard).first);
      expect(notes.bottom - lastNote.bottom, greaterThanOrEqualTo(FrostGap.group));
      expect(card.top, greaterThanOrEqualTo(notes.bottom));
    });

    testWidgets('Sort from the header chooses the order', (tester) async {
      await _mount(tester, size: const Size(395, 803));
      final sort = find.descendant(of: find.byType(FrostPageHeader), matching: find.bySemanticsLabel(RegExp(t.search.filters.sort))).hitTestable();
      await tester.tap(sort.first);
      await settlePilot(tester);
      await tester.tap(find.text(t.search.sort.popularPreview, findRichText: true).hitTestable().last);
      await settlePilot(tester);
      expect(sampleSearchRequests.last.filter.order, SearchOrder.popularPreview);
    });
  });

  test('the search strings exist in all four languages', () => expectLocalesComplete(['search', 'searchPage']));
}
