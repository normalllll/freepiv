import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/install_test_build.dart';

void main() {
  late Directory folder;
  late String apk;
  late List<List<String>> calls;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('install_test_build');
    apk = '${folder.path}/app-debug.apk';
    File(apk).writeAsStringSync('apk');
    calls = [];
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<String> install({
    required String package,
    String expected = samplePackage,
    String? device = 'serial',
    int readExit = 0,
    ProcessResult? installed,
    String? file,
  }) => installTestBuild(
    file ?? apk,
    device: device,
    expected: expected,
    aapt2: 'aapt2',
    adb: 'adb',
    run: (executable, arguments) async {
      calls.add([executable, ...arguments]);
      return executable == 'aapt2' ? ProcessResult(0, readExit, '$package\n', '') : installed ?? ProcessResult(0, 0, 'Success\n', '');
    },
  );

  Iterable<List<String>> writes() => calls.where((call) => call.first == 'adb');

  test('a test build goes to the named device, and nothing is uninstalled', () async {
    expect(await install(package: samplePackage), samplePackage);
    expect(writes(), [
      ['adb', '-s', 'serial', 'install', '-r', apk],
    ]);
  });

  test('an APK of the app itself is refused before the device is touched', () async {
    await expectLater(install(package: releasedPackage), throwsA(isA<InstallRefused>().having((e) => e.reason, 'reason', contains('replace the app'))));
    expect(writes(), isEmpty);
  });

  test('the app itself cannot be asked for', () async {
    for (final expected in [releasedPackage, '${releasedPackage}x', 'com.example.app', '']) {
      await expectLater(
        install(package: expected, expected: expected),
        throwsA(isA<InstallRefused>()),
        reason: expected,
      );
    }
    expect(calls, isEmpty);
  });

  test('an APK left by another build is refused', () async {
    await expectLater(install(package: '$releasedPackage.review'), throwsA(isA<InstallRefused>()));
    expect(writes(), isEmpty);
  });

  test('an APK that is missing or cannot be read is refused', () async {
    await expectLater(install(package: samplePackage, file: '${folder.path}/none.apk'), throwsA(isA<InstallRefused>()));
    await expectLater(install(package: '', readExit: 1), throwsA(isA<InstallRefused>()));
    await expectLater(install(package: ''), throwsA(isA<InstallRefused>()));
    expect(writes(), isEmpty);
  });

  test('checking only reads the APK', () async {
    expect(await install(package: samplePackage, device: null), samplePackage);
    expect(writes(), isEmpty);
  });

  test('a refused installation is reported and not retried', () async {
    await expectLater(
      install(package: samplePackage, installed: ProcessResult(0, 1, '', 'INSTALL_FAILED_UPDATE_INCOMPATIBLE')),
      throwsA(isA<InstallRefused>().having((e) => e.reason, 'reason', contains('INCOMPATIBLE'))),
    );
    expect(writes(), hasLength(1));
  });
}
