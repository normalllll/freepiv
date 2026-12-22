import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:freepiv/features/search/logic/search_logic.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:frost_ui/frost_ui.dart';

/// The labels of the search filter values, shared by the panel and the
/// filter bar.
extension SearchFilterLabels on Translations {
  String order(SearchOrder order) => switch (order) {
    SearchOrder.newest => search.sort.newest,
    SearchOrder.oldest => search.sort.oldest,
    SearchOrder.popularPreview => search.sort.popularPreview,
  };

  String target(SearchTarget target) => switch (target) {
    SearchTarget.partialMatchForTags => search.target.tags,
    SearchTarget.exactMatchForTags => search.target.exactTags,
    SearchTarget.titleAndCaption => search.target.titleAndCaption,
  };

  String novelTarget(SearchNovelTarget target) => switch (target) {
    SearchNovelTarget.partialMatchForTags => search.target.tags,
    SearchNovelTarget.exactMatchForTags => search.target.exactTags,
    SearchNovelTarget.text => search.target.text,
    SearchNovelTarget.keyword => search.target.keyword,
  };

  String datePreset(SearchDatePreset preset) => switch (preset) {
    SearchDatePreset.any => search.date.any,
    SearchDatePreset.day => search.date.today,
    SearchDatePreset.week => search.date.days7,
    SearchDatePreset.month => search.date.month1,
    SearchDatePreset.halfYear => search.date.months6,
    SearchDatePreset.year => search.date.year1,
    SearchDatePreset.custom => search.date.custom,
  };

  String bookmarkTotal(int? total) => total == null || total == 0 ? search.bookmarks.any : search.bookmarks.tagged(count: total);

  String contentType(SearchContentType? type) => switch (type) {
    null => search.contentType.any,
    SearchContentType.illust => search.contentType.illust,
    SearchContentType.manga => search.contentType.manga,
    SearchContentType.ugoira => search.contentType.ugoira,
    SearchContentType.illustAndUgoira => search.contentType.illustAndUgoira,
    SearchContentType.illustAndMangaAndUgoira => search.contentType.all,
  };

  String ratio(SearchRatio? ratio) => switch (ratio) {
    null => search.ratio.any,
    SearchRatio.landscape => search.ratio.landscape,
    SearchRatio.portrait => search.ratio.portrait,
    SearchRatio.square => search.ratio.square,
  };
}

/// Opens the search filters for [type] over the page: a sheet on a compact
/// window, a dialog on a wider one. The fields scroll while Cancel and Apply
/// stay in view, and only Apply hands the choices to [onApply]. Where the
/// window has the room, [SearchFilterButton] anchors the same filters instead.
Future<void> showSearchFilters(
  BuildContext context, {
  required SearchType type,
  required SearchFilterState filter,
  required ValueChanged<SearchFilterState> onApply,
}) => showFrostAdaptiveDialog<void>(
  context: context,
  builder: (context) => SearchFilterPanel(type: type, filter: filter, onApply: onApply),
);

/// The Filter button over the results of a wide window, with the filters in a
/// popover anchored to it. Escape or a press outside closes the popover as
/// Cancel does: only Apply hands the choices to [onApply]. A popover scrolls
/// as a whole, so a window too low for every field and the actions below them
/// gets the dialog of [showSearchFilters], which keeps the actions in view.
class SearchFilterButton extends StatelessWidget {
  const SearchFilterButton({required this.type, required this.filter, required this.onApply, super.key});

  final SearchType type;
  final SearchFilterState filter;
  final ValueChanged<SearchFilterState> onApply;

  /// The room the popover needs below the button at regular text size for the
  /// most fields it can show, those of illustrations with a custom date: in
  /// two columns, and in one.
  static const _twoColumnsRoom = 530.0, _oneColumnRoom = 680.0;

  static bool _fitsBelow(BuildContext button) {
    final box = button.findRenderObject()! as RenderBox;
    final media = MediaQuery.of(button);
    final room = media.size.height - media.padding.bottom - media.viewInsets.bottom - box.localToGlobal(Offset(0, box.size.height)).dy;
    return room >= media.textScaler.scale(SearchFilterPanel.usesTwoColumns(button) ? _twoColumnsRoom : _oneColumnRoom);
  }

