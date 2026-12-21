import 'dart:async';
import 'dart:convert';

import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/core/block/block_list.dart';
import 'package:freepiv/core/history/history_models.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:freepiv/core/services/app_storage.dart';
import 'package:freepiv/core/services/pixiv_accounts.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:flutter/widgets.dart';

enum PreviewImageQuality { medium, large }

enum ViewerImageQuality { large, original }

enum DownloadSavePathMode { defaultPath, custom }

enum ReaderLineSpacing {
  compact(1.55),
  regular(1.8),
  relaxed(2.05);

  const ReaderLineSpacing(this.lineHeight);

  /// The line height as a multiple of the font size.
  final double lineHeight;

  /// The spacing closest to a stored free-form line height.
  static ReaderLineSpacing nearest(double lineHeight) {
    if (lineHeight < (compact.lineHeight + regular.lineHeight) / 2) return compact;
    if (lineHeight < (regular.lineHeight + relaxed.lineHeight) / 2) return regular;
    return relaxed;
  }
}

enum ReaderMargins { narrow, regular, wide }

/// [app] follows the app's own theme.
enum ReaderTheme { app, white, paper, green, night, black }

/// [serif] is Song or Mincho by language; [kai] is Kai.
enum ReaderFont { sans, serif, kai }

enum ReaderPageMode { scroll, paged }

enum ReaderPageAnimation { slide, cover, none }

/// How fast auto scroll moves.
enum ReaderAutoScrollSpeed {
  verySlow(12),
  slow(24),
  normal(36),
  fast(60),
  veryFast(96);

  const ReaderAutoScrollSpeed(this.pixelsPerSecond);

  final double pixelsPerSecond;

  /// The step closest to a stored free-form speed in pixels per second.
  static ReaderAutoScrollSpeed nearest(double pixelsPerSecond) {
    var best = normal;
    for (final step in values) {
      if ((step.pixelsPerSecond - pixelsPerSecond).abs() < (best.pixelsPerSecond - pixelsPerSecond).abs()) best = step;
    }
    return best;
  }
}

/// [sides]: the left third goes back and the right third forward; [forward]:
/// every tap goes forward.
enum ReaderTapZones { sides, forward }

enum AppProxyProtocol {
  http,
  socks;

  String get urlScheme {
    return switch (this) {
      AppProxyProtocol.http => 'http',
      AppProxyProtocol.socks => 'socks5',
    };
  }
}

class AppProxySettings {
  const AppProxySettings({required this.enabled, this.url});

  final bool enabled;
  final String? url;

  bool get hasUrl => url != null && url!.isNotEmpty;

  bool get active => enabled && hasUrl;

  String? get activeUrl => active ? url : null;

  AppProxySettings copyWith({bool? enabled, String? url, bool clearUrl = false}) {
    return AppProxySettings(enabled: enabled ?? this.enabled, url: clearUrl ? null : url ?? this.url);
  }

  @override
  int get hashCode => Object.hash(enabled, url);

  @override
  bool operator ==(Object other) {
    return other is AppProxySettings && other.enabled == enabled && other.url == url;
  }
}

/// What the window is painted with. The system's accessibility preferences
/// override it when painting; the choice stays as saved.
enum BackgroundMaterial { ambient, mica, off }

abstract interface class AppSettingsStore {
  Map<String, dynamic> load();

  Future<void> write(String key, dynamic value);
}

final class HiveAppSettingsStore implements AppSettingsStore {
  HiveAppSettingsStore(this._box);

  static Future<HiveAppSettingsStore> open() async {
    await initializeHiveStorage();
    return HiveAppSettingsStore(await Hive.openBox<dynamic>(AppSettings.boxName));
  }

  final Box<dynamic> _box;

  @override
  Map<String, dynamic> load() {
    final values = <String, dynamic>{};
    for (final key in _box.keys) {
      if (key is String) {
        values[key] = _box.get(key);
      }
    }
    return values;
  }

  @override
  Future<void> write(String key, dynamic value) async {
    if (value == null) {
      await _box.delete(key);
    } else {
      await _box.put(key, value);
    }
    await _box.flush();
  }
}

