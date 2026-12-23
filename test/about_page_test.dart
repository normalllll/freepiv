import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_release_updater/flutter_release_updater.dart';
import 'package:flutter_release_updater/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/router/leave_guards.dart';
import 'package:freepiv/core/downloads/download_models.dart';
import 'package:freepiv/core/updates/app_updates.dart';
import 'package:freepiv/features/about/presentation/about_page.dart';
import 'package:freepiv/features/downloads/presentation/download_entry.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'support/pilot_harness.dart';

final _opened = <String>[];

Future<PackageInfo> _info() async => PackageInfo(appName: 'freepiv', packageName: 'io.github.normalllll.freepiv', version: '1.2.3', buildNumber: '45');

Future<void> _mount(
  WidgetTester tester,
  Future<AppUpdateInfo?> Function() check, {
  Size size = desktopSize,
  double textScale = 1,
  UpdateSupport support = const UpdatedByHand(),
}) => _mountWith(
  tester,
  AppUpdater(findSupport: () async => support, checkForUpdate: check),
  size: size,
  textScale: textScale,
);

var _exits = 0;

Future<void> _mountWith(
  WidgetTester tester,
  AppUpdater updater, {
  Size size = desktopSize,
  double textScale = 1,
  List<DownloadTaskSnapshot> downloads = const [],
  AppLocale locale = AppLocale.enUs,
}) {
  _opened.clear();
  _exits = 0;
  return mountPilotPage(
    tester,
    overrides: {downloadTasksProvider: downloadTasksProvider.overrideWith((ref) => Stream.value(downloads))},
    AboutPage(
      packageInfo: _info,
      updater: updater,
      exitApp: () async => _exits++,
      openUrl: (url) async {
        _opened.add(url);
        return true;
      },
    ),
    size: size,
    textScale: textScale,
    locale: locale,
  );
}

DownloadTaskSnapshot _task(DownloadStatus status) {
  final created = DateTime(2026);
  return DownloadTaskSnapshot(
    id: status.name,
    origin: ContentFile(Uri.parse('https://example.test/${status.name}')),
    source: const ArtworkSource(illustId: 1, title: 'work'),
    title: status.name,
    filename: status.name,
    status: status,
    saveState: SaveState.none,
    receivedBytes: 0,
    totalBytes: 100,
    progress: 0,
    localPath: null,
    error: null,
    log: null,
    createdAt: created,
    updatedAt: created,
  );
}

/// A page with unsaved work.
class _Editor implements AppLeaveGuard {
  bool agrees = false;
  bool left = false;
  int questions = 0;

  @override
  Object? get guardedWork => 'draft';

  @override
  Future<bool> askLeave() async {
    questions++;
    return agrees;
  }

  @override
  void leave() => left = true;
}