  @override
  Widget build(BuildContext context) => FrostPopover(
    title: context.t.search.filters.title,
    maxWidth: SearchFilterPanel.popoverWidth,
    builder: (context, focusNode, toggle) => Focus(
      focusNode: focusNode,
      child: Builder(
        builder: (button) => FrostButton.icon(
          icon: FrostIconSet.of(context).filter,
          label: context.t.common.filter,
          onPressed: () => _fitsBelow(button) ? toggle() : unawaited(showSearchFilters(button, type: type, filter: filter, onApply: onApply)),
        ),
      ),
    ),
    contentBuilder: (context, close) => SearchFilterPanel.popover(type: type, filter: filter, onApply: onApply, close: close),
  );
}

/// The search filter panel: match, date (with a custom range of at most a
/// year), bookmark tag, and for illustrations outside a popular preview the
/// work type, shape, minimum size and tool. Nothing reaches the search until
/// Apply, which waits for both ends of a custom range; Reset clears the
/// draft.
class SearchFilterPanel extends StatefulWidget {
  /// The filters as a [FrostDialog], opened by [showSearchFilters].
  const SearchFilterPanel({required this.type, required this.filter, required this.onApply, this.now, super.key}) : close = null;

  /// The filters as the content of a popover, which [close] closes and which
  /// draws the title and scrolls the panel as a whole.
  const SearchFilterPanel.popover({required this.type, required this.filter, required this.onApply, required VoidCallback this.close, this.now, super.key});

  final SearchType type;
  final SearchFilterState filter;
  final ValueChanged<SearchFilterState> onApply;
  final VoidCallback? close;

  /// Today, for the custom range's limits; the clock by default.
  final DateTime? now;

  /// The widest the popover gets.
  static const popoverWidth = 560.0;

  /// The panel's width inside the popover's inset. Fixed, because the popover
  /// is as wide as its content asks to be, and a longer choice in a field must
  /// not resize it.
  static const _popoverContentWidth = 528.0;

  /// The windows that fit two columns.
  static const twoColumnsFrom = 640.0;

  /// From this text scale the labels need a whole line.
  static const oneColumnTextScale = 1.5;

  static bool usesTwoColumns(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= twoColumnsFrom && MediaQuery.textScalerOf(context).scale(1) < oneColumnTextScale;

  @override
  State<SearchFilterPanel> createState() => _SearchFilterPanelState();
}

class _SearchFilterPanelState extends State<SearchFilterPanel> {
  late SearchFilterState _draft = widget.filter;
  late final _tool = TextEditingController(text: widget.filter.tool ?? '');

  @override
  void dispose() {
    _tool.dispose();
    super.dispose();
  }

  void _reset() {
    _tool.clear();
    setState(() => _draft = SearchFilterState(order: _draft.order));
  }

  /// A custom date waits for both of its days.
  bool get _missingRange => _draft.datePreset == SearchDatePreset.custom && !_draft.hasCustomRange;

  void _applyInPopover() {
    if (_missingRange) return;
    widget.close!();
    widget.onApply(_draft);
  }