class AppSettings {
  AppSettings._();

  static const boxName = 'app_settings';

  /// The stored Pixiv accounts and which one is current.
  static const accountsKey = 'accounts';

  /// Before several accounts were kept, one session and one search history
  /// were stored under these keys; the first start with accounts moves them.
  static const _legacyAccountSessionKey = 'accountSession';
  static const _legacySearchHistoryKey = 'searchHistory';

  static const _themeModeKey = 'themeMode';
  static const _appearanceKey = 'appearance';
  static const _backgroundMaterialKey = 'backgroundMaterial';
  static const _backgroundIntensityKey = 'backgroundIntensity';
  static const _localeCodeKey = 'localeCode';
  static const _previewImageQualityKey = 'previewImageQuality';
  static const _viewerImageQualityKey = 'viewerImageQuality';
  static const _downloadSavePathModeKey = 'downloadSavePathMode';
  static const _downloadCustomDirectoryKey = 'downloadCustomDirectory';
  static const _maxConcurrentDownloadsKey = 'maxConcurrentDownloads';
  static const _proxyEnabledKey = 'proxyEnabled';
  static const _proxyUrlKey = 'proxyUrl';
  static const _sidebarExpandedKey = 'sidebarExpanded';
  static const _windowPlacementKey = 'windowPlacement';
  static const _readerFontSizeKey = 'readerFontSize';
  static const _readerLineSpacingKey = 'readerLineSpacing';
  static const _readerMarginsKey = 'readerMargins';
  static const _readerThemeKey = 'readerTheme';
  static const _readerFontKey = 'readerFont';
  static const _readerIndentKey = 'readerIndent';
  static const _readerPageModeKey = 'readerPageMode';
  static const _readerPageAnimationKey = 'readerPageAnimation';
  static const _readerTapZonesKey = 'readerTapZones';
  static const _legacyReaderLineHeightKey = 'readerLineHeight';
  static const _legacyReaderAutoScrollSpeedKey = 'readerAutoScrollSpeed';
  static const _readerAutoScrollSpeedKey = 'readerAutoScrollStep';
  static const _readerVolumeKeysKey = 'readerVolumeKeys';
  static const _readerShortcutsHintSeenKey = 'readerShortcutsHintSeen';
  static const _downloadEntryPositionKey = 'downloadEntryPosition';
  static const _recordHistoryKey = 'recordHistory';
  static const _historyLimitKey = 'historyLimit';
  static const _historyLimitsKey = 'historyLimits';
  static const _blockListKey = 'blockList';

  static const defaultBackgroundIntensity = 100;
  static const minBackgroundIntensity = 10;
  static const backgroundIntensityStep = 5;

  /// Keys of settings that no longer exist; a stored value is dropped.
  static const _retiredKeys = {_legacyReduceTransparencyKey, 'navigationPlacement', _legacyReaderLineHeightKey, _legacyReaderAutoScrollSpeedKey};
  static const _legacyReduceTransparencyKey = 'reduceTransparency';

  static const defaultLocaleCode = 'en-US';
  static const supportedLocaleCodes = {'en-US', 'zh-CN', 'zh-Hant-TW', 'ja-JP'};
  static const defaultMaxConcurrentDownloads = 3;
  static const minConcurrentDownloads = 1;
  static const maxConcurrentDownloadsLimit = 6;
  static const readerFontSizeRange = (min: 15.0, max: 26.0, fallback: 18.0);

  static const _settingKeys = {
    accountsKey,
    _themeModeKey,
    _appearanceKey,
    _backgroundMaterialKey,
    _backgroundIntensityKey,
    _localeCodeKey,
    _previewImageQualityKey,
    _viewerImageQualityKey,
    _downloadSavePathModeKey,
    _downloadCustomDirectoryKey,
    _maxConcurrentDownloadsKey,
    _proxyEnabledKey,
    _proxyUrlKey,
    _sidebarExpandedKey,
    _windowPlacementKey,
    _readerFontSizeKey,
    _readerLineSpacingKey,
    _readerMarginsKey,
    _readerThemeKey,
    _readerFontKey,
    _readerIndentKey,
    _readerPageModeKey,
    _readerPageAnimationKey,
    _readerTapZonesKey,
    _readerAutoScrollSpeedKey,
    _readerVolumeKeysKey,
    _readerShortcutsHintSeenKey,
    _downloadEntryPositionKey,
    _recordHistoryKey,
    _historyLimitKey,
    _historyLimitsKey,
    _blockListKey,
  };

