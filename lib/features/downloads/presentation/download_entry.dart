import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/app_router.dart';
import 'package:freepiv/core/core.dart';
import 'package:freepiv/features/downloads/logic.dart';
import 'package:freepiv/features/downloads/presentation/download_flight.dart';
import 'package:freepiv/features/downloads/presentation/downloads_page.dart';
import 'package:freepiv/features/fanbox/logic.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

/// Every download record, kept current by the download manager.
final downloadTasksProvider = StreamProvider<List<DownloadTaskSnapshot>>((ref) => downloadManager.watchTasks());

/// What the download entry shows: its count and progress, and the items its
/// panel lists. The counts are of files.
@immutable
class DownloadActivity {
  const DownloadActivity({
    required this.items,
    required this.total,
    required this.active,
    required this.saved,
    required this.failed,
    this.cancelled = 0,
    required this.progress,
  });

  static const empty = DownloadActivity(items: [], total: 0, active: 0, saved: 0, failed: 0, progress: null);

  final List<DownloadItem> items;

  /// Every file on record.
  final int total;

  /// Files queued, paused, downloading or waiting to be saved.
  final int active;

  /// Files finished and saved.
  final int saved;

  /// Files that failed to download or save.
  final int failed;

  /// Files cancelled before they finished.
  final int cancelled;

  /// The overall progress while anything is active.
  final double? progress;

  /// Failures come first; otherwise what is still going.
  int get badge => failed > 0 ? failed : active;

  FrostCountBadgeTone get badgeTone => failed > 0 ? FrostCountBadgeTone.negative : FrostCountBadgeTone.accent;

  /// What [badge] stands for, for assistive technology where the badge sits
  /// on something other than the download entry; null without a badge.
  String? statusLabel(Translations t) {
    if (badge <= 0) return null;
    final labels = t.settings.downloads;
    return failed > 0 ? labels.badgeFailures(count: failed) : labels.badgeActive(count: active);
  }
}

DownloadActivity downloadActivityOf(List<DownloadTaskSnapshot> tasks, {Iterable<DownloadCollecting> collecting = const []}) {
  final summary = DownloadSummary.fromTasks(tasks);
  final active = tasks.where(isActiveDownloadTask).length;
  return DownloadActivity(
    items: downloadItemsOf(tasks, collecting: collecting),
    total: summary.total,
    active: active,
    saved: summary.saved,
    failed: summary.failed + summary.saveFailed,
    cancelled: summary.cancelled,
    progress: active > 0 ? summary.overallProgress : null,
  );
}

final downloadActivityProvider = Provider<DownloadActivity>((ref) {
  final tasks = ref.watch(downloadTasksProvider).value ?? const <DownloadTaskSnapshot>[];
  final collecting = ref.watch(fanboxDownloadsProvider).values;
  return downloadActivityOf(tasks, collecting: collecting);
});

/// The shell's download entry ([FrostShell.taskEntry]): the sidebar's last
/// row, which opens [DownloadEntryPanel] anchored to it. Bottom-bar layouts
/// ([sidebar] false) have no entry over the content, where it would cover
/// the page; there the Me destination carries the status
/// ([DownloadStatusDestination]) and Me lists Downloads. The floating
/// position stays saved for the shell, though nothing floats. [hidden] takes
/// the entry away for a page that needs the whole screen.
FrostShellTaskEntry appDownloadTaskEntry({required bool sidebar, bool hidden = false}) => FrostShellTaskEntry(
  visible: sidebar && !hidden,
  // Nothing is built for the floating placement, so no hidden button is
  // left to take a flight.
  builder: (context, placement) => placement == FrostShellTaskEntryPlacement.sidebar ? DownloadEntryButton(placement: placement) : const SizedBox.shrink(),
  // The shell rebuilds this entry when the language changes.
  sidebarLabel: t.navigation.downloads,
  panel: FrostShellTaskPanel(title: t.navigation.downloads, builder: (context) => const DownloadEntryPanel()),
  initialFloatingPosition: AppSettings.downloadEntryPosition,
  onFloatingPositionChanged: (position) => AppSettings.downloadEntryPosition = position,
);