  void _set(SearchFilterState Function(SearchFilterState draft) change) => setState(() => _draft = change(_draft));

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final now = widget.now ?? DateTime.now();
    final illust = widget.type == SearchType.illust;
    final illustOnly = illust && !_draft.isPopularPreview;
    Widget picker<T>(String label, T value, List<T> values, String Function(T) name, ValueChanged<T> onChanged) => FrostPicker<T>.menu(
      label: label,
      value: value,
      options: [for (final value in values) FrostPickerOption(value: value, label: name(value))],
      onChanged: onChanged,
    );
    final target = illust
        ? picker(t.search.filters.target, _draft.target, SearchTarget.values, t.target, (value) => _set((draft) => draft.copyWith(target: value)))
        : picker(
            t.search.filters.target,
            _draft.novelTarget,
            SearchNovelTarget.values,
            t.novelTarget,
            (value) => _set((draft) => draft.copyWith(novelTarget: value)),
          );
    final date = picker(
      t.search.filters.date,
      _draft.datePreset,
      SearchDatePreset.values,
      t.datePreset,
      (value) => _set((draft) => draft.copyWith(datePreset: value)),
    );
    final bookmarks = picker(
      t.search.filters.bookmarks,
      _draft.bookmarkTotal ?? 0,
      searchBookmarkTotalOptions,
      t.bookmarkTotal,
      (value) => _set((draft) => draft.copyWith(bookmarkTotal: value == 0 ? null : value)),
    );
    final contentType = picker<SearchContentType?>(
      t.search.filters.contentType,
      _draft.contentType,
      [null, ...SearchContentType.values],
      t.contentType,
      (value) => _set((draft) => draft.copyWith(contentType: value)),
    );
    final ratio = picker<SearchRatio?>(
      t.search.filters.ratio,
      _draft.ratio,
      [null, ...SearchRatio.values],
      t.ratio,
      (value) => _set((draft) => draft.copyWith(ratio: value)),
    );
    final minWidth = picker<int?>(
      t.searchPage.minWidth,
      _draft.minWidth,
      [null, ...searchMinSizeOptions],
      (px) => px == null ? t.search.size.any : t.search.size.minWidth(px: px),
      (value) => _set((draft) => draft.copyWith(minWidth: value)),
    );
    final minHeight = picker<int?>(
      t.searchPage.minHeight,
      _draft.minHeight,
      [null, ...searchMinSizeOptions],
      (px) => px == null ? t.search.size.any : t.search.size.minHeight(px: px),
      (value) => _set((draft) => draft.copyWith(minHeight: value)),
    );
    final tool = FrostTextField(
      label: t.search.filters.tool,
      controller: _tool,
      placeholder: t.search.filters.toolHint,
      onChanged: (value) => _set((draft) => draft.copyWith(tool: value)),
      // A dialog runs its default action by itself.
      onSubmitted: widget.close == null ? null : (_) => _applyInPopover(),
    );
    final twoColumns = SearchFilterPanel.usesTwoColumns(context);
    // One filter on a line of two keeps to its own column.
    Widget cells(Widget first, [Widget? second]) => !twoColumns
        ? (second == null ? first : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: FrostGap.related, children: [first, second]))
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: FrostGap.group,
            children: [
              Expanded(child: first),
              Expanded(child: second ?? const SizedBox.shrink()),
            ],
          );
    final suspended = _draft.isPopularPreview ? suspendedSearchFilters(t, widget.type, _draft) : const <String>[];
    final fields = [
      cells(target, date),
      if (_draft.datePreset == SearchDatePreset.custom)
        FrostDateRangePicker(
          label: t.search.date.custom,
          help: _missingRange ? null : t.search.date.pickerHelp,
          error: _missingRange ? t.search.date.rangeRequired : null,
          showsYear: true,
          firstDate: DateTime(now.year - 20),
          lastDate: now,
          value: _draft.hasCustomRange ? (start: _draft.customStart!, end: _draft.customEnd!) : null,
          onChanged: (range) => _set((draft) {
            if (range == null) return draft.copyWith(customStart: null, customEnd: null);
            final (start, end) = clampSearchRange(range.start, range.end);
            return draft.copyWith(customStart: start, customEnd: end);
          }),
        ),
      cells(bookmarks, illustOnly ? contentType : null),
      if (illustOnly) ...[cells(ratio, tool), cells(minWidth, minHeight)],
      if (_draft.isPopularPreview) FrostText(t.search.filters.previewNote, role: FrostTextRole.footnote, tone: FrostTextTone.secondary),
      if (suspended.isNotEmpty)
        FrostText(
          t.search.filters.suspended(filters: suspended.join(t.search.filters.listSeparator)),
          role: FrostTextRole.footnote,
          tone: FrostTextTone.secondary,
        ),
    ];
    Widget column(List<Widget> children) =>
        Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: FrostGap.related, children: children);
    if (widget.close case final close?) {
      return SizedBox(
        width: SearchFilterPanel._popoverContentWidth,
        child: column([
          ...fields,
          // Reset at the start and the answers at the end; large text wraps them.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: FrostGap.related,
            runSpacing: FrostGap.related,
            children: [
              FrostButton.quiet(label: t.common.reset, onPressed: _reset),
              Wrap(
                spacing: FrostGap.related,
                runSpacing: FrostGap.related,
                children: [
                  FrostButton(label: t.common.cancel, role: FrostButtonRole.cancel, onPressed: close),
                  FrostButton.prominent(label: t.common.apply, onPressed: _missingRange ? null : _applyInPopover),
                ],
              ),
            ],
          ),
        ]),
      );
    }
    return FrostDialog(
      title: t.search.filters.title,
      size: twoColumns ? FrostDialogSize.wide : FrostDialogSize.regular,
      leadingAction: FrostDialogAction(
        label: t.common.reset,
        onPressed: () {
          _reset();
          return false;
        },
      ),
      actions: [
        FrostDialogAction(label: t.common.cancel, role: FrostButtonRole.cancel),
        FrostDialogAction(
          label: t.common.apply,
          isDefault: true,
          enabled: !_missingRange,
          onPressed: () {
            widget.onApply(_draft);
            return true;
          },
        ),
      ],
      content: column(fields),
    );
  }
}