  static final Map<String, dynamic> _values = {};
  static AppSettingsStore? _store;

  /// The stored accounts; pages that list them listen to it.
  static final accountsListenable = ValueNotifier<PixivAccountBook>(const PixivAccountBook());

  static PixivAccountBook get _accounts => accountsListenable.value;

  static set _accounts(PixivAccountBook value) => accountsListenable.value = value;

  static PixivAccountBook get accounts => _accounts;

  static set accounts(PixivAccountBook value) {
    _accounts = value;
    _write(accountsKey, value.isEmpty ? null : value.toJson());
  }

  /// What the current account searched for; nothing while signed out.
  static List<String> get searchHistory => _accounts.active?.searchHistory ?? const [];

  static set searchHistory(List<String> value) {
    final active = _accounts.active;
    if (active != null) accounts = _accounts.withEntry(active.copyWith(searchHistory: value));
  }

  static int? get themeMode => _values[_themeModeKey] as int?;

  static set themeMode(int? value) {
    _write(_themeModeKey, value);
  }

  static FrostAppearance get appearance {
    final legacy = themeMode;
    final fallbackMode = legacy != null && legacy >= 0 && legacy < FrostThemeMode.values.length ? FrostThemeMode.values[legacy] : FrostThemeMode.system;
    return FrostAppearance.fromRecord(_values[_appearanceKey], freepivFrostConfig.palettes, fallbackMode: fallbackMode);
  }

  /// Appearance uses a single awaited record, unlike older fire-and-forget settings.
  static Future<void> saveAppearance(FrostAppearance value) async {
    for (final brightness in Brightness.values) {
      if (!validateAccent(value.accentFor(brightness), brightness, freepivFrostConfig.palettes).canApply) {
        throw ArgumentError.value(value.accentFor(brightness), 'accent', 'Unsafe appearance accent');
      }
      final recentCustom = value.customAccentFor(brightness);
      if (recentCustom != null && !validateAccent(recentCustom, brightness, freepivFrostConfig.palettes).canApply) {
        throw ArgumentError.value(recentCustom, 'customAccent', 'Unsafe appearance accent');
      }
    }
    final record = value.toRecord();
    await _activeStore.write(_appearanceKey, record);
    _values[_appearanceKey] = record;
  }

  static BackgroundMaterial get backgroundMaterial => _enumSetting(_backgroundMaterialKey, BackgroundMaterial.values, BackgroundMaterial.ambient);

  static set backgroundMaterial(BackgroundMaterial value) => _write(_backgroundMaterialKey, value.name);

  /// How strongly the blurred artwork shows, as a percentage.
  static int get backgroundIntensity => _values[_backgroundIntensityKey] as int? ?? defaultBackgroundIntensity;

  static set backgroundIntensity(int value) => _write(_backgroundIntensityKey, normalizeBackgroundIntensity(value.toDouble()));

  /// [value] on the intensity scale: a whole step, within its range.
  static int normalizeBackgroundIntensity(double value) => value.isFinite
      ? ((value / backgroundIntensityStep).round() * backgroundIntensityStep).clamp(minBackgroundIntensity, defaultBackgroundIntensity)
      : defaultBackgroundIntensity;

  static String? get localeCode {
    final value = _values[_localeCodeKey];
    if (value is String && supportedLocaleCodes.contains(value)) {
      return value;
    }

    return null;
  }

  static set localeCode(String? value) {
    _write(_localeCodeKey, value == null || supportedLocaleCodes.contains(value) ? value : defaultLocaleCode);
  }

  static PreviewImageQuality get previewImageQuality {
    return _enumSetting(_previewImageQualityKey, PreviewImageQuality.values, PreviewImageQuality.medium);
  }

