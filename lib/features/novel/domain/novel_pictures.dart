import 'package:freepiv/features/novel/domain/novel_image_urls.dart';
import 'package:freepiv/features/novel/domain/novel_text.dart';
import 'package:freepiv/features/novel/domain/reader_model.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';

/// A picture of a novel's text: an image uploaded with the novel, or a Pixiv
/// work it links to.
sealed class NovelPictureEntry {
  const NovelPictureEntry(this.block);

  /// The block where the picture first appears in the text.
  final int block;
}

final class NovelUploadedPicture extends NovelPictureEntry {
  const NovelUploadedPicture(super.block, this.image);

  final WebviewNovelImage image;
}

final class NovelLinkedWork extends NovelPictureEntry {
  const NovelLinkedWork(super.block, this.work);

  final WebviewNovelEmbeddedWork work;
}

/// The novel's pictures, the same everywhere they are listed (the detail's
/// strip, the reader's illustrations and the viewer): each once, where it
/// first appears, in the order of the text. A marker repeated later in the
/// text points to the same picture. An image or work that cannot be shown (not
/// sent with the novel, private, without a picture) is left out; the text says
/// it is unavailable in its place.
List<NovelPictureEntry> novelPictureEntries(ReaderModel model) {
  final seen = <String>{};
  return [
    for (final block in model.imageBlocks)
      ?switch (model.blocks[block]) {
        NovelUploadedImage(:final image?) when novelImageAvailable(image) && seen.add('image ${image.novelImageId}') => NovelUploadedPicture(block, image),
        NovelEmbeddedWork(:final work?) when work.visible && novelEmbeddedWorkImageUrl(work) != null && seen.add('work ${work.key}') => NovelLinkedWork(
          block,
          work,
        ),
        _ => null,
      },
  ];
}

/// The uploaded image [entries] list for the block [block] of the text: the
/// one it shows, also where it is repeated. Null for a block that is not such
/// an image.
int? novelUploadedPictureIndex(List<NovelPictureEntry> entries, ReaderModel model, int block) {
  if (model.blocks[block] case NovelUploadedImage(:final image?)) {
    final uploaded = entries.whereType<NovelUploadedPicture>().toList();
    final index = uploaded.indexWhere((entry) => entry.image.novelImageId == image.novelImageId);
    return index < 0 ? null : index;
  }
  return null;
}