/// The illustration-only filters a popular preview leaves out, by their
/// values: kept for when the order goes back to newest or oldest, and named
/// meanwhile instead of being shown as in effect.
List<String> suspendedSearchFilters(Translations t, SearchType type, SearchFilterState filter) {
  if (type != SearchType.illust || !filter.isPopularPreview) return const [];
  final tool = filter.tool?.trim() ?? '';
  return [
    if (filter.contentType != null) t.contentType(filter.contentType),
    if (filter.ratio != null) t.ratio(filter.ratio),
    if (filter.minWidth != null) t.search.size.minWidth(px: filter.minWidth!),
    if (filter.minHeight != null) t.search.size.minHeight(px: filter.minHeight!),
    if (tool.isNotEmpty) tool,
  ];
}

/// The filters in effect, for the bar over the results: each one apart from
/// the defaults that the request sends, with a way to clear it. A custom
/// date shows the days it covers. In a popular preview the illustration-only
/// filters are not sent, so they are not listed here
/// ([suspendedSearchFilters] names them).
List<({String label, String value, SearchFilterState cleared})> activeSearchFilters(Translations t, SearchType type, SearchFilterState filter) {
  const none = SearchFilterState();
  final illust = type == SearchType.illust;
  final illustOnly = illust && !filter.isPopularPreview;
  final dated = filter.datePreset != SearchDatePreset.any && (filter.datePreset != SearchDatePreset.custom || filter.hasCustomRange);
  return [
    if (illust && filter.target != none.target) (label: t.search.filters.target, value: t.target(filter.target), cleared: filter.copyWith(target: none.target)),
    if (!illust && filter.novelTarget != none.novelTarget)
      (label: t.search.filters.target, value: t.novelTarget(filter.novelTarget), cleared: filter.copyWith(novelTarget: none.novelTarget)),
    if (dated)
      (
        label: t.search.filters.date,
        value: filter.datePreset == SearchDatePreset.custom
            ? t.search.date.range(start: searchDateText(filter.customStart!), end: searchDateText(filter.customEnd!))
            : t.datePreset(filter.datePreset),
        cleared: filter.copyWith(datePreset: SearchDatePreset.any, customStart: null, customEnd: null),
      ),
    if (filter.bookmarkTotal != null)
      (label: t.search.filters.bookmarks, value: t.bookmarkTotal(filter.bookmarkTotal), cleared: filter.copyWith(bookmarkTotal: null)),
    if (illustOnly && filter.contentType != null)
      (label: t.search.filters.contentType, value: t.contentType(filter.contentType), cleared: filter.copyWith(contentType: null)),
    if (illustOnly && filter.ratio != null) (label: t.search.filters.ratio, value: t.ratio(filter.ratio), cleared: filter.copyWith(ratio: null)),
    if (illustOnly && filter.minWidth != null)
      (label: t.search.filters.size, value: t.search.size.minWidth(px: filter.minWidth!), cleared: filter.copyWith(minWidth: null)),
    if (illustOnly && filter.minHeight != null)
      (label: t.search.filters.size, value: t.search.size.minHeight(px: filter.minHeight!), cleared: filter.copyWith(minHeight: null)),
    if (illustOnly && (filter.tool?.trim().isNotEmpty ?? false))
      (label: t.search.filters.tool, value: filter.tool!.trim(), cleared: filter.copyWith(tool: null)),
  ];
}

/// A day of a search's date range, as the request names it.
String searchDateText(DateTime day) => '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
