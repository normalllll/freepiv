import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/services/app_settings.dart' show PreviewImageQuality;
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/novel/domain/novel_image_urls.dart';
import 'package:freepiv/features/novel/domain/novel_pictures.dart';
import 'package:freepiv/features/novel/domain/novel_text.dart';
import 'package:freepiv/features/novel/domain/reader_model.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';

void main() {
  _availabilityTests();
  test('the sample novel lists its five uploaded images and its visible work, once each, in the order of the text', () {
    final model = ReaderModel(parseWebviewNovel(sampleNovelText(70000)));
    final entries = novelPictureEntries(model);
    expect(
      [
        for (final entry in entries)
          switch (entry) {
            NovelUploadedPicture(:final image) => 'image ${image.novelImageId}',
            NovelLinkedWork(:final work) => 'work ${work.key}',
          },
      ],
      ['image 1', 'work 9001', 'image 2', 'image 3', 'image 4', 'image 5'],
    );
    expect(model.imageBlocks.length, greaterThan(entries.length), reason: 'the private work is left out');
  });

  test('a repeated image opens at the one picture it shows; a block that is no image opens nothing', () {
    final model = ReaderModel(parseWebviewNovel(sampleNovelText(70000)));
    final entries = novelPictureEntries(model);
    final first = entries.whereType<NovelUploadedPicture>().first;
    expect(novelUploadedPictureIndex(entries, model, first.block), 0);
    final work = entries.whereType<NovelLinkedWork>().single;
    expect(novelUploadedPictureIndex(entries, model, work.block), isNull);
  });
}

WebviewNovelImage _image(String id, {String? s240, String? s480, String? s1200, String? original}) => WebviewNovelImage(
  novelImageId: id,
  urls: WebviewNovelImageUrls(size240Mw: s240, size480Mw: s480, size1200X1200: s1200, original: original),
);

ReaderModel _model(String text, List<WebviewNovelImage> images) => ReaderModel(
  parseWebviewNovel(
    WebviewNovel(
      id: '1',
      title: 'Novel',
      userId: '2',
      coverUrl: '',
      tags: const [],
      caption: '',
      cdate: '',
      rating: const NovelRating(like: 0, bookmark: 0, view: 0),
      text: text,
      illusts: const [],
      images: images,
      glossaryItems: const [],
      replaceableItemIds: const [],
      aiType: 0,
      isOriginal: false,
    ),
  ),
);

void _availabilityTests() {
  const s240 = 'https://i.pximg.net/c/240x480/a.jpg';
  const s480 = 'https://i.pximg.net/c/480x960/a.jpg';
  const s1200 = 'https://i.pximg.net/c/1200x1200/a.jpg';
  const original = 'https://i.pximg.net/novel-original/a.jpg';

  group('an uploaded image with only some sizes', () {
    final cases = {
      'only the original': _image('1', original: original),
      'only 1200x1200': _image('1', s1200: s1200),
      'only 480mw': _image('1', s480: s480),
      'only 240mw': _image('1', s240: s240),
      '240mw and 480mw': _image('1', s240: s240, s480: s480),
    };
    for (final MapEntry(key: name, value: image) in cases.entries) {
      test('$name: listed, shown in the text, in the strip and in the viewer, with one size key', () {
        final model = _model('Before\n[uploadedimage:1]\nAfter', [image]);
        final entries = novelPictureEntries(model);
        expect(entries, hasLength(1));
        final block = entries.single.block;
        expect(novelUploadedPictureIndex(entries, model, block), 0, reason: 'a tap in the text opens it');
        expect(novelStripImageUrl(image), isNotNull);
        expect(novelTextImageUrl(image, PreviewImageQuality.medium), isNotNull);
        expect(novelTextImageUrl(image, PreviewImageQuality.large), isNotNull);
        expect(novelViewerImageUrl(image), isNotNull);
        expect(novelImageSizeKey(image), isNotNull);
      });
    }

    test('the viewer opens the largest there is, so 240mw and 480mw open as sharp as the text shows them', () {
      final image = cases['240mw and 480mw']!;
      expect(novelViewerImageUrl(image), s480);
      expect(novelTextImageUrl(image, PreviewImageQuality.medium), s480);
      expect(novelViewerImageUrl(cases['only 240mw']!), s240);
      expect(novelStripImageUrl(cases['only the original']!), original);
    });
  });

  test('a marker without its image, or an image without an address, is not listed; a repeated one is listed once', () {
    final model = _model('[uploadedimage:1]\nA\n[uploadedimage:2]\nB\n[uploadedimage:3]\nC\n[uploadedimage:1]', [
      _image('1', s480: s480),
      _image('2', s240: 'not a url'),
    ]);
    final entries = novelPictureEntries(model);
    expect([for (final entry in entries.cast<NovelUploadedPicture>()) entry.image.novelImageId], ['1']);
    final blocks = model.imageBlocks;
    expect(novelUploadedPictureIndex(entries, model, blocks.first), 0);
    expect(novelUploadedPictureIndex(entries, model, blocks.last), 0, reason: 'the repeat opens the same picture');
    expect(novelUploadedPictureIndex(entries, model, blocks[1]), isNull);
    expect(novelUploadedPictureIndex(entries, model, blocks[2]), isNull);
  });

  test('two uploads that share an address are two pictures', () {
    final model = _model('[uploadedimage:1]\nA\n[uploadedimage:2]', [_image('1', s480: s480), _image('2', s480: s480)]);
    final entries = novelPictureEntries(model);
    expect(entries, hasLength(2));
    expect(novelUploadedPictureIndex(entries, model, model.imageBlocks.last), 1);
  });
}