/// The bounce a flight target gives as a download lands on it.
mixin _LandingBounce<T extends StatefulWidget> on State<T>, SingleTickerProviderStateMixin<T> {
  late final _landing = AnimationController(vsync: this, duration: FrostMotion.duration(context, FrostMotion.feedback));

  void bounce() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    unawaited(_landing.forward(from: 0));
  }

  /// Built once: a curve applied as a tween adds no listener of its own to
  /// the controller, which every rebuild would otherwise leave behind.
  /// The curve eases the controller's 0–1 first; the sequence then maps it
  /// to the scale ([Animatable.chain] applies its argument first).
  late final _scale = _landing.drive(
    TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.12), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0), weight: 1),
    ]).chain(CurveTween(curve: Curves.easeOut)),
  );

  Widget bouncing(Widget child) => ScaleTransition(scale: _scale, child: child);

  @override
  void dispose() {
    _landing.dispose();
    super.dispose();
  }
}

/// The global rect of a count badge laid out under [key]; [center] places it
/// within the laid-out rect.
Rect? _badgeRectOf(GlobalKey key, Offset Function(Rect rect) center) {
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  return Rect.fromCenter(center: center(box.localToGlobal(Offset.zero) & box.size), width: 18, height: 18);
}

class DownloadEntryButton extends ConsumerStatefulWidget {
  const DownloadEntryButton({required this.placement, super.key});

  final FrostShellTaskEntryPlacement placement;

  @override
  ConsumerState<DownloadEntryButton> createState() => _DownloadEntryButtonState();
}

class _DownloadEntryButtonState extends ConsumerState<DownloadEntryButton> with SingleTickerProviderStateMixin, _LandingBounce implements DownloadFlightTarget {
  final _buttonKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    DownloadFlight.attach(this);
  }

  @override
  void dispose() {
    DownloadFlight.detach(this);
    super.dispose();
  }

  // The count sits at the top end of the row's leading icon.
  @override
  Rect? get badgeRect => _badgeRectOf(_buttonKey, (rect) => Offset(rect.left + 30, rect.center.dy - 8));

  @override
  void land() => bounce();

  @override
  Widget build(BuildContext context) {
    final activity = ref.watch(downloadActivityProvider);
    return bouncing(
      KeyedSubtree(
        key: _buttonKey,
        // No action of its own: the shell opens the entry's panel.
        child: FrostShellTaskButton(
          icon: PivIcons.download,
          label: context.t.navigation.downloads,
          badge: activity.badge,
          badgeTone: activity.badgeTone,
          progress: activity.progress,
          onPressed: null,
        ),
      ),
    );
  }
}

