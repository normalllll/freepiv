import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_release_updater/flutter_release_updater.dart';
import 'package:freepiv/core/updates/app_updates.dart';

/// What the sample app finds when it looks for an update.
enum SampleUpdate {
  /// A newer release that downloads in a few seconds.
  available,

  /// A newer release whose download loses its connection and gives up.
  interrupted,

  /// A newer release that the system installs, which the user first has not
  /// allowed and then declines.
  systemInstall,

  /// A release whose package cannot be verified.
  untrusted,

  /// No newer release, in an archive that cannot replace itself.
  archive,
}

/// An updater for [update] that neither uses the network nor changes files.
AppUpdater sampleUpdater(SampleUpdate update) => AppUpdater(
  findSupport: () async => update == SampleUpdate.archive ? const ReplaceableByInstaller(latestReleaseUrl) : SelfUpdating(_SampleInstaller(update)),
  checkForUpdate: () async => null,
);

class _SampleInstaller implements UpdateInstaller {
  const _SampleInstaller(this._update);

  final SampleUpdate _update;

  @override
  Future<AppUpdateInfo?> checkForUpdate() async => const AppUpdateInfo(version: '1.0.0', buildNumber: 100, releaseUrl: latestReleaseUrl, assets: []);

  @override
  Future<UpdatePackage?> packageOf(AppUpdateInfo release) async {
    if (_update == SampleUpdate.untrusted) throw const UntrustedUpdateException('sample');
    if (_update == SampleUpdate.systemInstall) return _SampleApk();
    return _SamplePackage(interrupted: _update == SampleUpdate.interrupted);
  }
}

class _SamplePackage implements RestartPackage {
  const _SamplePackage({required this.interrupted});

  final bool interrupted;

  @override
  int get size => 26 << 20;

  @override
  Future<bool> isDownloaded() async => false;

  @override
  UpdateDownload download({required ValueChanged<UpdateProgress> onProgress}) => _SampleDownload(size, onProgress, interrupted: interrupted);

  @override
  Future<void> installAfterExit() async => throw UnsupportedError('The sample app is not installed');
}

class _SampleApk implements SystemInstallPackage {
  bool _permitted = false;
  Completer<SystemInstallAnswer>? _question;

  @override
  int get size => 26 << 20;

  @override
  Future<bool> isDownloaded() async => false;

  @override
  UpdateDownload download({required ValueChanged<UpdateProgress> onProgress}) => _SampleDownload(size, onProgress, interrupted: false);

  @override
  Future<SystemInstallAnswer> install() async {
    if (!_permitted) {
      _permitted = true;
      return SystemInstallAnswer.notPermitted;
    }
    return (_question = Completer()).future;
  }

  @override
  Future<void> cancelInstall() async => _question?.complete(SystemInstallAnswer.declined);
}

class _SampleDownload implements UpdateDownload {
  _SampleDownload(int size, ValueChanged<UpdateProgress> onProgress, {required bool interrupted}) {
    const steps = 20;
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (interrupted && timer.tick >= steps ~/ 4) {
        onProgress(UpdateProgress(size ~/ 4, reconnecting: true));
        if (timer.tick < steps) return;
        timer.cancel();
        _done.completeError(StateError('The sample download breaks off'));
        return;
      }
      onProgress(UpdateProgress(size * timer.tick ~/ steps));
      if (timer.tick == steps) {
        timer.cancel();
        _done.complete();
      }
    });
  }

  late final Timer _timer;
  final _done = Completer<void>();

  @override
  Future<void> get done => _done.future;

  @override
  Future<void> cancel() async {
    _timer.cancel();
    if (!_done.isCompleted) _done.complete();
  }
}
