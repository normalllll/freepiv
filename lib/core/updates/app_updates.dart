import 'package:flutter_release_updater/flutter_release_updater.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/src/rust/api/update.dart';

/// The repository in release_rules.json, which has everything else about the
/// releases.
const projectUrl = 'https://github.com/normalllll/freepiv';
const latestReleaseUrl = '$projectUrl/releases/latest';

final appReleases = appReleasesFrom();

/// The releases of the app, read through its proxy. A test on a device has
/// them on [testServer].
GitHubReleases appReleasesFrom({String? testServer}) => GitHubReleases(
  channel: const String.fromEnvironment('FREEPIV_UPDATE_CHANNEL'),
  backend: NativeUpdateBackend(
    call: (request) => callUpdater(request: request),
    run: (request) => runUpdater(request: request),
  ),
  proxyUrl: () => AppSettings.proxySettings.activeUrl,
  testServer: testServer,
);

/// The app's updater; the sample app puts its own here.
AppUpdater appUpdater = AppUpdater(findSupport: () => findUpdateSupport(appReleases), checkForUpdate: appReleases.check);