/// The Me destination of the bottom bar while it carries the download status
/// ([FrostNavDestination.builder]): it says what its count means to
/// assistive technology, and takes flights while the bar is on screen.
class DownloadStatusDestination extends ConsumerStatefulWidget {
  const DownloadStatusDestination({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<DownloadStatusDestination> createState() => _DownloadStatusDestinationState();
}

class _DownloadStatusDestinationState extends ConsumerState<DownloadStatusDestination>
    with SingleTickerProviderStateMixin, _LandingBounce
    implements DownloadFlightTarget {
  final _key = GlobalKey();
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    DownloadFlight.attach(this);
  }

  @override
  void dispose() {
    DownloadFlight.detach(this);
    super.dispose();
  }

  // The bar belongs to the destination's root page: a page pushed over it
  // hides it, and nothing flies there. The count sits at the top end of the
  // centred icon.
  @override
  Rect? get badgeRect => (_route?.isCurrent ?? true) ? _badgeRectOf(_key, (rect) => Offset(rect.center.dx + 10, rect.top + 12)) : null;

  @override
  void land() => bounce();

  @override
  Widget build(BuildContext context) {
    _route = ModalRoute.of(context);
    final status = ref.watch(downloadActivityProvider).statusLabel(context.t);
    return bouncing(
      KeyedSubtree(
        key: _key,
        child: MergeSemantics(
          child: Semantics(hint: status, child: widget.child),
        ),
      ),
    );
  }
}

/// Confirms a saved download in a toast whose action opens the downloads
/// page, for when the download entry is out of sight.
void toastDownloadSaved(String path) => FrostToast.success(
  t.illust.toast.downloadComplete(name: p.basename(path)),
  actionLabel: t.downloadEntry.viewDownloads,
  onAction: () => unawaited(AppRouter.router.push(AppRoute.downloads.path)),
);

/// Closes the entry's panel, in whichever form it takes, then opens
/// [location] from the entry.
void _openFromPanel(BuildContext context, String location) {
  unawaited(closeFrostPanelThen(context, (origin) => GoRouter.of(origin).push(location)));
}

/// The download manager the entry's panel acts through.
final downloadManagerProvider = Provider<DownloadManager>((ref) => downloadManager);

/// The entry's panel: the overall progress and counts, bulk actions, every
/// item in the downloads page's order (what is unfinished, failures first,
/// then what is done), and the way to the downloads page.
/// It keeps one size whatever it holds. Closing it never cancels.
class DownloadEntryPanel extends ConsumerStatefulWidget {
  const DownloadEntryPanel({super.key});

  static const width = 400.0;

  /// At the normal text size; larger text makes the panel taller.
  static const height = 400.0;

  /// The most of the window's height the panel takes at large text.
  static const maxWindowShare = .7;

  @override
  ConsumerState<DownloadEntryPanel> createState() => _DownloadEntryPanelState();
}

class _DownloadEntryPanelState extends ConsumerState<DownloadEntryPanel> {
  /// Actions still running; each runs once at a time.
  final _busy = <Object>{};

  /// Runs [action] unless it is already running; a failure says so.
  Future<void> _run(Object key, Future<void> Function(DownloadManager manager) action) async {
    if (!_busy.add(key)) return;
    setState(() {});
    try {
      await runDownloadAction(() => action(ref.read(downloadManagerProvider)));
    } finally {
      if (mounted) setState(() => _busy.remove(key));
    }
  }

  FrostActionState _state(Object key) => _busy.contains(key) ? const FrostActionState.running() : FrostActionState.idle;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final labels = t.settings.downloads;
    final activity = ref.watch(downloadActivityProvider);
    final items = downloadListOrder(activity.items);
    final media = MediaQuery.of(context);
    void open(String location) => _openFromPanel(context, location);

