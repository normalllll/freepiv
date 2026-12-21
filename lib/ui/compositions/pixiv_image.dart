import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show Uint8List, setEquals;
import 'package:flutter/widgets.dart';
import 'package:flutter_media_cache/flutter_media_cache.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/core/media/logic.dart';
import 'package:freepiv/core/media/media_header_sizes.dart';
import 'package:freepiv/core/media/rust_media_source.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/ui/compositions/skeletons.dart';
import 'package:frost_ui/frost_ui.dart';

/// Pixiv's image hosts serve only requests coming from pixiv.net.
const pixivRefererHeaders = {'Referer': 'https://www.pixiv.net/'};

/// Answers addresses before the network does: the sample app's generated
/// pictures. Null in the app itself.
ImageProvider? Function(String url)? pixivImageOverride;

/// The image at [url] through the app's media transport, cached on disk
/// unless it is fetched for an [accountKey] (an image behind a sign-in).
/// A higher [revision] asks for it again after a failure; [keepBytes] keeps
/// the encoded file for copying and saving ([pixivImageBytes]).
/// [decodeBox] and [decodeFit] decode it no larger than it is drawn
/// ([CachedMediaImage.decodeBox]).
ImageProvider pixivImageProvider(
  WidgetRef ref,
  String url, {
  Map<String, String>? headers,
  String? accountKey,
  int revision = 0,
  bool keepBytes = false,
  Size? decodeBox,
  BoxFit decodeFit = BoxFit.contain,
}) => pixivImageProviderFor(
  ref.watch(rustMediaTransportProvider),
  url,
  headers: headers,
  accountKey: accountKey,
  revision: revision,
  keepBytes: keepBytes,
  decodeBox: decodeBox,
  decodeFit: decodeFit,
);

/// The request for the image at [url], the same one [pixivImageProvider]
/// makes: its cache key identifies the picture's bytes.
MediaRequest pixivMediaRequest(String url, {Map<String, String>? headers, String? accountKey}) =>
    MediaRequest(url: url, headers: headers ?? pixivRefererHeaders, allowDiskCache: accountKey == null, accountKey: accountKey ?? '');

/// [pixivImageProvider] through [transport], for code outside a widget's
/// build (the window's ambient backdrop). Equal arguments give an equal
/// provider, so the picture a card already decoded is reused.
ImageProvider pixivImageProviderFor(
  RustMediaTransport transport,
  String url, {
  Map<String, String>? headers,
  String? accountKey,
  int revision = 0,
  bool keepBytes = false,
  Size? decodeBox,
  BoxFit decodeFit = BoxFit.contain,
}) {
  if (pixivImageOverride?.call(url) case final image?) return image;
  return CachedMediaImage(
    RustMediaSource.through(transport, pixivMediaRequest(url, headers: headers, accountKey: accountKey)),
    store: appPictureStore,
    reloadRevision: revision,
    keepBytes: keepBytes,
    decodeBox: decodeBox,
    decodeFit: decodeFit,
  );
}

/// The encoded file of a loaded image asked for with `keepBytes`.
Uint8List? pixivImageBytes(ImageProvider image) => pixivImageBytesOverride?.call(image) ?? (image is CachedMediaImage ? image.keptBytes : null);

/// Gives the kept file of images [pixivImageOverride] supplies, for tests.
@visibleForTesting
Uint8List? Function(ImageProvider image)? pixivImageBytesOverride;

/// A Pixiv image in a Frost media frame: Frost's placeholder while it loads
/// and fades it in; a failed image offers a retry in its place. Works without
/// an address (sample data) keep the placeholder.
/// The blur of a placeholder drawn with [AppPixivImage.blurPlaceholder].
const _placeholderBlur = 8.0;

class AppPixivImage extends ConsumerStatefulWidget {
  const AppPixivImage({
    required this.url,
    this.aspectRatio,
    this.radius = FrostRadius.lg,
    this.fit = BoxFit.cover,
    this.headers,
    this.accountKey,
    this.semanticLabel,
    this.placeholderUrl,
    this.blurPlaceholder = false,
    this.decodeAtLayoutSize = false,
    this.onImageSize,
    super.key,
  });

  final String url;

  /// Null fills the parent, which then needs a finite height.
  final double? aspectRatio;
  final double radius;
  final BoxFit fit;
  final Map<String, String>? headers;

  /// The account an image behind a sign-in is fetched for; such an image is
  /// never cached on disk. Null for public images.
  final String? accountKey;
  final String? semanticLabel;

  /// A smaller picture already cached (the card's preview), shown until
  /// [url] arrives.
  final String? placeholderUrl;

  /// Draws the placeholder blurred, so a small picture stretched over the frame
  /// reads as a preview; the blur is gone once [url] is shown.
  final bool blurPlaceholder;

  /// Decodes the picture no larger than it is laid out, for a picture that
  /// comes in one size only, often far larger than the frame. Off where the
  /// same picture is shown elsewhere at another size: each size is decoded and
  /// cached apart.
  final bool decodeAtLayoutSize;

  /// Called with the picture's size in pixels: first the size its download
  /// declares in its first bytes, as soon as they arrive, then the decoded
  /// size when that differs (the decoded size is the authority). Possibly
  /// during a build when the picture is already decoded. Null changes nothing.
  final ValueChanged<Size>? onImageSize;