  static set previewImageQuality(PreviewImageQuality value) {
    _write(_previewImageQualityKey, value.name);
  }

  static ViewerImageQuality get viewerImageQuality {
    return _enumSetting(_viewerImageQualityKey, ViewerImageQuality.values, ViewerImageQuality.large);
  }

  static set viewerImageQuality(ViewerImageQuality value) {
    _write(_viewerImageQualityKey, value.name);
  }

  static DownloadSavePathMode get downloadSavePathMode {
    return _enumSetting(_downloadSavePathModeKey, DownloadSavePathMode.values, DownloadSavePathMode.defaultPath);
  }

  static set downloadSavePathMode(DownloadSavePathMode value) {
    _write(_downloadSavePathModeKey, value.name);
  }

  static String? get downloadCustomDirectory {
    final value = _values[_downloadCustomDirectoryKey];
    if (value is String && value.isNotEmpty) {
      return value;
    }
    return null;
  }

  static set downloadCustomDirectory(String? value) {
    _write(_downloadCustomDirectoryKey, value == null || value.isEmpty ? null : value);
  }

  static int get maxConcurrentDownloads {
    final value = _values[_maxConcurrentDownloadsKey];
    if (value is int && _isValidMaxConcurrentDownloads(value)) {
      return value;
    }
    return defaultMaxConcurrentDownloads;
  }

  static set maxConcurrentDownloads(int value) {
    _write(_maxConcurrentDownloadsKey, _normalizeMaxConcurrentDownloads(value));
  }

  static AppProxySettings get proxySettings {
    return AppProxySettings(enabled: proxyEnabled, url: proxyUrl);
  }

  static set proxySettings(AppProxySettings value) {
    proxyUrl = value.url;
    proxyEnabled = value.enabled;
  }

  static bool get proxyEnabled {
    return _values[_proxyEnabledKey] == true;
  }

  static set proxyEnabled(bool value) {
    _write(_proxyEnabledKey, value);
  }

  static String? get proxyUrl {
    final value = _values[_proxyUrlKey];
    if (value is String) {
      return normalizeProxyUrl(value);
    }
    return null;
  }

  static set proxyUrl(String? value) {
    _write(_proxyUrlKey, value == null ? null : normalizeProxyUrl(value));
  }

  static bool get sidebarExpanded => _values[_sidebarExpandedKey] == true;

  static set sidebarExpanded(bool value) => _write(_sidebarExpandedKey, value);

  /// The desktop window's last normal bounds, display and maximized state.
  static FrostWindowPlacement? get windowPlacement => _windowPlacementFrom(_values[_windowPlacementKey]);

  static set windowPlacement(FrostWindowPlacement? value) => _write(_windowPlacementKey, value?.toMap());

  static double get readerFontSize => _rangeSetting(_readerFontSizeKey, readerFontSizeRange);

  static set readerFontSize(double value) => _write(_readerFontSizeKey, _clampRange(value, readerFontSizeRange));

  static ReaderLineSpacing get readerLineSpacing => _enumSetting(_readerLineSpacingKey, ReaderLineSpacing.values, ReaderLineSpacing.regular);

  static set readerLineSpacing(ReaderLineSpacing value) => _write(_readerLineSpacingKey, value.name);

  static ReaderMargins get readerMargins => _enumSetting(_readerMarginsKey, ReaderMargins.values, ReaderMargins.regular);

  static set readerMargins(ReaderMargins value) => _write(_readerMarginsKey, value.name);

  static ReaderTheme get readerTheme => _enumSetting(_readerThemeKey, ReaderTheme.values, ReaderTheme.app);

  static set readerTheme(ReaderTheme value) => _write(_readerThemeKey, value.name);

  static ReaderFont get readerFont => _enumSetting(_readerFontKey, ReaderFont.values, ReaderFont.sans);

  static set readerFont(ReaderFont value) => _write(_readerFontKey, value.name);

  /// Whether paragraphs start with an indent; on until turned off.
  static bool get readerIndent => _values[_readerIndentKey] != false;

  static set readerIndent(bool value) => _write(_readerIndentKey, value);

