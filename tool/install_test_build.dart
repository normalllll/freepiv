// Installs a test build on one Android device, after reading from the APK
// itself which app it would install. The app people use is never written.
//
//   dart tool/install_test_build.dart <apk> --device <serial> [--package <id>] [--check]
//
// --package is the ID the build was meant to have, the sample app's own by
// default. --check only reads the APK. Needs the Android SDK.
import 'dart:io';

const releasedPackage = 'io.github.normalllll.freepiv';
const samplePackage = '$releasedPackage.debug';

typedef RunTool = Future<ProcessResult> Function(String executable, List<String> arguments);

/// Why nothing was installed.
class InstallRefused implements Exception {
  const InstallRefused(this.reason);
  final String reason;

  @override
  String toString() => reason;
}

Future<void> main(List<String> arguments) async {
  final values = <String, String>{};
  final files = <String>[];
  var check = false;
  for (var i = 0; i < arguments.length; i++) {
    switch (arguments[i]) {
      case '--check':
        check = true;
      case final option && ('--device' || '--package') when i + 1 < arguments.length:
        values[option] = arguments[++i];
      case final other when other.startsWith('--'):
        return _usage('Unknown or incomplete option $other');
      case final file:
        files.add(file);
    }
  }
  if (files.length != 1) return _usage('Name one APK');
  final device = values['--device'];
  if (!check && device == null) return _usage('Name the device with --device');
  try {
    final sdk = _androidSdk();
    final package = await installTestBuild(
      files.single,
      device: check ? null : device,
      expected: values['--package'] ?? samplePackage,
      aapt2: _aapt2(sdk),
      adb: '$sdk/platform-tools/${Platform.isWindows ? 'adb.exe' : 'adb'}',
      run: Process.run,
    );
    stdout.writeln(check ? 'This APK is $package.' : 'Installed $package on $device.');
  } on InstallRefused catch (refused) {
    stderr.writeln(refused.reason);
    exitCode = 1;
  }
}

void _usage(String problem) {
  stderr.writeln('$problem.\ndart tool/install_test_build.dart <apk> --device <serial> [--package <id>] [--check]');
  exitCode = 64;
}

/// Installs [apk] on [device] once its manifest names [expected]; only reads
/// it when [device] is null. Returns the package.
Future<String> installTestBuild(
  String apk, {
  required String? device,
  required String expected,
  required String aapt2,
  required String adb,
  required RunTool run,
}) async {
  if (!expected.startsWith('$releasedPackage.')) {
    throw InstallRefused('$expected is not a test build of this app. A test build is named $releasedPackage.<suffix>.');
  }
  if (!File(apk).existsSync()) throw InstallRefused('There is no $apk.');
  final read = await run(aapt2, ['dump', 'packagename', apk]);
  final package = '${read.stdout}'.trim();
  if (read.exitCode != 0 || package.isEmpty) {
    throw InstallRefused('Could not read the package of $apk: ${'${read.stderr}'.trim()}');
  }
  if (package != expected) {
    throw InstallRefused(
      '$apk is $package, not $expected. '
      '${package == releasedPackage ? 'Installing it would replace the app itself.' : 'It comes from another build.'}',
    );
  }
  if (device == null) return package;
  // A failed installation is reported, never answered by uninstalling.
  final installed = await run(adb, ['-s', device, 'install', '-r', apk]);
  if (installed.exitCode != 0 || !'${installed.stdout}'.contains('Success')) {
    throw InstallRefused('$package was not installed: ${'${installed.stdout}${installed.stderr}'.trim()}');
  }
  return package;
}

String _androidSdk() {
  for (final name in ['ANDROID_HOME', 'ANDROID_SDK_ROOT']) {
    if (Platform.environment[name] case final path? when Directory(path).existsSync()) return path;
  }
  final local = File.fromUri(Platform.script.resolve('../android/local.properties'));
  if (local.existsSync()) {
    for (final line in local.readAsLinesSync()) {
      if (line.startsWith('sdk.dir=')) return line.substring(8).replaceAll(r'\\', '/').replaceAll(r'\:', ':');
    }
  }
  throw const InstallRefused('No Android SDK: set ANDROID_HOME.');
}

String _aapt2(String sdk) {
  final tools = Directory('$sdk/build-tools');
  final name = Platform.isWindows ? 'aapt2.exe' : 'aapt2';
  final found = [
    if (tools.existsSync())
      for (final version in tools.listSync().whereType<Directory>())
        if (File('${version.path}/$name').existsSync()) '${version.path}/$name',
  ]..sort();
  if (found.isEmpty) throw const InstallRefused('The Android SDK has no build-tools with aapt2.');
  return found.last;
}
