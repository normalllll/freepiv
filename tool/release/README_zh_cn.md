# 发行包与应用内更新

[English](README.md) | 简体中文

应用内更新和发行工具来自 [flutter_release_updater](https://github.com/normalllll/flutter_release_updater)。发行规则、信任来源、下载行为和测试方法见它的 README，本页只说明 freepiv 特有的内容。

## 代码位置

| 路径 | 内容 |
| --- | --- |
| `release_rules.json` | 发行规则：仓库、标签、包名、证书、渠道、打包信息和全部附件名。应用、Windows 构建和发行工具都读取它 |
| `lib/core/updates/app_updates.dart` | 应用的更新器 |
| `rust/src/api/update.rs` | 连接应用自身 Rust 库中的 `release_updater` |
| `tool/device_updates.dart`、`lib/dev/sample_updates.dart` | 真机测试和示例应用使用的更新器 |

`pubspec.yaml` 和 `rust/Cargo.toml` 固定同一个修订版本。工作流通过 `.github/actions/release-tools` 检出该版本的工具，两处不一致时会停止。升级时需同时修改两处。使用本地检出构建时，按 flutter_release_updater 的 README 覆盖这两处依赖。

## 发行附件

已发布的名称是固定的：旧版本按这些名称查找附件。`release_rules.json` 中的顺序决定手动下载时提供哪一个。

| 附件 | 用途 |
| --- | --- |
| `freepiv-win-x64-Setup.exe` | 当前用户安装包 |
| `freepiv-x.y.z-win-x64-full.nupkg` | 安装版和绿色版共用的全量更新包 |
| `windows-x64.zip` | 带更新器的绿色版，旧客户端只认这个文件名 |
| `app-<abi>-release.apk` | Android 安装包，`<abi>` 为 `arm64-v8a`、`armeabi-v7a`、`x86_64`，或包含全部架构的 `universal` |

只有官方版本标签构建设置 `FREEPIV_UPDATE_CHANNEL`，值为 `win-x64` 或 `android`。未设置渠道的开发版和第三方构建只提供手动更新。保留原有 Android 密钥库和发布机密。

Windows 文件没有 Authenticode 签名，SmartScreen 可能会提示。能发布版本的人就能更新已安装的 Windows 副本，因此要保护仓库权限和标签，可选用 GitHub 的不可变发行版。

## 出错时用户看到的结果

| 情况 | 结果 |
| --- | --- |
| 启动时没有网络 | 不提示；在“关于”页手动检查时会显示错误 |
| 发行中没有适用的更新包 | 打开发布页 |
| 附件信息或更新包无法验证 | 拒绝更新，不安装任何内容 |
| 下载途中网络中断 | 自动重新连接并从中断处继续；连续多次失败且没有进展时停止并提示错误 |
| 下载失败、被取消，或下载时关闭了应用 | 保留当前版本；下次下载同一个更新包时从中断处继续 |
| 重启或安装时仍有未完成的下载 | 先询问用户；被中断的下载可以重试 |
| Android：应用还没有安装应用的权限 | 打开系统设置。授权后返回会继续安装，否则更新保持可安装状态。部分 Android 版本在权限改变时会结束应用，下次启动时更新仍可安装 |
| Android：用户在系统弹窗中拒绝，或在应用中取消 | 更新保持可安装状态 |
| Windows：更新器无法替换文件 | 恢复并重新打开旧版本，可再次更新。如果连恢复也被阻止，旧版本保留在安装目录的 `packages\VelopackTemp` 中，请重新运行安装包或将绿色版解压到新目录。日志：`%LOCALAPPDATA%\velopack\velopack_freepiv.log` |

未下载完的更新包在 Windows 上保存在 `%TEMP%\io.github.normalllll.freepiv-update` 下，在 Android 上保存在应用缓存的同名目录中。更改代理设置后，取消并重新开始下载即可使用新代理，已下载的进度会保留。

Windows 用户数据位于 `%APPDATA%\io.github.normalllll\freepiv`，更新和卸载都不会改动。卸载时，如果 `pixiv://` 注册指向被卸载的副本，会一并移除。

## 本地打包

在同级目录检出 flutter_release_updater 的固定修订版本，然后运行：

```
flutter build windows --release
node ../flutter_release_updater/tool/package_windows.mjs 1.2.3+45 build/packages
node ../flutter_release_updater/tool/check_apks.mjs <APK 目录> 1.2.3+45
```

Windows 安装包使用正式的包名：在装有 freepiv 的机器上运行，会替换同名快捷方式和已安装的副本。

## 真机测试

在同一台电脑上构建两个使用示例数据的调试版本。独立的 `.debug` 包名不会覆盖正式版。选用高于当前版本的测试版本号。在第一个终端构建更新包并运行本地服务，在第二个终端启动旧版。

```
flutter build apk --debug -t tool/automation_entry.dart --target-platform android-arm64 -P APPLICATION_ID_SUFFIX=.debug --build-name 9.0.0 --build-number 900
cp -r build/app/outputs/apk/debug <APK-directory-outside-build>
node ../flutter_release_updater/tool/serve_test_update.mjs <APK-directory-outside-build> 9.0.0+900 --rate 2048 --cut 20
```

```
adb reverse tcp:8123 tcp:8123
flutter run --debug -t tool/automation_entry.dart -P APPLICATION_ID_SUFFIX=.debug --dart-define=FREEPIV_TEST_UPDATE_SERVER=http://127.0.0.1:8123
```

在 **我的 → 关于** 下载，并按 flutter_release_updater 的 README 逐项检查。