  static ReaderPageMode get readerPageMode => _enumSetting(_readerPageModeKey, ReaderPageMode.values, ReaderPageMode.scroll);

  static set readerPageMode(ReaderPageMode value) => _write(_readerPageModeKey, value.name);

  static ReaderPageAnimation get readerPageAnimation => _enumSetting(_readerPageAnimationKey, ReaderPageAnimation.values, ReaderPageAnimation.slide);

  static set readerPageAnimation(ReaderPageAnimation value) => _write(_readerPageAnimationKey, value.name);

  static ReaderTapZones get readerTapZones => _enumSetting(_readerTapZonesKey, ReaderTapZones.values, ReaderTapZones.sides);

  static set readerTapZones(ReaderTapZones value) => _write(_readerTapZonesKey, value.name);

  static ReaderAutoScrollSpeed get readerAutoScrollSpeed => _enumSetting(_readerAutoScrollSpeedKey, ReaderAutoScrollSpeed.values, ReaderAutoScrollSpeed.normal);

  static set readerAutoScrollSpeed(ReaderAutoScrollSpeed value) => _write(_readerAutoScrollSpeedKey, value.name);

  static bool get readerVolumeKeys => _values[_readerVolumeKeysKey] == true;

  static set readerVolumeKeys(bool value) => _write(_readerVolumeKeysKey, value);

  /// Whether the one-time hint about the reader's keyboard shortcuts was shown.
  static bool get readerShortcutsHintSeen => _values[_readerShortcutsHintSeenKey] == true;

  static set readerShortcutsHintSeen(bool value) => _write(_readerShortcutsHintSeenKey, value);

  /// Where the phone layout's floating download button last snapped.
  static FrostFloatingEntryPosition get downloadEntryPosition =>
      _downloadEntryPositionFrom(_values[_downloadEntryPositionKey]) ?? const FrostFloatingEntryPosition();

  static set downloadEntryPosition(FrostFloatingEntryPosition value) =>
      _write(_downloadEntryPositionKey, {'edge': value.edge.name, 'fraction': value.fraction});

  /// Whether viewing a work is noted in the browsing history; on until turned
  /// off.
  static bool get recordHistory => _values[_recordHistoryKey] != false;

  static set recordHistory(bool value) => _write(_recordHistoryKey, value);

  /// How many works the browsing history of an account that has not chosen
  /// its own limit keeps.
  static HistoryLimit get historyLimit => HistoryLimit.named(_values[_historyLimitKey]);

  /// How many works [account]'s browsing history keeps: its own choice, or
  /// [historyLimit]. Each account's choice applies to its entries alone.
  static HistoryLimit historyLimitOf(String account) {
    final limits = _values[_historyLimitsKey];
    return limits is Map && limits.containsKey(account) ? HistoryLimit.named(limits[account]) : historyLimit;
  }

  static void setHistoryLimit(String account, HistoryLimit value) {
    final limits = _values[_historyLimitsKey];
    _write(_historyLimitsKey, {if (limits is Map) ...limits, account: value.name});
  }

  /// The tags and users hidden on this device; the lists that hide them
  /// listen to it.
  static final blockListListenable = ValueNotifier<BlockList>(const BlockList());

  static BlockList get blockList => blockListListenable.value;

  static set blockList(BlockList value) {
    blockListListenable.value = value;
    _write(_blockListKey, value.isEmpty ? null : value.toJson());
  }

  static Future<void> initialize({AppSettingsStore? store}) async {
    _store = store ?? await HiveAppSettingsStore.open();

    final stored = _activeStore.load();
    _values
      ..clear()
      ..addAll(_filterSettings(stored));
    _accounts = PixivAccountBook.fromJson(_values[accountsKey]) ?? const PixivAccountBook();
    blockListListenable.value = BlockList.fromJson(_values[_blockListKey]) ?? const BlockList();
    final resumed = _accounts.withFallbackActive();
    if (resumed != _accounts) accounts = resumed;
    await _migrate(stored);
  }

