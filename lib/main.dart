import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_media_cache/flutter_media_cache.dart';
import 'package:freepiv/app/app.dart';
import 'package:freepiv/app/window/app_window.dart';
import 'package:freepiv/app_links/app_links.dart';
import 'package:freepiv/core/downloads/download_manager.dart';
import 'package:freepiv/core/downloads/platform/macos_folder_access.dart';
import 'package:freepiv/core/media/image_size_store.dart';
import 'package:freepiv/core/media/rust_media_source.dart';
import 'package:freepiv/core/services/app_settings_providers.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/core/updates/app_updates.dart';
import 'package:freepiv/features/about/presentation/update_notice.dart';
import 'package:freepiv/features/fanbox/logic.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  await appLinkDispatcher.start();
  useDownloadSessionHeaders(fanboxDownloadSessionHeaders);
  await MacosFolderAccess.restore();
  await initializeAppServices();
  final imageSizes = await HiveImageSizeStore.open();
  await initializeLocaleSettings();
  refreshPixivApiLanguage();
  final updateCheck = appUpdater.checkInBackground();
  // Decoded pictures stay in graphics memory, over a third more than this
  // budget once their mip levels are counted.
  limitDecodedPictureCache(bytes: 150 << 20);
  appPictureStore.trimAutomatically();
  // The bundled Noto Sans CJK subsets are distributed under the SIL OFL.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const ['Noto Sans SC', 'Noto Sans JP'], await rootBundle.loadString('assets/fonts/OFL-NotoSansCJK.txt'));
    // The UI icon font is built from Lucide's sources (ISC).
    yield LicenseEntryWithLineBreaks(const ['Lucide'], await rootBundle.loadString('assets/fonts/LICENSE-Lucide.txt'));
  });
  // The native window stays hidden until the first frame is ready, so the
  // runner's template rectangle never shows; it opens where it was left.
  final window = await prepareAppWindow();
  runApp(FreepivApp(windowController: window, overrides: [imageSizeStoreProvider.overrideWithValue(imageSizes)]));
  await showAppWindow(binding, window);
  await updateCheck;
  announceUpdate(appUpdater.value);
}
