import 'dart:async';
import 'dart:ui' show AppExitType;

import 'package:flutter/services.dart' show ServicesBinding;
import 'package:flutter/widgets.dart';
import 'package:flutter_release_updater/flutter_release_updater.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/app/router/leave_guards.dart';
import 'package:freepiv/core/updates/app_updates.dart';
import 'package:freepiv/core/utils/text_format.dart';
import 'package:freepiv/features/about/presentation/update_notice.dart';
import 'package:freepiv/features/downloads/presentation/download_entry.dart';
import 'package:freepiv/features/fanbox/logic.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Where the project's community gathers.
const _telegramUrl = 'https://t.me/+ONtNV3HTQ0NhMzVh';
const _discordUrl = 'https://discord.gg/jQatz6965H';

/// About: the app's icon, name, version and build over
/// one group of rows: Check for updates, which goes on to download and
/// install what it found where the app can, and the project, release,
/// Telegram and Discord links, opened outside.
class AboutPage extends ConsumerStatefulWidget {
  const AboutPage({this.packageInfo = PackageInfo.fromPlatform, this.updater, this.openUrl = _launch, this.exitApp = _exit, super.key});

  final Future<PackageInfo> Function() packageInfo;

  /// The app's own [appUpdater] when null.
  final AppUpdater? updater;

  /// Closes the app for the updater to replace it.
  final Future<void> Function() exitApp;

  /// Opens a link outside the app; false when nothing could.
  final Future<bool> Function(String url) openUrl;

  static Future<bool> _launch(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  static Future<void> _exit() => ServicesBinding.instance.exitApplication(AppExitType.required);

  /// The edge of the app icon.
  static const iconExtent = 72.0;

  @override
  ConsumerState<AboutPage> createState() => _AboutPageState();
}

/// From this text size a phone has no room for Cancel beside the progress.
const _inlineCancelMaxTextScale = 1.5;

class _AboutPageState extends ConsumerState<AboutPage> {
  late final Future<PackageInfo> _packageInfo = widget.packageInfo();
  late final AppUpdater _updater = widget.updater ?? appUpdater;

  /// The installer of the version that updates itself, for a copy that cannot.
  String? _installerUrl;

  @override
  void initState() {
    super.initState();
    unawaited(_findInstaller());
  }

  Future<void> _findInstaller() async {
    if (await _updater.support case ReplaceableByInstaller(:final installerUrl) when mounted) setState(() => _installerUrl = installerUrl);
  }

  /// Checks once at a time. A release the app cannot install itself opens its
  /// download for this platform.
  Future<void> _checkUpdate() async {
    if (_updater.value is UpdateChecking) return;
    final t = context.t.about;
    await _updater.check();
    if (!mounted) return;
    switch (_updater.value) {
      case UpdateFailed(untrusted: false, :final error):
        toastErrorWithCause(t.checkUpdateFailed, error);
      case UpdateAvailable(:final release, package: null):
        // The archive for this platform is no use to an installed copy.
        final downloadUrl = await _updater.support is SelfUpdating ? null : await appReleases.findDownload(release).onError((_, _) => null);
        if (!mounted) return;
        if (downloadUrl == null) FrostToast.warning(t.downloadAssetUnavailable);
        await _open(downloadUrl ?? release.releaseUrl, failure: t.openDownloadFailed);
      case _:
    }
  }

  /// Downloads on, even when the user leaves the page, and then says there
  /// how it ended.
  Future<void> _download() async {
    final result = await _updater.download();
    if (result != null && (!mounted || ModalRoute.isCurrentOf(context) == false)) announceUpdate(result);
  }

  /// Installs the new version, after asking when that would stop downloads or
  /// lose the work of a page below this one: the app closes either for its
  /// updater or by the system's.
  Future<void> _install(UpdatePackage package) async {
    final t = context.t.about;
    final unfinished = await _unfinishedDownloads();
    if (!mounted) return;
    if (unfinished > 0) {
      final (title, message, confirm) = switch (package) {
        RestartPackage() => (t.restartWithDownloadsTitle, t.restartWithDownloadsMessage(count: unfinished), t.restartAnyway),
        SystemInstallPackage() => (t.installWithDownloadsTitle, t.installWithDownloadsMessage(count: unfinished), t.installAnyway),
      };
      final confirmed = await showFrostConfirm(context: context, title: title, message: message, confirmLabel: confirm);
      if (!confirmed || !mounted) return;
    }
    // Agreeing gives nothing up yet: the work stays when the app does.
    final router = GoRouter.of(context).routerDelegate;
    if (!await AppLeaveGuards.ask(() => router.currentConfiguration)) return;
    if (await _updater.install()) await widget.exitApp();
  }

