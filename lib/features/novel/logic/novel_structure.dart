import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/features/novel/domain/novel_image_urls.dart';
import 'package:freepiv/features/novel/domain/novel_pictures.dart';
import 'package:freepiv/features/novel/domain/novel_text.dart';
import 'package:freepiv/features/novel/domain/reader_model.dart';
import 'package:freepiv/features/novel/logic/novel_detail_logic.dart';

/// One picture of a novel, in the order of the text: an uploaded image or a
/// Pixiv work embedded in it.
class NovelPicture {
  const NovelPicture.uploaded({required this.thumbnailUrl, required this.viewerUrl, required String this.sizeKey}) : illustId = null;

  const NovelPicture.work({required this.thumbnailUrl, required int this.illustId}) : viewerUrl = null, sizeKey = null;

  /// The small picture for a strip.
  final String thumbnailUrl;

  /// The picture for the full-size viewer; null for an embedded work, which
  /// opens its own page.
  final String? viewerUrl;
  final int? illustId;

  /// The key the picture's size is remembered under, shared with the reader;
  /// null for an embedded work, which is remembered by its thumbnail.
  final String? sizeKey;

  bool get isWork => illustId != null;
}

/// What a novel's loaded text says about its shape.
class NovelStructure {
  const NovelStructure({required this.chapters, required this.pictures, required this.language, required this.totalLength});

  /// Titled chapters; 0 when the text has no chapter markers.
  final int chapters;

  /// The parsed text's length, the count the reader measures reading time by.
  final int totalLength;
  final List<NovelPicture> pictures;
  final String? language;
}

/// The shape of the novel's text; null until the text has loaded.
final novelStructureProvider = Provider.autoDispose.family<NovelStructure?, int>((ref, novelId) {
  final webview = ref.watch(novelTextProvider(novelId)).value;
  if (webview == null) return null;
  final model = ReaderModel(parseWebviewNovel(webview));
  final pictures = [
    for (final entry in novelPictureEntries(model))
      switch (entry) {
        NovelUploadedPicture(:final image) => NovelPicture.uploaded(
          thumbnailUrl: novelStripImageUrl(image)!,
          viewerUrl: novelViewerImageUrl(image)!,
          sizeKey: novelImageSizeKey(image)!,
        ),
        NovelLinkedWork(:final work) => NovelPicture.work(thumbnailUrl: novelEmbeddedWorkImageUrl(work)!, illustId: work.illustId),
      },
  ];
  return NovelStructure(
    chapters: model.blocks.whereType<NovelChapterTitle>().length,
    pictures: pictures,
    language: webview.language,
    totalLength: model.totalLength,
  );
});
