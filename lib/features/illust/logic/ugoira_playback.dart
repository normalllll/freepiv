import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:freepiv/core/core.dart';
import 'package:freepiv/src/rust/api/download.dart';
import 'package:freepiv/src/rust/api/image_utils.dart';
import 'package:freepiv/src/rust/api/zip_utils.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';

/// Where an animation is on its way to playing, or to a GIF.
enum UgoiraPhase { idle, fetchingMetadata, downloadingZip, extractingFrames, decodingFrames, composingGif, savingGif, ready, failed }

extension UgoiraPhaseBusy on UgoiraPhase {
  bool get busy => switch (this) {
    UgoiraPhase.fetchingMetadata ||
    UgoiraPhase.downloadingZip ||
    UgoiraPhase.extractingFrames ||
    UgoiraPhase.decodingFrames ||
    UgoiraPhase.composingGif ||
    UgoiraPhase.savingGif => true,
    UgoiraPhase.idle || UgoiraPhase.ready || UgoiraPhase.failed => false,
  };
}

class _UgoiraFrames {
  const _UgoiraFrames({required this.bytes, required this.delays});

  final List<Uint8List> bytes;
  final List<int> delays;
}

/// What is already fetched for a work, so opening it again plays at once.
/// The ZIP is kept only until its frames are out of it.
class _UgoiraCache {
  UgoiraMetadataContent? metadata;
  Uint8List? zipBytes;
  _UgoiraFrames? frames;
  Uint8List? gifBytes;
  Future<UgoiraMetadataContent>? metadataFuture;
  Future<Uint8List>? zipBytesFuture;
  Future<_UgoiraFrames>? framesFuture;
  Future<Uint8List>? gifFuture;

  /// The playbacks using it; while any does, it is kept whatever it holds.
  var users = 0;

  /// When it was last opened, for keeping the most recent.
  var lastUsed = 0;

  bool get loading => metadataFuture != null || zipBytesFuture != null || framesFuture != null || gifFuture != null;

  int get bytes =>
      (zipBytes?.lengthInBytes ?? 0) + (gifBytes?.lengthInBytes ?? 0) + (frames?.bytes.fold<int>(0, (sum, frame) => sum + frame.lengthInBytes) ?? 0);
}

final _caches = <int, _UgoiraCache>{};
var _clock = 0;

/// How many bytes of animations no playback uses are kept, the most recently
/// opened first; animations in use are kept whatever they hold.
@visibleForTesting
var ugoiraIdleBudgetBytes = 48 * 1024 * 1024;

/// Drops what no playback uses beyond [ugoiraIdleBudgetBytes], the least
/// recently opened first, and works that hold nothing, such as a failed load.
void _trimCaches() {
  final idle = [
    for (final MapEntry(:key, :value) in _caches.entries)
      if (value.users == 0 && !value.loading) (id: key, cache: value),
  ]..sort((a, b) => b.cache.lastUsed.compareTo(a.cache.lastUsed));
  var kept = 0;
  for (final (:id, :cache) in idle) {
    final bytes = cache.bytes;
    if (bytes == 0 || kept + bytes > ugoiraIdleBudgetBytes) {
      _caches.remove(id);
    } else {
      kept += bytes;
    }
  }
}

/// The works whose fetched data is kept now.
@visibleForTesting
Set<int> get retainedUgoiraWorks => {..._caches.keys};

/// Puts frames (and a GIF) for [illustId] as if they had been fetched.
@visibleForTesting
void debugRetainUgoiraFrames(int illustId, List<Uint8List> frames, {Uint8List? gif}) {
  final cache = _caches.putIfAbsent(illustId, _UgoiraCache.new)
    ..frames = _UgoiraFrames(bytes: frames, delays: [for (final _ in frames) 100])
    ..gifBytes = gif
    ..lastUsed = ++_clock;
  if (cache.users == 0) _trimCaches();
}

/// Forgets every kept animation.
@visibleForTesting
void debugClearUgoiraCaches() {
  _caches.clear();
  _clock = 0;
}

/// Where an animation's parts come from: its metadata, its ZIP, the frames
/// in the ZIP and the GIF composed of them.
class UgoiraSources {
  const UgoiraSources({this.metadata = _fetchMetadata, this.zip = _downloadZip, this.unzip = _unzip, this.composeGif = _composeGifBytes});