  /// Reduce transparency became the Off background, and the one stored session
  /// with its search history became the only stored account; retired keys are
  /// removed so they do not stay in the box.
  static Future<void> _migrate(Map<String, dynamic> stored) async {
    // A stored list that cannot be read is cleared and the app starts signed
    // out; the other settings are not touched.
    if (stored.containsKey(accountsKey) && !_values.containsKey(accountsKey)) {
      await _activeStore.write(accountsKey, null);
    }
    if (stored.containsKey(_legacyAccountSessionKey)) {
      final session = _legacySession(stored[_legacyAccountSessionKey]);
      if (_accounts.isEmpty && session != null) {
        final history = stored[_legacySearchHistoryKey];
        final migrated = PixivAccountBook(
          entries: [
            PixivAccountEntry(
              session: session,
              lastUsed: DateTime.now(),
              searchHistory: history is List ? history.whereType<String>().take(PixivAccountEntry.searchHistoryLimit).toList() : const [],
            ),
          ],
          activeId: session.user.id,
        );
        _accounts = migrated;
        _values[accountsKey] = migrated.toJson();
        await _activeStore.write(accountsKey, migrated.toJson());
      }
      await _activeStore.write(_legacyAccountSessionKey, null);
      await _activeStore.write(_legacySearchHistoryKey, null);
    }
    if (stored[_legacyReduceTransparencyKey] == true && !_values.containsKey(_backgroundMaterialKey)) {
      _values[_backgroundMaterialKey] = BackgroundMaterial.off.name;
      await _activeStore.write(_backgroundMaterialKey, BackgroundMaterial.off.name);
    }
    final legacyLineHeight = stored[_legacyReaderLineHeightKey];
    if (legacyLineHeight is num && !_values.containsKey(_readerLineSpacingKey)) {
      final spacing = ReaderLineSpacing.nearest(legacyLineHeight.toDouble()).name;
      _values[_readerLineSpacingKey] = spacing;
      await _activeStore.write(_readerLineSpacingKey, spacing);
    }
    final legacySpeed = stored[_legacyReaderAutoScrollSpeedKey];
    if (legacySpeed is num && !_values.containsKey(_readerAutoScrollSpeedKey)) {
      final step = ReaderAutoScrollSpeed.nearest(legacySpeed.toDouble()).name;
      _values[_readerAutoScrollSpeedKey] = step;
      await _activeStore.write(_readerAutoScrollSpeedKey, step);
    }
    for (final key in _retiredKeys) {
      if (stored.containsKey(key)) await _activeStore.write(key, null);
    }
  }

  static void _write(String key, dynamic value) {
    final store = _activeStore;
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
    unawaited(store.write(key, value));
  }

  static Map<String, dynamic> _filterSettings(Map<String, dynamic> values) {
    final settings = <String, dynamic>{};
    for (final entry in values.entries) {
      if (_settingKeys.contains(entry.key) && _isValidSettingValue(entry.key, entry.value)) {
        settings[entry.key] = entry.value;
      }
    }
    return settings;
  }

