// The real Android updater against a release on the developer's computer; see
// "Testing on a device" in tool/release/README.md.
import 'package:flutter_release_updater/flutter_release_updater.dart';
import 'package:freepiv/core/updates/app_updates.dart';

/// Where serve_test_update.mjs serves the release.
const _server = String.fromEnvironment('FREEPIV_TEST_UPDATE_SERVER');

const hasDeviceUpdates = _server != '';

AppUpdater deviceUpdater() {
  final releases = appReleasesFrom(testServer: _server);
  // The About page shows the release last seen from there.
  releases.latestRelease.addListener(() => appReleases.latestRelease.value = releases.latestRelease.value);
  return AppUpdater(
    // A test build has an application ID and a certificate of its own.
    findSupport: () async {
      final copy = await findAndroidCopy();
      return copy == null ? const UpdatedByHand() : SelfUpdating(ApkInstaller(releases, copy: copy));
    },
    // A copy that cannot install the served release looks for the official one.
    checkForUpdate: appReleases.check,
  );
}