    final progress = activity.progress;
    final summary = Wrap(
      children: [
        FrostText(
          [
            '${labels.files} ${activity.total}',
            '${labels.active} ${activity.active}',
            '${labels.saved} ${activity.saved}',
          ].join(' · '),
          role: FrostTextRole.footnote,
          tone: FrostTextTone.secondary,
        ),
        if (activity.failed > 0) FrostText(' · ${labels.failed} ${activity.failed}', role: FrostTextRole.footnote, tone: FrostTextTone.negative),
        if (activity.cancelled > 0) FrostText(' · ${labels.cancelled} ${activity.cancelled}', role: FrostTextRole.footnote, tone: FrostTextTone.secondary),
      ],
    );
    final bulk = [
      if (ref.read(downloadManagerProvider).hasRetryableFailures(items.expand((item) => item.tasks)))
        FrostButton.quiet(
          label: t.downloadEntry.retryFailed,
          state: _state(#retryFailed),
          onPressed: _busy.contains(#retryFailed) ? null : () => unawaited(_run(#retryFailed, (manager) => manager.retryFailed())),
        ),
      if (items.any((item) => item.state == DownloadItemState.completed))
        FrostButton.quiet(
          label: t.downloadEntry.clearCompleted,
          state: _state(#clearCompleted),
          onPressed: _busy.contains(#clearCompleted) ? null : () => unawaited(_run(#clearCompleted, (manager) => manager.clearCompleted())),
        ),
    ];

    return SizedBox(
      width: DownloadEntryPanel.width,
      height: math.min(media.textScaler.scale(DownloadEntryPanel.height), media.size.height * DownloadEntryPanel.maxWindowShare),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FrostGap.related,
        children: [
          if (progress != null)
            Row(
              spacing: FrostGap.related,
              children: [
                Expanded(
                  child: FrostProgressBar(value: progress, semanticLabel: labels.downloading),
                ),
                FrostText('${(progress * 100).round()}%', role: FrostTextRole.footnote, tone: FrostTextTone.secondary),
              ],
            ),
          // On one line when the panel has room; otherwise the bulk actions
          // go under the counts.
          FrostFit(
            candidates: [
              (context) => Row(mainAxisSize: MainAxisSize.min, spacing: FrostGap.related, children: [summary, ...bulk]),
              (context) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  summary,
                  if (bulk.isNotEmpty) Wrap(spacing: FrostGap.related, children: bulk),
                ],
              ),
            ],
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: FrostEmptyState(icon: PivIcons.download, title: labels.noTasks, message: labels.noTasksMessage),
                  )
                : FrostLoadingScrollView(
                    primary: false,
                    slivers: [
                      SliverList.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final detail = _detail(t, item);
                          return FrostTaskRow(
                            key: ValueKey(item.key),
                            title: downloadItemTitle(item),
                            contentTitle: true,
                            status: switch (item.state) {
                              DownloadItemState.active || DownloadItemState.collecting => FrostTaskStatus.running,
                              DownloadItemState.failed => FrostTaskStatus.failed,
                              DownloadItemState.completed => FrostTaskStatus.completed,
                              DownloadItemState.cancelled => FrostTaskStatus.cancelled,
                            },
                            progress: item.state == DownloadItemState.active ? item.progress : null,
                            detail: detail.isEmpty ? null : detail,
                            thumbnail: DownloadThumbnail(source: item.source, url: item.source.thumbnailUrl ?? item.onlyTask?.thumbnailUrl),
                            actions: [
                              // Failed files can be retried while the rest of
                              // their item still downloads.
                              if (item.tasks.any((task) => task.needsRetry && ref.read(downloadManagerProvider).canRetry(task)))
                                FrostTaskAction(
                                  label: t.common.retry,
                                  icon: PivIcons.refreshCw,
                                  // A retry still running is not asked again.
                                  onPressed: () => unawaited(
                                    _run(item.key, (manager) async {
                                      for (final task in item.tasks.where((task) => task.needsRetry && manager.canRetry(task))) {
                                        await manager.retry(task.id);
                                      }
                                    }),
                                  ),
                                ),
                            ],
                            onPressed: () => open(AppLocations.downloads(item: item.key)),
                          );
                        },
                      ),
                    ],
                  ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FrostButton.quiet(label: t.downloadEntry.viewAll, onPressed: () => open(AppRoute.downloads.path)),
          ),
        ],
      ),
    );
  }

  /// The files and their size, or what stands in the way of them.
  String _detail(Translations t, DownloadItem item) {
    final labels = t.settings.downloads;
    final size = item.tasks.fold<int>(0, (sum, task) => sum + task.receivedBytes);
    return switch (item.state) {
      DownloadItemState.collecting => labels.collectingPosts(count: item.collectedPosts ?? 0),
      DownloadItemState.failed => labels.filesFailed(count: item.failed),
      DownloadItemState.cancelled => labels.cancelled,
      // One file's progress is its bar; its size says how far along it is.
      DownloadItemState.active => [
        if (item.total > 1) labels.filesProgress(done: item.completed, total: item.total),
        if (item.failed > 0) labels.filesFailed(count: item.failed),
        if (item.onlyTask case final task?) downloadBytesLabel(task) else if (size > 0) formatByteSize(size),
      ].join(' · '),
      DownloadItemState.completed => [
        if (item.total > 1) labels.filesCount(count: item.total),
        if (size > 0) formatByteSize(size),
      ].join(' · '),
    };
  }
}
