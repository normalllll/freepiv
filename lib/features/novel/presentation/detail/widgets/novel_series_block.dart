import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/core/core.dart';
import 'package:freepiv/features/novel/logic/novel_series_progress.dart';
import 'package:freepiv/features/series/logic.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/core/history/history_models.dart' show ReadingProgress;
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart' show NovelNavigationInfo, NovelNavigationItem;
import 'package:freepiv/ui/compositions/skeletons.dart' show appBones;
import 'package:frost_data/frost_data.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:go_router/go_router.dart';

/// Where the novel stands in its series: the series' title and state, the
/// novel and its neighbours with the reading progress of each, and the way to
/// the whole series. The first page of the series' works is all it reads; a
/// novel further on stands between the neighbours its own page names, after the
/// first parts.
class NovelSeriesBlock extends ConsumerStatefulWidget {
  const NovelSeriesBlock({required this.novel, required this.seriesId, required this.title, this.navigation, this.navigationLoading = false, super.key});

  final Novel novel;
  final int seriesId;
  final String title;

  /// The novel's neighbours in the series, as the novel's own page has them,
  /// and whether that page is still to come.
  final NovelNavigationInfo? navigation;
  final bool navigationLoading;

  /// Rows shown: the novel with two neighbours either side.
  static const rows = 5;

  @override
  ConsumerState<NovelSeriesBlock> createState() => _NovelSeriesBlockState();
}

class _NovelSeriesBlockState extends ConsumerState<NovelSeriesBlock> {
  NovelSeriesSource? _started;

  void _start(NovelSeriesSource source) {
    if (identical(_started, source)) return;
    _started = source;
    if (!source.initialized && !source.busy) unawaited(source.refresh(true));
  }

  @override
  Widget build(BuildContext context) {
    final source = ref.watch(novelSeriesWorksProvider(widget.seriesId));
    _start(source);
    return ListenableBuilder(listenable: Listenable.merge([source, source.summary]), builder: (context, _) => _content(context, source));
  }

  void _openSeries() => unawaited(GoRouter.of(context).push(AppLocations.series(AppSeriesKind.novel, widget.seriesId)));

  Widget _content(BuildContext context, NovelSeriesSource source) {
    final t = context.t;
    final summary = source.summary.value;
    final works = source.items;
    final index = works.indexWhere((work) => work.id == widget.novel.id);
    switch (source.phase) {
      case FrostLoadPhase.loading:
        return _bones(context);
      // The novel is further on, and where is about to be known.
      case FrostLoadPhase.content when index < 0 && widget.navigationLoading:
        return _bones(context);
      case FrostLoadPhase.error:
        return _frame(
          header: _header(context, null, null),
          body: Row(
            children: [
              Expanded(
                child: FrostText(t.novelDetail.seriesFailed, role: FrostTextRole.footnote, tone: FrostTextTone.secondary),
              ),
              FrostButton.quiet(label: t.common.retry, onPressed: () => unawaited(source.errorRefresh())),
            ],
          ),
        );
      case FrostLoadPhase.empty:
        return _frame(
          header: _header(context, null, summary),
          body: FrostText(t.series.empty, role: FrostTextRole.footnote, tone: FrostTextTone.secondary),
        );
      case FrostLoadPhase.content:
        break;
    }
    final total = summary?.workCount ?? works.length;
    final footer = FrostButton.quiet(
      label: t.novelDetail.allParts(count: total),
      onPressed: _openSeries,
    );
    if (index < 0) {
      final (:entries, :gap) = _around(works, total);
      return _frame(
        header: _header(context, entries.where((entry) => entry.id == widget.novel.id).firstOrNull?.number, summary, total: total),
        body: _Rows(novelId: widget.novel.id, entries: entries, gap: gap, onGap: _openSeries),
        footer: footer,
      );
    }
    return _frame(
      header: _header(context, index + 1, summary, total: total),
      body: _Rows(novelId: widget.novel.id, entries: _window(works, index)),
      footer: footer,
    );
  }

  /// The block's own layout as bones, so what arrives changes little below it:
  /// the same header with its subtitle, the rows, the footer. The parts of a
  /// series are titled alike, so each row has this one's title.
  Widget _bones(BuildContext context) => appBones(
    _frame(
      header: _header(context, 1, null, total: NovelSeriesBlock.rows, placeholder: true),
      body: _RowsView(
        novelId: null,
        entries: [
          for (var i = 0; i < NovelSeriesBlock.rows; i++)
            _Part(
              id: i,
              number: i + 1,
              title: widget.novel.title,
              note: context.t.novel.detail.totalChars(count: formatCount(10000)),
            ),
        ],
        progress: const {},
      ),
      footer: FrostButton.quiet(label: context.t.novelDetail.allParts(count: NovelSeriesBlock.rows), onPressed: null),
    ),
  );

  /// A novel further on than [works], the first of the series: between the
  /// neighbours its own page names, after the series' first parts, which make
  /// up [NovelSeriesBlock.rows] rows. The parts left out between them stand as
  /// a row of their own, before the entry at `gap`.
  ({List<_Part> entries, int? gap}) _around(List<Novel> works, int total) {
    final previous = _neighbour(widget.navigation?.prevNovel, context.t.novelDetail.previousPart);
    final next = _neighbour(widget.navigation?.nextNovel, context.t.novelDetail.nextPart);
    final named = [?previous, _part(widget.novel, _number(previous, next, total)), ?next];
    final ids = {for (final part in named) part.id};
    final first = [
      for (final (index, work) in works.indexed)
        if (!ids.contains(work.id)) _part(work, index + 1),
    ];
    final room = NovelSeriesBlock.rows - named.length;
    final follows = named.first.number;
    final skips = first.length > room || follows != null && follows > first.length + 1;
    final shown = first.take(skips ? room - 1 : room).toList();
    return (entries: [...shown, ...named], gap: skips ? shown.length : null);
  }