  final Future<UgoiraMetadataContent> Function(int illustId) metadata;
  final Future<Uint8List> Function(Uri url, void Function(double? progress) onProgress) zip;
  final Future<List<Uint8List>> Function(Uint8List zip) unzip;
  final Future<Uint8List> Function(List<Uint8List> frames, List<int> delays) composeGif;
}

Future<UgoiraMetadataContent> _fetchMetadata(int illustId) async => (await pixivApi.getUgoiraMetadata(illustId: illustId)).ugoiraMetadata;

Future<Uint8List> _downloadZip(Uri url, void Function(double? progress) onProgress) async {
  Uint8List? bytes;
  await for (final event in downloadToMemory(url: url.toString(), proxy: AppSettings.proxySettings.activeUrl)) {
    switch (event) {
      case FrbDownloadBytesEvent_Progress(:final received, :final total):
        onProgress(total > 0 ? (received / total).clamp(0.0, 1.0) : null);
      case FrbDownloadBytesEvent_Done(bytes: final done):
        bytes = done;
        onProgress(1);
    }
  }
  if (bytes == null) throw const DownloadException('Download completed without data.');
  return bytes;
}

Future<List<Uint8List>> _unzip(Uint8List zip) => ZipUtils.unzipFiles(bytes: zip);

Future<Uint8List> _composeGifBytes(List<Uint8List> frames, List<int> delays) => ImageUtils.imagesToGif(images: frames, delays: delays);

/// The sources playbacks use; tests answer with their own.
@visibleForTesting
UgoiraSources ugoiraSources = const UgoiraSources();

/// Fetches an animation's metadata and frames, decodes them for playback and
/// composes its GIF: idle → metadata → ZIP →
/// frames → decoded → ready, or failed with a retry.
class UgoiraPlayback extends ChangeNotifier {
  UgoiraPlayback(this.illustId) : _cache = _caches.putIfAbsent(illustId, _UgoiraCache.new) {
    _cache
      ..users += 1
      ..lastUsed = ++_clock;
  }

  final int illustId;
  final _UgoiraCache _cache;

  UgoiraPhase _phase = UgoiraPhase.idle;
  UgoiraPhase get phase => _phase;

  double? _progress;
  double? get progress => _progress;

  List<ui.Image>? _images;

  /// The fetched frames [_images] were decoded from, kept with them so their
  /// delays stay while the work's kept frames are dropped and fetched again.
  _UgoiraFrames? _decodedFrom;

  /// The decoded frames once playing.
  List<ui.Image>? get frames => _images;
  List<int> get delays => _decodedFrom?.delays ?? _cache.frames?.delays ?? const [];

  Future<void>? _playing;
  bool _disposed = false;

  /// The download task's progress while a GIF download composes.
  void Function(double progress)? exportProgress;

  Future<void> play() async {
    if (_images != null) return;
    _playing ??= _decode();
    try {
      await _playing;
    } finally {
      _playing = null;
    }
  }

  /// Decodes the frames for playing. Closing the playback stops it before
  /// the next frame; a frame that cannot be decoded fails it and drops the
  /// fetched frames, so a retry fetches them again. Every codec, and every
  /// frame decoded by a decoding that does not finish, is released.
  Future<void> _decode() async {
    final decoded = <ui.Image>[];
    void release() {
      for (final image in decoded) {
        image.dispose();
      }
      decoded.clear();
    }

    final _UgoiraFrames frames;
    try {
      frames = await _frames();
    } catch (error) {
      failed();
      rethrow;
    }
    try {
      for (var index = 0; index < frames.bytes.length; index++) {
        if (_disposed) return release();
        _set(UgoiraPhase.decodingFrames, progress: index / frames.bytes.length);
        final codec = await ui.instantiateImageCodec(frames.bytes[index]);
        try {
          decoded.add((await codec.getNextFrame()).image);
        } finally {
          codec.dispose();
        }
      }
    } catch (error) {
      release();
      if (identical(_cache.frames, frames)) _cache.frames = null;
      failed();
      rethrow;
    }
    if (_disposed) return release();
    _images = decoded;
    _decodedFrom = frames;
    _set(UgoiraPhase.ready);
  }

  Future<_UgoiraFrames> _frames() async {
    if (_cache.frames case final frames?) return frames;
    _cache.framesFuture ??= _loadFrames().whenComplete(() {
      _cache.framesFuture = null;
      // A playback closed while this loaded left it to be trimmed now.
      _trimCaches();
    });
    return _cache.framesFuture!;
  }

