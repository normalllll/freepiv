import 'package:freepiv/src/rust/third_party/pixiv_rs/pixivision.dart';

/// Pixivision's images are served only to requests from its own pages.
const pixivisionImageHeaders = {'Referer': 'https://www.pixivision.net/'};

/// Metadata is available before any article image bytes are fetched.
Map<String, double> pixivisionKnownImageRatios(Article article) => Map.unmodifiable({
  for (final block in article.blocks)
    for (final image in block.images)
      if ((image.width ?? 0) > 0 && (image.height ?? 0) > 0) image.url: image.width! / image.height!,
});

/// The shape a featured work's picture is given until its own is known. Most
/// works Pixivision features stand upright, so the page moves least from here.
const pixivisionWorkFallbackRatio = 0.71;

/// The shape any other picture of an article is given until its own is known.
const pixivisionImageFallbackRatio = 16 / 9;
