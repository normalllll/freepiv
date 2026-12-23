# Release packages and in-app updates

English | [Simplified Chinese](README_zh_cn.md)

In-app updates and the release tools come from [flutter_release_updater](https://github.com/normalllll/flutter_release_updater). Its README covers the release rules, the trust model, downloads and testing. This page has what is specific to freepiv.

## Where things are

| Path | Contents |
| --- | --- |
| `release_rules.json` | The rules of the releases: repository, tag, application ID, certificate, channels, packing and the names of all assets. The app, the Windows build and the release tools read it |
| `lib/core/updates/app_updates.dart` | The app's updater |
| `rust/src/api/update.rs` | Bridge to the `release_updater` crate in the app's own Rust library |
| `tool/device_updates.dart`, `lib/dev/sample_updates.dart` | Updaters for tests on a device and for the sample app |

`pubspec.yaml` and `rust/Cargo.toml` pin the same revision. The workflow checks the tools out at that revision through `.github/actions/release-tools`, which refuses two different ones. To update, change both. To build against a local checkout, override both as the README of flutter_release_updater describes.

## Release assets

The published names stay as they are, since older versions look for them. The order in `release_rules.json` decides which one a manual download offers.

| Asset | Use |
| --- | --- |
| `freepiv-win-x64-Setup.exe` | Per-user installer |
| `freepiv-x.y.z-win-x64-full.nupkg` | Full update package for the installer and the portable copy |
| `windows-x64.zip` | Portable copy with its updater, which older clients find by this name |
| `app-<abi>-release.apk` | Android package for `arm64-v8a`, `armeabi-v7a` or `x86_64`, or `universal` for all of them |

Only official tag builds set `FREEPIV_UPDATE_CHANNEL`, to `win-x64` or `android`. Development and third-party builds without it offer manual updates only. Keep the existing Android keystore and release secrets.

The Windows files are not Authenticode signed, so SmartScreen may prompt. Whoever can publish a release can update installed Windows copies: protect repository access and tags, and consider GitHub's immutable releases.

## What users see when something fails

| Situation | Result |
| --- | --- |
| No connection at startup | Nothing; the check on the About page reports it |
| The release has no compatible package | The release page opens |
| The asset metadata or package cannot be verified | The update is refused and nothing is installed |
| The connection breaks during the download | The download reconnects by itself and continues where it stopped; after several failures without progress it stops with an error |
| The download fails, is cancelled, or the app closes during it | The current version stays; the next download of the same package continues where this one stopped |
| Downloads are unfinished at the restart or installation | The app asks first; interrupted downloads can be retried |
| Android: the app may not install apps yet | The system settings open. The installation continues when the user comes back with the permission; otherwise the update stays ready. Some Android versions end the app when the permission changes; the update is then ready at the next start |
| Android: the user declines the system's dialog, or cancels in the app | The update stays ready to install |
| Windows: the updater cannot replace the files | The old version is put back and opens again; the update can be tried once more. If something blocks even that, the old version stays in `packages\VelopackTemp` of the installation: rerun Setup or extract the portable ZIP into a new folder. Log: `%LOCALAPPDATA%\velopack\velopack_freepiv.log` |

Partial packages live under `%TEMP%\io.github.normalllll.freepiv-update` on Windows and in a directory of the same name in the app's cache on Android. After changing proxy settings, cancel and start the download again to use the new proxy without discarding progress.

User data on Windows is in `%APPDATA%\io.github.normalllll\freepiv` and is touched by neither updates nor uninstalling. Uninstalling removes the `pixiv://` registration when it points to the copy being removed.

## Packing locally

With a checkout of flutter_release_updater beside this one, at the pinned revision:

```
flutter build windows --release
node ../flutter_release_updater/tool/package_windows.mjs 1.2.3+45 build/packages
node ../flutter_release_updater/tool/check_apks.mjs <APK directory> 1.2.3+45
```

The Windows installer uses the real package name: running it on a machine with freepiv replaces shortcuts of that name and the installed copy.

## Testing on a device

Build both sample-data APKs on the same computer. The separate `.debug` application ID keeps the installed release intact. Pick a higher test version. Build the update and start the local service in one terminal, then run the old version in a second terminal.

```
flutter build apk --debug -t tool/automation_entry.dart --target-platform android-arm64 -P APPLICATION_ID_SUFFIX=.debug --build-name 9.0.0 --build-number 900
cp -r build/app/outputs/apk/debug <APK-directory-outside-build>
node ../flutter_release_updater/tool/serve_test_update.mjs <APK-directory-outside-build> 9.0.0+900 --rate 2048 --cut 20
```

```
adb reverse tcp:8123 tcp:8123
flutter run --debug -t tool/automation_entry.dart -P APPLICATION_ID_SUFFIX=.debug --dart-define=FREEPIV_TEST_UPDATE_SERVER=http://127.0.0.1:8123
```

Download in **Me → About** and go through the checks in the README of flutter_release_updater.
