import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/drafts.dart';
import 'package:freepiv/core/core.dart';
import 'package:freepiv/core/history/history_models.dart';
import 'package:freepiv/core/history/history_service.dart';
import 'package:freepiv/features/history/history_logic.dart';
import 'package:freepiv/features/novel/logic/novel_series_progress.dart';
import 'package:freepiv/features/novel/logic/reading_progress.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';

/// Clears the current account's browsing history after the user confirms;
/// returns whether it did. Other accounts keep theirs, and where novels were
/// left off stays ([confirmResetReadingProgress] forgets that). [onCleared]
/// runs once it is cleared, for a page showing the history to follow.
Future<bool> confirmClearHistory(BuildContext context, {VoidCallback? onCleared}) async {
  final t = context.t.history;
  final account = AppSettings.accounts.activeId;
  final confirmed = await showFrostConfirm(context: context, title: t.clear, message: t.clearMessage, confirmLabel: t.clearConfirm, destructive: true);
  // Asked for one account: another one taking over meanwhile clears nothing.
  if (!confirmed || account == null || AppSettings.accounts.activeId != account) return false;
  await historyRepository.clear(account);
  onCleared?.call();
  return true;
}

/// Forgets where the current account stopped reading every novel, after the
/// user confirms; its browsing history stays. Returns whether it did.
/// Positions shown, or still being read, are read again afterwards.
Future<bool> confirmResetReadingProgress(BuildContext context) async {
  final t = context.t.history;
  final account = AppSettings.accounts.activeId;
  final container = ProviderScope.containerOf(context, listen: false);
  // Closed with the account's scope, should another account, or the same one
  // signed in again, take over meanwhile.
  final scope = container.listen(appDraftsProvider, (_, _) {});
  try {
    final confirmed = await showFrostConfirm(
      context: context,
      title: t.resetProgress,
      message: t.resetProgressMessage,
      confirmLabel: t.resetProgressConfirm,
      destructive: true,
    );
    if (!confirmed || account == null || scope.closed || AppSettings.accounts.activeId != account) return false;
    await historyRepository.clearReadingProgress(account);
    if (!scope.closed) {
      container
        ..invalidate(novelReadingProgressProvider)
        ..invalidate(novelBatchReadingProgressProvider)
        ..invalidate(historySourceProvider);
    }
    return true;
  } finally {
    scope.close();
  }
}

/// Sets the current account's history limit to [limit]. Lowering it below
/// what the account has kept asks first, naming how many of its oldest
/// entries go; confirming applies the limit and deletes them at once, and
/// cancelling keeps the old limit. Other accounts keep their limits and
/// entries.
Future<bool> changeHistoryLimit(BuildContext context, WidgetRef ref, HistoryLimit limit) async {
  final t = context.t.history;
  final notifier = ref.read(historyLimitProvider.notifier);
  final account = AppSettings.accounts.activeId;
  if (account == null) return false;
  final beyond = await historyRepository.countBeyond(account, limit);
  if (beyond > 0) {
    if (!context.mounted) return false;
    final confirmed = await showFrostConfirm(
      context: context,
      title: t.lowerLimitTitle,
      message: t.lowerLimitMessage(count: beyond),
      confirmLabel: t.lowerLimitConfirm,
      destructive: true,
    );
    if (!confirmed || AppSettings.accounts.activeId != account) return false;
    await historyRepository.prune(account, limit);
  }
  notifier.set(account, limit);
  return true;
}
