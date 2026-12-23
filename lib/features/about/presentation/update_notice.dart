import 'dart:async';

import 'package:flutter_release_updater/flutter_release_updater.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/app/router/app_router.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';

/// Tells the user, away from the About page, what an update is waiting for.
void announceUpdate(AppUpdateState state) {
  final labels = t.about;
  final message = switch (state) {
    UpdateAvailable(:final release, package: _?) => labels.updateAvailable(version: release.version, buildNumber: release.buildNumber),
    UpdateReady(:final release) => labels.updateReady(version: release.version, buildNumber: release.buildNumber),
    UpdateFailed(untrusted: true) => labels.updateUntrusted,
    UpdateFailed(step: UpdateStep.download) => labels.downloadUpdateFailed,
    _ => null,
  };
  if (message == null || AppRouter.currentUri.path == AppRoute.about.path) return;
  FrostToast.actionableInfo(
    message,
    actionLabel: labels.viewUpdate,
    // Switching accounts replaces the router while an update can still be downloading.
    onAction: () => unawaited(AppRouter.router.push(AppRoute.about.path)),
  );
}