  static bool _isValidSettingValue(String key, dynamic value) {
    if (value == null) {
      return true;
    }

    return switch (key) {
      accountsKey => PixivAccountBook.fromJson(value) != null,
      _themeModeKey => value is int && value >= 0 && value <= 2,
      _appearanceKey => value is Map && value['version'] == 1,
      _backgroundMaterialKey => _isEnumSettingValue(value, BackgroundMaterial.values),
      _backgroundIntensityKey => value is int && _isValidBackgroundIntensity(value),
      _localeCodeKey => value is String && supportedLocaleCodes.contains(value),
      _previewImageQualityKey => _isEnumSettingValue(value, PreviewImageQuality.values),
      _viewerImageQualityKey => _isEnumSettingValue(value, ViewerImageQuality.values),
      _downloadSavePathModeKey => _isEnumSettingValue(value, DownloadSavePathMode.values),
      _downloadCustomDirectoryKey => value is String && value.isNotEmpty,
      _maxConcurrentDownloadsKey => value is int && _isValidMaxConcurrentDownloads(value),
      _proxyEnabledKey => value is bool,
      _proxyUrlKey => value is String && normalizeProxyUrl(value) != null,
      _sidebarExpandedKey || _readerVolumeKeysKey || _readerShortcutsHintSeenKey || _recordHistoryKey => value is bool,
      _historyLimitKey => _isEnumSettingValue(value, HistoryLimit.values),
      _historyLimitsKey => value is Map && value.entries.every((entry) => entry.key is String && _isEnumSettingValue(entry.value, HistoryLimit.values)),
      _blockListKey => BlockList.fromJson(value) != null,
      _windowPlacementKey => _windowPlacementFrom(value) != null,
      _readerFontSizeKey => _inRange(value, readerFontSizeRange),
      _readerLineSpacingKey => _isEnumSettingValue(value, ReaderLineSpacing.values),
      _readerMarginsKey => _isEnumSettingValue(value, ReaderMargins.values),
      _readerThemeKey => _isEnumSettingValue(value, ReaderTheme.values),
      _readerFontKey => _isEnumSettingValue(value, ReaderFont.values),
      _readerIndentKey => value is bool,
      _readerPageModeKey => _isEnumSettingValue(value, ReaderPageMode.values),
      _readerPageAnimationKey => _isEnumSettingValue(value, ReaderPageAnimation.values),
      _readerTapZonesKey => _isEnumSettingValue(value, ReaderTapZones.values),
      _readerAutoScrollSpeedKey => _isEnumSettingValue(value, ReaderAutoScrollSpeed.values),
      _downloadEntryPositionKey => _downloadEntryPositionFrom(value) != null,
      _ => false,
    };
  }

  static T _enumSetting<T extends Enum>(String key, List<T> values, T fallback) {
    final value = _values[key];
    if (value is String) {
      for (final enumValue in values) {
        if (enumValue.name == value) {
          return enumValue;
        }
      }
    }

    return fallback;
  }

  static bool _isEnumSettingValue<T extends Enum>(Object value, List<T> values) {
    return value is String && values.any((enumValue) => enumValue.name == value);
  }

  static FrostWindowPlacement? _windowPlacementFrom(Object? value) {
    if (value is! Map) return null;
    try {
      return FrostWindowPlacement.fromMap(Map<Object?, Object?>.from(value));
    } catch (_) {
      return null;
    }
  }

  static FrostFloatingEntryPosition? _downloadEntryPositionFrom(Object? value) {
    if (value is! Map) return null;
    final edge = FrostFloatingEntryEdge.values.where((edge) => edge.name == value['edge']).firstOrNull;
    final fraction = value['fraction'];
    if (edge == null || fraction is! num || fraction < 0 || fraction > 1) return null;
    return FrostFloatingEntryPosition(edge: edge, fraction: fraction.toDouble());
  }

  static bool _inRange(Object value, ({double min, double max, double fallback}) range) => value is num && value >= range.min && value <= range.max;

  static double _rangeSetting(String key, ({double min, double max, double fallback}) range) {
    final value = _values[key];
    return value is num ? value.toDouble() : range.fallback;
  }

  static double _clampRange(double value, ({double min, double max, double fallback}) range) => value.clamp(range.min, range.max).toDouble();

  static bool _isValidBackgroundIntensity(int value) =>
      value >= minBackgroundIntensity && value <= defaultBackgroundIntensity && value % backgroundIntensityStep == 0;

  static bool _isValidMaxConcurrentDownloads(int value) {
    return value >= minConcurrentDownloads && value <= maxConcurrentDownloadsLimit;
  }

  static int _normalizeMaxConcurrentDownloads(int value) {
    return value.clamp(minConcurrentDownloads, maxConcurrentDownloadsLimit).toInt();
  }

  static AppSettingsStore get _activeStore {
    final store = _store;
    if (store == null) {
      throw StateError('AppSettings.initialize() must be called before writing settings.');
    }
    return store;
  }
}

