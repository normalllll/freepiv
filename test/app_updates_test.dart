import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_release_updater/flutter_release_updater.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/updates/app_updates.dart';
import 'package:freepiv/src/rust/frb_generated.dart';

const _hash = 'abababababababababababababababababababababababababababababababab';

class _Settings implements AppSettingsStore {
  @override
  Map<String, dynamic> load() => {'proxyEnabled': true, 'proxyUrl': 'http://127.0.0.1:7890'};

  @override
  Future<void> write(String key, dynamic value) async {}
}

/// The Rust library, with its answers decided by a test.
class _Native implements RustLibApi {
  late StreamController<String> events;
  Object? answer;
  final requests = <({String method, Map<String, Object?> arguments})>[];

  void _record(String request) {
    final json = jsonDecode(request) as Map<String, Object?>;
    requests.add((method: json['method']! as String, arguments: json['arguments']! as Map<String, Object?>));
  }

  void send(Map<String, Object?> event) => events.add(jsonEncode({'protocol': 1, 'value': event}));

  @override
  Future<String> crateApiUpdateCallUpdater({required String request}) async {
    _record(request);
    return jsonEncode({'protocol': 1, 'value': answer});
  }

  @override
  Stream<String> crateApiUpdateRunUpdater({required String request}) {
    _record(request);
    return events.stream;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AppUpdateInfo _releaseWith(String name) => AppUpdateInfo(
  version: '1.2.3',
  buildNumber: 45,
  releaseUrl: 'https://example.test/release',
  assets: [AppReleaseAsset(name: name, downloadUrl: '$projectUrl/releases/download/v1.2.3%2B45/$name', size: 100, digest: 'sha256:$_hash')],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const app = VelopackApp(packageId: 'freepiv', channel: 'win-x64');
  final native = _Native();

  setUpAll(() async {
    RustLib.initMock(api: native);
    await AppSettings.initialize(store: _Settings());
  });

  setUp(() {
    native
      ..events = StreamController()
      ..answer = null
      ..requests.clear();
  });

  test('downloads and their cancellation reach the library, with the proxy of the app', () async {
    final package = (await VelopackInstaller(appReleases, app).packageOf(_releaseWith('freepiv-1.2.3-win-x64-full.nupkg')))!;
    final progress = <int>[];
    final download = package.download(onProgress: (step) => progress.add(step.received));
    final done = download.done;
    native
      ..send({'started': 7})
      ..send({'received': 40, 'reconnecting': false});
    await pumpEventQueue();
    expect(progress, [40]);
    final (:method, :arguments) = native.requests.single;
    expect(method, 'downloadVelopack');
    expect(arguments['app'], {'packageId': 'freepiv', 'channel': 'win-x64'});
    expect(arguments['source'], {
      'url': '$projectUrl/releases/download/v1.2.3%2B45/freepiv-1.2.3-win-x64-full.nupkg',
      'userAgent': 'io.github.normalllll.freepiv',
      'proxyUrl': 'http://127.0.0.1:7890',
    });
    expect(arguments['cacheDirectory'], endsWith('io.github.normalllll.freepiv-update'));

    final cancelled = download.cancel();
    await pumpEventQueue();
    expect(native.requests.last.method, 'cancel');
    expect(native.requests.last.arguments, {'download': 7});
    await native.events.close();
    await cancelled;
    await done;
  });

  test('requests are answered by the library', () async {
    final installer = VelopackInstaller(appReleases, app);
    for (final installed in [false, true]) {
      native.answer = installed;
      expect(await installer.isInstalled(), installed);
    }
  });

  test('a build without a channel never replaces itself', () async {
    expect(appReleases.channel, isEmpty);
    expect(await findUpdateSupport(appReleases), isA<UpdatedByHand>());
    expect(native.requests, isEmpty);
  });

  test('the rules describe this app', () async {
    final rules = await appReleases.rules;
    expect(rules.repository, projectUrl);
    expect(appReleases.latestUrl(rules), latestReleaseUrl);
    expect(File('android/app/build.gradle.kts').readAsStringSync(), contains('applicationId = "${rules.applicationId}"'));
  });
}
