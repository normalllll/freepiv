import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';

/// Loads what a page shows again. False, or an error, when it could not: the
/// page keeps what it had.
typedef AppRefresh = Future<bool> Function();

/// Makes [onRefresh] the page's refresh for the shell's F5 and for the
/// "Refresh" item of a right-click on the page's blank space (items with
/// their own menu, such as cards, keep theirs). Of the registered scopes, the one
/// on the current route in the visible branch refreshes; pages hidden in
/// another destination's branch or covered by a pushed page do not. Nothing on
/// the page tells of a refresh asked for this way, so a failed one is a toast.
class AppRefreshScope extends StatefulWidget {
  const AppRefreshScope({required this.onRefresh, required this.child, super.key});

  final AppRefresh onRefresh;
  final Widget child;

  static final List<_AppRefreshScopeState> _scopes = [];

  /// Refreshes the visible page. Returns whether a page took the refresh.
  static bool refreshVisible() {
    for (final scope in _scopes.reversed) {
      if (scope._visible) {
        unawaited(scope._refresh());
        return true;
      }
    }
    return false;
  }

  @override
  State<AppRefreshScope> createState() => _AppRefreshScopeState();
}

class _AppRefreshScopeState extends State<AppRefreshScope> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      if (!await widget.onRefresh() && mounted) FrostToast.error(FrostScope.labelsOf(context).refreshFailed);
    } catch (error) {
      if (mounted) toastErrorWithCause(FrostScope.labelsOf(context).refreshFailed, error);
    } finally {
      _refreshing = false;
    }
  }

  bool get _visible {
    if (!mounted) return false;
    // An inactive destination branch keeps its pages with tickers muted.
    if (!TickerMode.valuesOf(context).enabled) return false;
    return ModalRoute.isCurrentOf(context) ?? true;
  }

  @override
  void initState() {
    super.initState();
    AppRefreshScope._scopes.add(this);
  }

  @override
  void dispose() {
    AppRefreshScope._scopes.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FrostContextMenuRegion(
    entries: [FrostMenuAction(context.t.common.refresh, leading: const FrostGlyph.icon(PivIcons.refreshCw), onSelected: () => unawaited(_refresh()))],
    child: widget.child,
  );
}