  @override
  ConsumerState<AppPixivImage> createState() => _AppPixivImageState();
}

class _AppPixivImageState extends ConsumerState<AppPixivImage> {
  int _revision = 0;

  /// The picture whose size is reported, and its stream while it loads.
  ImageProvider? _sized;
  ImageStream? _sizeStream;
  ImageStreamListener? _sizeListener;

  /// The size last reported, and what listens for the sizes the downloads of
  /// the picture and of its placeholder declare.
  Size? _reported;
  Set<String> _headerKeys = const {};
  final _headerOffs = <void Function()>[];

  /// Whether two sizes have the same shape: ratios within 1 %, so the rounding
  /// of a small variant never moves a frame.
  static bool _sameShape(Size a, Size b) => ((a.width / a.height) / (b.width / b.height) - 1).abs() < 0.01;

  /// Reports [size] unless it has the shape of the one reported already.
  void _report(Size size) {
    if (!mounted) return;
    final last = _reported;
    if (last != null && _sameShape(last, size)) return;
    _reported = size;
    widget.onImageSize?.call(size);
  }

  /// Follows the sizes the downloads under [keys] declare; whichever comes
  /// first is reported, the other only if its shape differs.
  void _watchHeaders(Set<String> keys) {
    if (widget.onImageSize == null || setEquals(keys, _headerKeys)) return;
    for (final off in _headerOffs) {
      off();
    }
    _headerOffs.clear();
    _headerKeys = keys;
    _reported = null;
    for (final key in keys) {
      _headerOffs.add(mediaHeaderSizes.listen(key, _report));
      if (mediaHeaderSizes.sizeOf(key) case final known?) _report(known);
    }
  }

  @override
  void dispose() {
    for (final off in _headerOffs) {
      off();
    }
    _stopSizing();
    super.dispose();
  }

  void _stopSizing() {
    if (_sizeListener case final listener?) _sizeStream?.removeListener(listener);
    _sizeStream = null;
    _sizeListener = null;
  }

  /// Reports the size of [image] once it is decoded.
  void _reportSize(ImageProvider image) {
    if (widget.onImageSize == null || image == _sized) return;
    _stopSizing();
    _sized = image;
    final stream = image.resolve(createLocalImageConfiguration(context));
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        if (identical(_sizeListener, listener)) _sizeListener = null;
        final size = Size(info.image.width.toDouble(), info.image.height.toDouble());
        info.dispose();
        _report(size);
      },
      onError: (_, _) {
        stream.removeListener(listener);
        if (identical(_sizeListener, listener)) _sizeListener = null;
      },
    );
    _sizeStream = stream;
    _sizeListener = listener;
    stream.addListener(listener);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.url.isEmpty && AppBonesScope.active(context)) return FrostMediaFrame.skeleton(aspectRatio: widget.aspectRatio, radius: widget.radius);
    if (widget.url.isEmpty) {
      return FrostMediaFrame(aspectRatio: widget.aspectRatio, radius: widget.radius, semanticLabel: widget.semanticLabel, child: const SizedBox.expand());
    }
    final transport = ref.watch(rustMediaTransportProvider);
    if (!widget.decodeAtLayoutSize) return _frame(transport, null);
    return LayoutBuilder(builder: (context, constraints) => _frame(transport, mediaDecodeBox(context, constraints, aspectRatio: widget.aspectRatio)));
  }

  Widget _frame(RustMediaTransport transport, Size? decodeBox) {
    final image = pixivImageProviderFor(
      transport,
      widget.url,
      headers: widget.headers,
      accountKey: widget.accountKey,
      revision: _revision,
      decodeBox: decodeBox,
      decodeFit: widget.fit,
    );
    _reportSize(image);
    if (widget.onImageSize != null) {
      _watchHeaders({
        for (final url in [widget.url, ?widget.placeholderUrl])
          if (url.isNotEmpty) pixivMediaRequest(url, headers: widget.headers, accountKey: widget.accountKey).cacheKey,
      });
    }
    return FrostMediaFrame(
      image: image,
      aspectRatio: widget.aspectRatio,
      radius: widget.radius,
      fit: widget.fit,
      semanticLabel: widget.semanticLabel,
      placeholderBuilder: switch (widget.placeholderUrl) {
        final placeholder? when placeholder.isNotEmpty && placeholder != widget.url => (context, _) {
          final small = Image(
            image: pixivImageProviderFor(transport, placeholder, headers: widget.headers, accountKey: widget.accountKey),
            fit: widget.fit,
            excludeFromSemantics: true,
          );
          if (!widget.blurPlaceholder) return small;
          // The blur bleeds past the frame's edge: clipped, and clamped so the edge stays solid.
          return ClipRect(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: _placeholderBlur, sigmaY: _placeholderBlur, tileMode: TileMode.clamp),
              child: small,
            ),
          );
        },
        _ => null,
      },
      errorBuilder: (context, error) => Center(
        child: FrostButton.iconOnMedia(icon: PivIcons.refreshCw, label: context.t.common.retry, onPressed: () => setState(() => _revision++)),
      ),
    );
  }
}
