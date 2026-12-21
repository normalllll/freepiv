import 'package:freepiv/core/services/app_settings.dart' show PreviewImageQuality;
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';

String novelCoverUrl(Novel novel, WebviewNovel? webviewNovel) {
  final webviewCover = webviewNovel?.coverUrl.trim() ?? '';
  if (webviewCover.isNotEmpty) {
    return webviewCover;
  }

  final original = novel.imageUrls.original;
  if (original != null && original.isNotEmpty) {
    return original;
  }

  return novel.imageUrls.large.isNotEmpty ? novel.imageUrls.large : novel.imageUrls.medium;
}

/// The image for each `[uploadedimage:<id>]` and `[pixivimage:<id>]` marker
/// in the text, keyed by the marker's payload.
Map<String, String> novelEmbeddedImageUrls(WebviewNovel webviewNovel) => {
  for (final image in webviewNovel.images)
    if (novelViewerImageUrl(image) case final url? when _isImageUrl(url)) image.novelImageId: url,
  ...novelEmbeddedWorkUrls(webviewNovel),
};

/// Pixiv works embedded with `[pixivimage:<id>]` or `[pixivimage:<id>-<page>]`,
/// keyed like the marker.
Map<String, String> novelEmbeddedWorkUrls(WebviewNovel webviewNovel) => {
  for (final work in webviewNovel.illusts)
    if (work.imageOriginal ?? work.imageMedium case final url? when _isImageUrl(url)) work.key: url,
};

List<String> novelExtraImageUrls(Novel novel, WebviewNovel? webviewNovel) {
  if (webviewNovel == null) return const [];
  final coverUrl = novelCoverUrl(novel, webviewNovel).trim();
  final seen = <String>{coverUrl};
  final urls = <String>[];

  void addUrl(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return;
    }

    if (!_isImageUrl(trimmed) || seen.contains(trimmed)) {
      return;
    }

    seen.add(trimmed);
    urls.add(trimmed);
  }

  for (final image in webviewNovel.images) {
    addUrl(novelViewerImageUrl(image));
  }

  novelEmbeddedWorkUrls(webviewNovel).values.forEach(addUrl);

  return urls;
}

bool _isImageUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
}

/// Whether an uploaded image can be shown at all. Every choice below falls
/// back through the same four variants (240mw, 480mw, 1200x1200, original),
/// so an image that shows in one place shows, opens and is listed in all of
/// them: the text, the strip, the illustrations panel and the viewer.
bool novelImageAvailable(WebviewNovelImage image) => novelViewerImageUrl(image) != null;

/// Image inside the text, by the preview quality: medium is 480mw and large
/// 1200x1200, each falling back to the other, then to the original and the
/// small picture.
String? novelTextImageUrl(WebviewNovelImage image, PreviewImageQuality quality) {
  final urls = image.urls;
  return _firstImageUrl(switch (quality) {
    PreviewImageQuality.medium => [urls.size480Mw, urls.size1200X1200, urls.original, urls.size240Mw],
    PreviewImageQuality.large => [urls.size1200X1200, urls.size480Mw, urls.original, urls.size240Mw],
  });
}

/// What shows in an image's place until its [novelTextImageUrl] has loaded:
/// the small picture, which the strip and the illustrations panel have
/// usually fetched already.
String? novelTextPlaceholderUrl(WebviewNovelImage image) => novelStripImageUrl(image);

/// The key an uploaded picture's size is remembered under. It is one variant
/// picked the same way whatever the quality setting, so every place that
/// shows the picture, at any size, finds the one ratio.
String? novelImageSizeKey(WebviewNovelImage image) {
  final urls = image.urls;
  return _firstImageUrl([urls.size1200X1200, urls.size480Mw, urls.original, urls.size240Mw]);
}

/// Embedded Pixiv work inside the text: medium, then the original.
String? novelEmbeddedWorkImageUrl(WebviewNovelEmbeddedWork work) => _firstImageUrl([work.imageMedium, work.imageOriginal]);

/// Full-screen viewer and download: the largest there is.
String? novelViewerImageUrl(WebviewNovelImage image) {
  final urls = image.urls;
  return _firstImageUrl([urls.original, urls.size1200X1200, urls.size480Mw, urls.size240Mw]);
}

/// Detail page illustration strip and thumbnails: the smallest there is.
String? novelStripImageUrl(WebviewNovelImage image) {
  final urls = image.urls;
  return _firstImageUrl([urls.size240Mw, urls.size480Mw, urls.size1200X1200, urls.original]);
}

String? _firstImageUrl(List<String?> candidates) {
  for (final candidate in candidates) {
    final trimmed = candidate?.trim();
    if (trimmed != null && _isImageUrl(trimmed)) return trimmed;
  }
  return null;
}