void main() {
  testWidgets('the app, its version and build head the page; each link opens outside', (tester) async {
    await _mount(tester, () async => null);
    expect(find.text(t.about.currentVersion(version: '1.2.3', buildNumber: '45')), findsOneWidget);
    for (final (label, url) in [
      (t.about.projectPage, projectUrl),
      (t.about.releasePage, latestReleaseUrl),
      (t.about.telegram, 'https://t.me/+ONtNV3HTQ0NhMzVh'),
      (t.about.discord, 'https://discord.gg/jQatz6965H'),
    ]) {
      await tester.tap(find.text(label));
      await settlePilot(tester);
      expect(_opened.last, url);
    }
  });

  testWidgets('checking shows the dots and asks once; the row then says it is up to date', (tester) async {
    final answer = Completer<AppUpdateInfo?>();
    var checks = 0;
    await _mount(tester, () {
      checks++;
      return answer.future;
    });
    await tester.tap(find.text(t.about.checkUpdate));
    await tester.pump();
    expect(find.descendant(of: find.byKey(const ValueKey('about-check-update')), matching: find.byType(FrostActivityIndicator)), findsOneWidget);
    await tester.tap(find.text(t.about.checkUpdate));
    await tester.pump();
    expect(checks, 1, reason: 'a second tap while checking asks nothing');
    answer.complete(null);
    await settlePilot(tester);
    expect(find.descendant(of: find.byKey(const ValueKey('about-check-update')), matching: find.byType(FrostActivityIndicator)), findsNothing);
    expect(find.text(t.about.noUpdate), findsOneWidget);
  });

  testWidgets('a newer release shows its version and opens its page', (tester) async {
    await _mount(tester, () async => const AppUpdateInfo(version: '9.9.9', buildNumber: 99, releaseUrl: 'https://example.test/release', assets: []));
    await tester.tap(find.text(t.about.checkUpdate));
    await settlePilot(tester);
    expect(find.text(t.about.updateAvailable(version: '9.9.9', buildNumber: 99)), findsOneWidget);
    expect(_opened, ['https://example.test/release'], reason: 'no asset for the test platform: the release page');
  });

  testWidgets('a failed check says so in the row and retries from there', (tester) async {
    var attempts = 0;
    await _mount(tester, () async {
      if (attempts++ == 0) throw StateError('offline');
      return null;
    });
    await tester.tap(find.text(t.about.checkUpdate));
    await settlePilot(tester);
    expect(find.text(t.about.checkUpdateFailed), findsOneWidget);
    expect(
      find.text(t.common.errorWithCause(message: t.about.checkUpdateFailed, cause: t.errors.generic)),
      findsOneWidget,
      reason: 'the toast gives the cause',
    );
    await tester.tap(find.text(t.common.retry));
    await settlePilot(tester);
    expect(attempts, 2);
    expect(find.text(t.about.noUpdate), findsOneWidget);
    expect(find.text(t.about.checkUpdateFailed), findsNothing);
  });

  testWidgets('an installed copy downloads on request, can cancel, and restarts on request', (tester) async {
    final package = FakePackage();
    await _mountWith(tester, selfUpdater(FakeInstaller(package: package)));
    await tester.tap(find.text(t.about.checkUpdate));
    await settlePilot(tester);
    expect(_opened, isEmpty, reason: 'the archive in the release is not for this copy');
    expect(find.textContaining('40.00 MB'), findsOneWidget);
    expect(package.downloads, isEmpty);

    await tester.tap(find.text(t.about.downloadUpdate));
    await settlePilot(tester);
    final download = package.downloads.single..report(UpdateProgress(package.size ~/ 4, reconnecting: true));
    await tester.pump();
    expect(find.text(t.about.reconnectingUpdate), findsOneWidget);
    download.report(UpdateProgress(package.size ~/ 4));
    await settlePilot(tester);
    expect(find.text(t.about.downloadingUpdate(version: '9.9.9', buildNumber: 99)), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    await tester.tap(find.text(t.common.cancel));
    await settlePilot(tester);
    expect(package.downloads.single.cancelled, isTrue);

    await tester.tap(find.text(t.about.downloadUpdate));
    await settlePilot(tester);
    package.downloads.last.completer.complete();
    await settlePilot(tester);
    expect(find.text(t.about.updateReady(version: '9.9.9', buildNumber: 99)), findsOneWidget);
    expect((package.installs, _exits), (0, 0));
    await tester.tap(find.text(t.about.restartToUpdate));
    await settlePilot(tester);
    expect((package.installs, _exits), (1, 1));
  });

  testWidgets('the update row stands still while the percentage runs', (tester) async {
    final semantics = tester.ensureSemantics();
    final package = FakePackage();
    await _mountWith(tester, selfUpdater(FakeInstaller(package: package)));
    await tester.tap(find.text(t.about.checkUpdate));
    await settlePilot(tester);
    await tester.tap(find.text(t.about.downloadUpdate));
    await settlePilot(tester);
    final row = find.byKey(const ValueKey('about-check-update'));
    // A row that fades over paints nothing at first and then a layer of rising opacity.
    List<int?> layers() => [for (final layer in tester.layers.whereType<OpacityLayer>()) layer.alpha];
    for (final reconnecting in [false, true]) {
      package.downloads.single.report(UpdateProgress(package.size ~/ 20, reconnecting: reconnecting));
      await settlePilot(tester);
      final atRest = layers();
      final cancel = tester.getRect(find.text(t.common.cancel));
      expect(atRest, isNotEmpty);
      package.downloads.single.report(UpdateProgress(package.size, reconnecting: reconnecting));
      for (var frame = 0; frame < 15; frame++) {
        await tester.pump(const Duration(milliseconds: 20));
        expect(layers(), atRest, reason: 'reconnecting: $reconnecting, frame $frame');
      }
      expect(tester.getRect(find.text(t.common.cancel)), cancel);
      expect(find.descendant(of: row, matching: find.text('5%')), findsNothing);
      expect(find.bySemanticsLabel(RegExp(r'^Downloading 9\.9\.9\+99 · 100%')), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets('unfinished downloads hold the restart until the user agrees', (tester) async {
    final package = FakePackage()..downloaded = true;
    final updater = selfUpdater(FakeInstaller(package: package));
    await updater.check();
    await _mountWith(
      tester,
      updater,
      downloads: [
        for (final status in [DownloadStatus.running, DownloadStatus.queued, DownloadStatus.failed]) _task(status),
      ],
    );
    await tester.tap(find.text(t.about.restartToUpdate));
    await settlePilot(tester);
    expect(find.text(t.about.restartWithDownloadsMessage(count: 2)), findsOneWidget);
    await tester.tap(find.text(t.common.cancel));
    await settlePilot(tester);
    expect((package.installs, _exits), (0, 0));
    await tester.tap(find.text(t.about.restartToUpdate));
    await settlePilot(tester);
    await tester.tap(find.text(t.about.restartAnyway));
    await settlePilot(tester);
    expect((package.installs, _exits), (1, 1));
  });

  testWidgets('an Android copy hands the update to the system and stays open', (tester) async {
    final package = FakeSystemPackage()..downloaded = true;
    final updater = selfUpdater(FakeInstaller(package: package));
    await updater.check();
    await _mountWith(tester, updater);
    expect(find.text(t.about.restartToUpdate), findsNothing);
    Future<void> install() async {
      await tester.tap(find.text(t.about.installUpdate));
      await settlePilot(tester);
      expect(find.text(t.about.confirmInstall), findsOneWidget);
    }

    await install();
    package.questions.last.complete(SystemInstallAnswer.notPermitted);
    await settlePilot(tester);
    expect(find.text(t.about.allowInstalls), findsOneWidget);

    await install();
    await tester.tap(find.text(t.common.cancel));
    await settlePilot(tester);
    expect(find.text(t.about.updateReady(version: '9.9.9', buildNumber: 99)), findsOneWidget);
    expect((package.questions.length, _exits), (2, 0));
  });

  testWidgets('unfinished downloads hold the system installation too', (tester) async {
    final package = FakeSystemPackage()..downloaded = true;
    final updater = selfUpdater(FakeInstaller(package: package));
    await updater.check();
    await _mountWith(tester, updater, downloads: [_task(DownloadStatus.running)]);
    await tester.tap(find.text(t.about.installUpdate));
    await settlePilot(tester);
    expect(find.text(t.about.installWithDownloadsMessage(count: 1)), findsOneWidget);
    expect(package.questions, isEmpty);
    await tester.tap(find.text(t.about.installAnyway));
    await settlePilot(tester);
    expect(package.questions, hasLength(1));
  });

  testWidgets('unsaved work on an open page holds the installation until the user gives it up', (tester) async {
    final restart = FakePackage()..downloaded = true;
    final system = FakeSystemPackage()..downloaded = true;
    for (final (package, label, installs) in <(UpdatePackage, String, int Function())>[
      (restart, t.about.restartToUpdate, () => restart.installs),
      (system, t.about.installUpdate, () => system.questions.length),
    ]) {
      final updater = selfUpdater(FakeInstaller(package: package));
      await updater.check();
      await tester.pumpWidget(const SizedBox());
      await _mountWith(tester, updater);
      final editor = _Editor();
      AppLeaveGuards.add(editor);
      addTearDown(() => AppLeaveGuards.remove(editor));
      await tester.tap(find.text(label));
      await settlePilot(tester);
      expect((editor.questions, installs()), (1, 0));
      editor.agrees = true;
      await tester.tap(find.text(label));
      await settlePilot(tester);
      expect((editor.questions, installs()), (2, 1));
      expect(editor.left, isFalse, reason: 'the work stays while the app does');
      AppLeaveGuards.remove(editor);
    }
  });

  testWidgets('an unverifiable update is refused in the row, without a way to install it', (tester) async {
    final installer = FakeInstaller(package: FakePackage())..checkError = const UntrustedUpdateException('digest');
    await _mountWith(tester, selfUpdater(installer));
    await tester.tap(find.text(t.about.checkUpdate));
    await settlePilot(tester);
    expect(find.text(t.about.updateUntrusted), findsOneWidget);
    expect(find.text(t.about.downloadUpdate), findsNothing);
    expect(_opened, isEmpty);
    await tester.tap(find.text(t.common.retry));
    await settlePilot(tester);
    expect(find.text(t.about.downloadUpdate), findsOneWidget);
  });

  testWidgets('an official archive points to the installer', (tester) async {
    await _mount(tester, () async => null, support: const ReplaceableByInstaller('https://example.test/setup'));
    await tester.tap(find.text(t.about.getInstaller));
    await settlePilot(tester);
    expect(_opened, ['https://example.test/setup']);
  });

  for (final locale in AppLocale.values) {
    testWidgets('every update step fits a phone at double text size in ${locale.languageTag}', (tester) async {
      final package = FakePackage();
      final installer = FakeInstaller(package: package);
      final updater = selfUpdater(installer);
      await _mountWith(tester, updater, size: phoneSize, textScale: 2, locale: locale);
      Future<void> check(String step) async {
        await settlePilot(tester);
        expectNoLayoutErrors(tester, where: step);
      }

      await updater.check();
      await check('available');
      unawaited(updater.download());
      await check('downloading');
      package.downloads.last.report(UpdateProgress(package.size));
      await check('downloaded');
      package.downloads.last.report(UpdateProgress(package.size, reconnecting: true));
      await check('reconnecting');
      package.downloads.last.completer.completeError(StateError('offline'));
      await check('failed');
      unawaited(updater.download());
      package.downloads.last.completer.complete();
      await check('ready');
      await updater.install();
      await check('installing');

      final apk = FakeSystemPackage()..downloaded = true;
      final android = selfUpdater(FakeInstaller(package: apk));
      await android.check();
      await tester.pumpWidget(const SizedBox());
      await _mountWith(tester, android, size: phoneSize, textScale: 2, locale: locale);
      await check('ready for the system');
      unawaited(android.install());
      await check('asked by the system');
      apk.questions.last.complete(SystemInstallAnswer.notPermitted);
      await check('not permitted');
    });
  }

  testWidgets('fits a phone at double text size', (tester) async {
    await _mount(tester, () async => throw StateError('offline'), size: phoneSize, textScale: 2);
    await tester.tap(find.text(t.about.checkUpdate));
    await settlePilot(tester);
    expectNoLayoutErrors(tester);
  });

  test('the About strings exist in all four languages', () => expectLocalesComplete(['about']));
}