String? normalizeProxyUrl(String value, {AppProxyProtocol defaultProtocol = AppProxyProtocol.http}) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final withScheme = trimmed.contains('://') ? trimmed : '${defaultProtocol.urlScheme}://$trimmed';
  final uri = Uri.tryParse(withScheme);
  if (uri == null || !uri.hasScheme || uri.host.trim().isEmpty) {
    return null;
  }

  final scheme = _normalizedProxyScheme(uri.scheme);
  if (scheme == null) {
    return null;
  }

  final port = _proxyPort(uri);
  if (port <= 0 || port > 65535) {
    return null;
  }

  if (uri.userInfo.isNotEmpty || !_isValidProxyHost(uri.host)) {
    return null;
  }

  if ((uri.path.isNotEmpty && uri.path != '/') || uri.query.isNotEmpty || uri.fragment.isNotEmpty) {
    return null;
  }

  return Uri(scheme: scheme, host: uri.host, port: port).toString();
}

String? normalizeProxyEndpoint({required String host, required String port, AppProxyProtocol protocol = AppProxyProtocol.http}) {
  final cleanHost = _cleanProxyHostInput(host);
  final cleanPort = port.trim();
  if (!_isValidProxyHost(cleanHost) || !_isValidProxyPort(cleanPort)) {
    return null;
  }

  final urlHost = cleanHost.contains(':') ? '[$cleanHost]' : cleanHost;
  return normalizeProxyUrl('$urlHost:$cleanPort', defaultProtocol: protocol);
}

String proxyHostFromUrl(String url) {
  final normalizedUrl = normalizeProxyUrl(url);
  if (normalizedUrl == null) {
    return '';
  }

  return Uri.parse(normalizedUrl).host;
}

String proxyPortFromUrl(String url) {
  final normalizedUrl = normalizeProxyUrl(url);
  if (normalizedUrl == null) {
    return '';
  }

  return Uri.parse(normalizedUrl).port.toString();
}

bool isValidProxyHostInput(String host) {
  return _isValidProxyHost(host);
}

bool isValidProxyPortInput(String port) {
  return _isValidProxyPort(port);
}

AppProxyProtocol proxyProtocolFromUrl(String url) {
  final normalizedUrl = normalizeProxyUrl(url);
  if (normalizedUrl == null) {
    return AppProxyProtocol.http;
  }

  final scheme = Uri.parse(normalizedUrl).scheme.toLowerCase();
  return scheme.startsWith('socks') ? AppProxyProtocol.socks : AppProxyProtocol.http;
}

String? _normalizedProxyScheme(String scheme) {
  final lower = scheme.toLowerCase();
  return switch (lower) {
    'http' || 'https' => 'http',
    'socks' || 'socks4' || 'socks5' => 'socks5',
    _ => null,
  };
}

int _proxyPort(Uri uri) {
  try {
    return uri.hasPort ? uri.port : -1;
  } on FormatException {
    return -1;
  }
}

bool _isValidProxyHost(String host) {
  final trimmed = _cleanProxyHostInput(host);
  if (trimmed.isEmpty || trimmed.contains(RegExp(r'\s'))) {
    return false;
  }

  if (trimmed.contains(':')) {
    return RegExp(r'^[0-9a-fA-F:.]+$').hasMatch(trimmed);
  }

  final labels = trimmed.split('.');
  return labels.every((label) {
    return label.isNotEmpty && label.length <= 63 && !label.startsWith('-') && !label.endsWith('-') && RegExp(r'^[A-Za-z0-9-]+$').hasMatch(label);
  });
}

bool _isValidProxyPort(String port) {
  final trimmed = port.trim();
  if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
    return false;
  }

  final value = int.tryParse(trimmed);
  return value != null && value > 0 && value <= 65535;
}

String _cleanProxyHostInput(String host) {
  final trimmed = host.trim();
  if (trimmed.length >= 2 && trimmed.startsWith('[') && trimmed.endsWith(']')) {
    return trimmed.substring(1, trimmed.length - 1);
  }

  return trimmed;
}

UserAccountResult? _legacySession(Object? value) {
  final json = _jsonMap(value);
  if (json == null) {
    return null;
  }

  try {
    return UserAccountResult.fromJson(json);
  } catch (_) {
    return null;
  }
}

Map<String, dynamic>? _jsonMap(Object? value) {
  try {
    final decoded = value is String ? json.decode(value) : json.decode(json.encode(value));
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry(key.toString(), value));
    }
  } catch (_) {
    // Invalid persisted settings should be ignored.
  }

  return null;
}