  Future<int> _unfinishedDownloads() async {
    final collecting = ref.read(fanboxDownloadsProvider).length;
    // Listened to until it answers: the provider pauses without a listener.
    final tasks = ref.listenManual(downloadTasksProvider.future, (_, _) {});
    try {
      return downloadActivityOf(await tasks.read()).active + collecting;
    } finally {
      tasks.close();
    }
  }

  Future<void> _open(String url, {String? failure}) async {
    final message = failure ?? context.t.about.openLinkFailed;
    try {
      if (!await widget.openUrl(url) && mounted) FrostToast.error(message);
    } catch (_) {
      if (mounted) FrostToast.error(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return FrostPinnedChrome(
      chrome: FrostContentColumn(
        maxWidth: FrostMetrics.readingMaxWidth,
        child: FrostPageHeader(title: FrostText(t.about.title)),
      ),
      body: FrostLoadingScrollView(
        slivers: [
          const FrostChromeSpacer(),
          SliverToBoxAdapter(
            child: FrostContentColumn(
              maxWidth: FrostMetrics.readingMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: FrostGap.section,
                children: [
                  _Identity(packageInfo: _packageInfo),
                  FrostGroupedSection(
                    children: [
                      ValueListenableBuilder(valueListenable: _updater, builder: (context, state, _) => _updateRow(context, state)),
                      if (_installerUrl case final url?)
                        FrostListRow(
                          leading: const FrostGlyph.icon(PivIcons.download),
                          title: t.about.getInstaller,
                          subtitle: FrostRowSubtitle(t.about.getInstallerHint),
                          accessory: FrostRowAccessory.external,
                          onPressed: () => unawaited(_open(url, failure: t.about.openDownloadFailed)),
                        ),
                      FrostListRow(
                        leading: const FrostGlyph.icon(PivIcons.code),
                        title: t.about.projectPage,
                        subtitle: const FrostRowSubtitle(projectUrl, tone: FrostTextTone.tertiary),
                        accessory: FrostRowAccessory.external,
                        onPressed: () => unawaited(_open(projectUrl)),
                      ),
                      FrostListRow(
                        leading: const FrostGlyph.icon(PivIcons.newspaper),
                        title: t.about.releasePage,
                        subtitle: const FrostRowSubtitle(latestReleaseUrl, tone: FrostTextTone.tertiary),
                        accessory: FrostRowAccessory.external,
                        onPressed: () => unawaited(_open(latestReleaseUrl, failure: t.about.openDownloadFailed)),
                      ),
                      FrostListRow(
                        leading: const FrostGlyph.icon(PivIcons.send),
                        title: t.about.telegram,
                        accessory: FrostRowAccessory.external,
                        onPressed: () => unawaited(_open(_telegramUrl)),
                      ),
                      FrostListRow(
                        leading: const FrostGlyph.icon(PivIcons.messageCircle),
                        title: t.about.discord,
                        accessory: FrostRowAccessory.external,
                        onPressed: () => unawaited(_open(_discordUrl)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Check for updates; it shows what the last check found, or the release
  /// last seen, and offers the one next step.
  Widget _updateRow(BuildContext context, AppUpdateState state) {
    final t = context.t.about;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= _inlineCancelMaxTextScale;
    String version(AppUpdateInfo release, String Function({required Object version, required Object buildNumber}) label) =>
        label(version: release.version, buildNumber: release.buildNumber);
    return ValueListenableBuilder(
      valueListenable: appReleases.latestRelease,
      builder: (context, latest, _) => FrostListRow(
        key: const ValueKey('about-check-update'),
        leading: const FrostGlyph.icon(PivIcons.refreshCw),
        title: t.checkUpdate,
        subtitle: switch (state) {
          UpdateFailed(untrusted: true) => FrostRowSubtitle(t.updateUntrusted, tone: FrostTextTone.negative),
          UpdateFailed(:final step) => FrostRowSubtitle(switch (step) {
            UpdateStep.check => t.checkUpdateFailed,
            UpdateStep.download => t.downloadUpdateFailed,
            UpdateStep.install => t.installUpdateFailed,
          }, tone: FrostTextTone.negative),
          UpdateAvailable(:final release, :final package?) => FrostRowSubtitle('${version(release, t.updateAvailable)} · ${formatByteSize(package.size)}'),
          // The row fades over when its texts change, so the percentage stands
          // beside the ring.
          UpdateDownloading(reconnecting: true) => FrostRowSubtitle(t.reconnectingUpdate),
          UpdateDownloading(:final available) => FrostRowSubtitle(version(available.release, t.downloadingUpdate)),
          UpdateReady(needsPermission: true) => FrostRowSubtitle(t.allowInstalls),
          UpdateReady(:final release) => FrostRowSubtitle(version(release, t.updateReady)),
          UpdateInstalling(package: SystemInstallPackage()) => FrostRowSubtitle(t.confirmInstall),
          UpdateInstalling() => FrostRowSubtitle(t.restartingToUpdate),
          _ => null,
        },
        value: switch (state) {
          UpdateNotNeeded() => t.noUpdate,
          UpdateAvailable(:final release, package: null) => version(release, t.updateAvailable),
          UpdateNotChecked() when latest != null => version(latest, t.latestValue),
          _ => null,
        },
        trailing: switch (state) {
          UpdateChecking() => FrostActivityIndicator(semanticLabel: t.checkingUpdate),
          UpdateInstalling(package: SystemInstallPackage()) => FrostButton.quiet(
            label: context.t.common.cancel,
            onPressed: () => unawaited(_updater.cancelInstall()),
          ),
          UpdateInstalling() => FrostActivityIndicator(semanticLabel: t.restartingToUpdate),
          UpdateAvailable(package: _?) => FrostButton.tinted(label: t.downloadUpdate, onPressed: () => unawaited(_download())),
          UpdateDownloading(:final available, :final progress) => Flex(
            direction: largeText ? Axis.vertical : Axis.horizontal,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: largeText ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            spacing: FrostGap.related,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: FrostGap.related,
                children: [
                  FrostProgressRing(value: progress, semanticLabel: '${version(available.release, t.downloadingUpdate)} · ${_percent(progress)}'),
                  _Percentage(progress),
                ],
              ),
              FrostButton.quiet(label: context.t.common.cancel, onPressed: () => unawaited(_updater.cancelDownload())),
            ],
          ),
          UpdateReady(:final package) => FrostButton.prominent(
            label: switch (package) {
              RestartPackage() => t.restartToUpdate,
              SystemInstallPackage() => t.installUpdate,
            },
            onPressed: () => unawaited(_install(package)),
          ),
          UpdateFailed(:final retry) => FrostButton.quiet(
            label: context.t.common.retry,
            onPressed: () => unawaited(retry == null ? _checkUpdate() : _download()),
          ),
          _ => null,
        },
        onPressed: switch (state) {
          UpdateNotChecked() || UpdateNotNeeded() || UpdateAvailable(package: null) || UpdateFailed(retry: null) => () => unawaited(_checkUpdate()),
          _ => null,
        },
      ),
    );
  }
}

String _percent(double progress) => '${(progress * 100).floor()}%';

/// The percentage in the room of the widest one: the row moves its controls
/// below its texts, and fades over, when they no longer fit beside them.
class _Percentage extends StatelessWidget {
  const _Percentage(this.progress);

  final double progress;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      children: [
        Visibility.maintain(visible: false, child: _text(1)),
        _text(progress),
      ],
    ),
  );

  Widget _text(double progress) => FrostText(_percent(progress), role: FrostTextRole.footnote, tone: FrostTextTone.secondary, tabular: true);
}

/// The app's icon and name, and its version and build once known.
class _Identity extends StatelessWidget {
  const _Identity({required this.packageInfo});

  final Future<PackageInfo> packageInfo;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return FutureBuilder(
      future: packageInfo,
      builder: (context, snapshot) {
        final info = snapshot.data;
        return Column(
          spacing: FrostGap.related,
          children: [
            Image.asset('assets/icon-512.png', width: AboutPage.iconExtent, height: AboutPage.iconExtent, cacheWidth: 256, excludeFromSemantics: true),
            FrostText(t.about.appName, role: FrostTextRole.title1, textAlign: TextAlign.center),
            FrostText(
              switch ((info, snapshot.hasError)) {
                (final info?, _) => t.about.currentVersion(version: info.version, buildNumber: info.buildNumber),
                (_, true) => t.errors.generic,
                _ => t.about.loading,
              },
              role: FrostTextRole.footnote,
              tone: FrostTextTone.secondary,
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}