  Future<_UgoiraFrames> _loadFrames() async {
    final metadata = await _metadata();
    final zip = await _zip(metadata.zipUrls.medium);
    _set(UgoiraPhase.extractingFrames);
    final List<Uint8List> bytes;
    try {
      bytes = await ugoiraSources.unzip(zip);
      if (bytes.isEmpty) throw StateError('Ugoira ZIP archive contains no image frames.');
    } catch (_) {
      // A broken archive is not kept: a retry downloads it again.
      if (identical(_cache.zipBytes, zip)) _cache.zipBytes = null;
      rethrow;
    }
    final count = math.min(bytes.length, metadata.frames.length);
    final delays = [for (var index = 0; index < count; index++) metadata.frames[index].delay];
    _cache.zipBytes = null;
    return _cache.frames = _UgoiraFrames(bytes: bytes.take(delays.length).toList(growable: false), delays: delays);
  }

  Future<UgoiraMetadataContent> _metadata() async {
    if (_cache.metadata case final metadata?) return metadata;
    _set(UgoiraPhase.fetchingMetadata);
    _cache.metadataFuture ??= ugoiraSources.metadata(illustId).then((metadata) => _cache.metadata = metadata).whenComplete(() => _cache.metadataFuture = null);
    return _cache.metadataFuture!;
  }

  Future<Uint8List> _zip(String url) async {
    if (_cache.zipBytes case final bytes?) return bytes;
    _set(UgoiraPhase.downloadingZip);
    _cache.zipBytesFuture ??= _download(Uri.parse(url)).then((bytes) => _cache.zipBytes = bytes).whenComplete(() => _cache.zipBytesFuture = null);
    return _cache.zipBytesFuture!;
  }

  Future<Uint8List> _download(Uri url) => ugoiraSources.zip(url, (progress) => _set(UgoiraPhase.downloadingZip, progress: progress));

  /// The animation as a GIF, composed once per run. With [play] the
  /// animation is decoded to play as well; a GIF made only to be saved
  /// composes it from the fetched frames alone.
  Future<Uint8List> gif({bool play = true}) async {
    if (_cache.gifBytes case final bytes?) return bytes;
    if (play && _images == null) await this.play();
    if (_cache.gifBytes case final bytes?) return bytes;
    _cache.gifFuture ??= _composeGif().whenComplete(() {
      _cache.gifFuture = null;
      _trimCaches();
    });
    return _cache.gifFuture!;
  }

  Future<Uint8List> _composeGif() async {
    final frames = await _frames();
    if (frames.bytes.isEmpty || frames.delays.isEmpty) throw StateError('Ugoira frames are not ready.');
    _set(UgoiraPhase.composingGif);
    try {
      return _cache.gifBytes = await ugoiraSources.composeGif(frames.bytes, frames.delays);
    } catch (_) {
      // Frames a GIF cannot be made from are not kept: a retry fetches them
      // again. A playback already showing them keeps its own.
      if (identical(_cache.frames, frames)) _cache.frames = null;
      throw StateError('Failed to compose GIF from ${frames.bytes.length} ugoira frames.');
    }
  }

  void saving() => _set(UgoiraPhase.savingGif);

  /// Back to playing, or to the poster, after a GIF is done.
  void exported() => _set(_images == null ? UgoiraPhase.idle : UgoiraPhase.ready);

  /// Failed before playing (offering a retry), or keeps playing.
  void failed() => _set(_images == null || _images!.isEmpty ? UgoiraPhase.failed : UgoiraPhase.ready);

  void _set(UgoiraPhase phase, {double? progress}) {
    if (progress != null) exportProgress?.call(progress);
    if (_disposed) return;
    _phase = phase;
    _progress = progress;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final image in _images ?? const <ui.Image>[]) {
      image.dispose();
    }
    _images = null;
    _decodedFrom = null;
    _cache.users -= 1;
    _trimCaches();
    super.dispose();
  }
}

/// Makes the GIF of the animation [illustId] again for a download retry,
/// through a playback of its own that is released when it is done, so a
/// retry holds nothing of the work until it is asked for.
Future<Uint8List> remakeUgoiraGif(int illustId, void Function(double progress) onProgress) async {
  final playback = UgoiraPlayback(illustId)..exportProgress = onProgress;
  try {
    return await playback.gif(play: false);
  } finally {
    playback.dispose();
  }
}
