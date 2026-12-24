// Checks which application ID Gradle gives each kind of Android build, from
// the manifest it merges. Builds no APK, installs nothing.
//
//   dart tool/check_android_identity.dart
//
// Needs the Android SDK and one earlier `flutter build apk`, which writes the
// Gradle wrapper.
import 'dart:io';

const _app = 'io.github.normalllll.freepiv';

typedef _Case = ({String name, String? target, String? suffix, String? id});

Future<void> main() async {
  final root = File.fromUri(Platform.script).parent.parent;
  final cases = <_Case>[
    (name: 'no target, as Android Studio builds', target: null, suffix: null, id: _app),
    (name: 'the app', target: 'lib/main.dart', suffix: null, id: _app),
    (name: 'the app by another spelling', target: './tool/../lib/main.dart', suffix: null, id: _app),
    (name: 'the app by its full path', target: '${root.path}${Platform.pathSeparator}lib${Platform.pathSeparator}main.dart', suffix: null, id: _app),
    (name: 'the app beside itself', target: 'lib/main.dart', suffix: '.review', id: '$_app.review'),
    (name: 'automation', target: 'tool/automation_entry.dart', suffix: null, id: '$_app.debug'),
    (name: 'automation with an empty suffix', target: 'tool/automation_entry.dart', suffix: '', id: '$_app.debug'),
    (name: 'automation with its own suffix', target: 'tool/automation_entry.dart', suffix: '.review', id: '$_app.review'),
    (name: 'a suffix without its dot', target: 'tool/automation_entry.dart', suffix: 'review', id: '$_app.review'),
    (name: 'a device test by its full path', target: '${root.path}/integration_test/appearance_device_test.dart', suffix: null, id: '$_app.debug'),
    (name: 'an entry outside the project', target: '${Directory.systemTemp.path}/listener.dart', suffix: null, id: '$_app.debug'),
    (name: 'another main.dart', target: 'tool/main.dart', suffix: null, id: '$_app.debug'),
    (name: 'a suffix that is only a dot', target: 'tool/automation_entry.dart', suffix: '.', id: null),
    (name: 'a suffix that is no name', target: 'tool/automation_entry.dart', suffix: '../x', id: null),
  ];
  var failed = 0;
  for (final build in cases) {
    final actual = await _id(root, build);
    final passed = actual == build.id;
    if (!passed) failed++;
    stdout.writeln('${passed ? 'ok  ' : 'FAIL'} ${build.name}: ${actual ?? 'refused'}${passed ? '' : ', expected ${build.id ?? 'a refusal'}'}');
  }
  if (failed > 0) exitCode = 1;
}

/// The ID in the manifest merged for [build]; null when Gradle refuses the
/// suffix.
Future<String?> _id(Directory root, _Case build) async {
  final android = '${root.path}/android';
  final result = await Process.run(
    Platform.isWindows ? '$android/gradlew.bat' : '$android/gradlew',
    [
      '-q',
      ':app:processDebugMainManifest',
      if (build.target case final target?) '-Ptarget=$target',
      if (build.suffix case final suffix?) '-PAPPLICATION_ID_SUFFIX=$suffix',
    ],
    workingDirectory: android,
    environment: {'ORG_GRADLE_PROJECT_APPLICATION_ID_SUFFIX': ''},
  );
  if (result.exitCode != 0) {
    if ('${result.stderr}'.contains('is not a package name part')) return null;
    throw ProcessException('gradlew', const [], '${result.stderr}', result.exitCode);
  }
  final manifest = File('${root.path}/build/app/intermediates/merged_manifest/debug/processDebugMainManifest/AndroidManifest.xml');
  return RegExp(r'\bpackage="([^"]+)"').firstMatch(manifest.readAsStringSync())!.group(1);
}