  /// The number of the novel between [previous] and [next], or null where they
  /// do not settle it: Pixiv does not promise numbers without gaps.
  static int? _number(_Part? previous, _Part? next, int total) {
    final number = switch ((previous, next)) {
      (_Part(number: final before?), _Part(number: final after?)) when after - before == 2 => before + 1,
      (_Part(number: final before?), null) when before + 1 == total => total,
      (null, _Part(number: 2)) => 1,
      _ => null,
    };
    return number != null && number >= 1 && number <= total ? number : null;
  }

  _Part? _neighbour(NovelNavigationItem? item, String place) => switch (int.tryParse(item?.id ?? '')) {
    final id? => _Part(
      id: id,
      number: int.tryParse(item!.contentOrder ?? ''),
      title: item.title,
      note: item.viewable ? place : context.t.novel.reader.seriesNextUnavailable,
      readable: item.viewable,
    ),
    null => null,
  };

  _Part _part(Novel work, int? number) => _Part(
    id: work.id,
    number: number,
    title: work.title,
    note: context.t.novel.detail.totalChars(count: formatCount(work.textLength)),
    work: work,
  );

  /// The novel with up to two works either side of it, moved along at either
  /// end of the list to keep [NovelSeriesBlock.rows] rows.
  List<_Part> _window(List<Novel> works, int index) {
    const rows = NovelSeriesBlock.rows;
    final start = works.length <= rows ? 0 : (index - rows ~/ 2).clamp(0, works.length - rows);
    return [for (final (offset, work) in works.skip(start).take(rows).indexed) _part(work, start + offset + 1)];
  }

  Widget _frame({required Widget header, required Widget body, Widget? footer}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: FrostGap.related,
    children: [
      header,
      body,
      if (footer != null) Align(alignment: AlignmentDirectional.centerEnd, child: footer),
    ],
  );

  /// The title, linking to the series; under it "Part X of Y" and whether it
  /// has finished, as far as they are known.
  Widget _header(BuildContext context, int? part, SeriesSummary? summary, {int? total, bool placeholder = false}) {
    final t = context.t;
    final concluded = placeholder ? false : summary?.concluded;
    final subtitle = [
      if (part != null && total != null) t.novelDetail.partOf(part: part, total: total) else if (total != null) t.series.episodes(count: total),
      if (concluded != null) concluded ? t.series.concluded : t.series.ongoing,
    ].join(' · ');
    return FrostListRow(
      leading: const FrostGlyph.icon(PivIcons.bookOpen),
      title: widget.title,
      contentTitle: true,
      subtitle: subtitle.isEmpty ? null : FrostRowSubtitle(subtitle),
      accessory: FrostRowAccessory.chevron,
      onPressed: _openSeries,
    );
  }
}

/// A part of the series in the block.
class _Part {
  const _Part({required this.id, required this.number, required this.title, required this.note, this.work, this.readable = true});

  final int id;

  /// Its number in the series, where that is known.
  final int? number;
  final String title;

  /// Its length, or for a neighbour known only by name its place.
  final String note;

  /// The whole work, where the series' own list gave it.
  final Novel? work;
  final bool readable;
}

class _Rows extends ConsumerWidget {
  const _Rows({required this.novelId, required this.entries, this.gap, this.onGap});

  final int novelId;
  final List<_Part> entries;
  final int? gap;
  final VoidCallback? onGap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(novelBatchReadingProgressProvider(NovelIdBatch([for (final entry in entries) entry.id]))).value ?? const {};
    return _RowsView(novelId: novelId, entries: entries, progress: progress, gap: gap, onGap: onGap);
  }
}

/// The rows. Each leaves room for its reading-progress bar, shown or not, so
/// the progress arriving after the rows moves nothing.
class _RowsView extends StatelessWidget {
  const _RowsView({required this.novelId, required this.entries, required this.progress, this.gap, this.onGap});

  /// The novel the page shows.
  final int? novelId;
  final List<_Part> entries;
  final Map<int, ReadingProgress> progress;

  /// The entry that parts not shown come before, and what opens them.
  final int? gap;
  final VoidCallback? onGap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (offset, part) in entries.indexed) ...[
          if (offset == gap)
            FrostListRow(
              key: const ValueKey('series-gap'),
              leading: const FrostLeading.custom(FrostText('⋮', role: FrostTextRole.callout, tone: FrostTextTone.secondary)),
              title: t.novelDetail.partsBetween,
              accessory: FrostRowAccessory.chevron,
              onPressed: onGap,
            ),
          Column(
            key: ValueKey('${part.id}-$offset'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FrostListRow(
                leading: FrostLeading.custom(
                  FrostText(part.number?.toString() ?? '–', role: FrostTextRole.callout, tone: FrostTextTone.secondary, tabular: true),
                ),
                title: part.title,
                contentTitle: true,
                subtitle: FrostRowSubtitle(part.note),
                selected: part.id == novelId,
                onPressed: part.id == novelId || !part.readable
                    ? null
                    : () => unawaited(GoRouter.of(context).push(AppLocations.novel(part.id), extra: part.work)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(FrostGap.rowInset, 0, FrostGap.rowInset, FrostGap.related),
                child: ExcludeSemantics(
                  excluding: progress[part.id] == null,
                  child: Opacity(
                    opacity: progress[part.id] == null ? 0 : 1,
                    child: FrostProgressBar(value: progress[part.id]?.fraction ?? 0, semanticLabel: t.novel.reader.readingProgress),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
