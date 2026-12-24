import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/features/pixivision/article_images.dart';
import 'package:freepiv/features/pixivision/article_page.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixivision.dart';

const home = 'https://www.pixivision.net/en/';

ArticleBlock block({
  BlockKind kind = BlockKind.paragraph,
  String text = '',
  String html = '',
  List<ArticleImage> images = const [],
  List<ArticleLink> links = const [],
}) => ArticleBlock(kind: kind, html: html, text: text, images: images, links: links, works: const [], embeds: const []);

Article article({String? thumbnail, String? description, List<ArticleBlock> blocks = const []}) => Article(
  id: 1,
  url: '${home}a/1',
  language: Language.english,
  title: 'Article title',
  description: description,
  thumbnail: thumbnail,
  publishDate: '2026-09-20',
  tags: const [],
  translations: const [],
  blocks: blocks,
  related: const [],
  monthlyRanking: const [],
  recommended: const [],
);

void main() {
  test('header only hides content represented by matching body blocks', () {
    final repeated = article(
      thumbnail: 'https://example.test/cover.jpg?size=small',
      description: 'Opening  sentence',
      blocks: [
        block(
          kind: BlockKind.image,
          images: const [ArticleImage(url: 'https://example.test/cover.jpg?size=large', alt: '', width: 800, height: 1200)],
        ),
        block(text: 'Opening sentence'),
      ],
    );
    expect(pixivisionBlockHasContent(repeated.blocks.first, headBanner: repeated.thumbnail), isFalse);
    expect(pixivisionHeaderDescription(repeated), isNull);
    expect(pixivisionKnownImageRatios(repeated)['https://example.test/cover.jpg?size=large'], closeTo(2 / 3, .001));

    final distinct = article(
      thumbnail: 'https://example.test/cover.jpg',
      description: 'Opening sentence',
      blocks: [
        block(text: 'A different paragraph'),
        block(
          kind: BlockKind.image,
          images: const [ArticleImage(url: 'https://example.test/other.jpg', alt: '')],
        ),
      ],
    );
    expect(pixivisionBlockHasContent(distinct.blocks.last, headBanner: distinct.thumbnail), isTrue);
    expect(pixivisionHeaderDescription(distinct), 'Opening sentence');
    expect(pixivisionKnownImageRatios(distinct), isEmpty);
  });

  test('a description cut off with an ellipsis is the paragraph that starts with it', () {
    final truncated = article(
      description: 'A character with crossed arms  might be a sign of…',
      blocks: [block(text: 'A character with crossed arms might be a sign of confidence or deep thought.')],
    );
    expect(pixivisionHeaderDescription(truncated), isNull);
    final other = article(
      description: 'A different opening...',
      blocks: [block(text: 'A character with crossed arms might be a sign.')],
    );
    expect(pixivisionHeaderDescription(other), 'A different opening...');
  });

  test('a description is the paragraph that starts with it however the lines break', () {
    final joined = article(
      description: 'What is that… that… thing?If you are not a fan of illustrations that make you utter the abo...',
      blocks: [block(text: 'What is that… that… thing?\nIf you are not a fan of illustrations that make you utter the above, now is your chance.')],
    );
    expect(pixivisionHeaderDescription(joined), isNull);
  });

  test('link-only article cards remain in the body', () {
    expect(
      pixivisionBlockHasContent(
        block(
          kind: BlockKind.articleCard,
          links: const [ArticleLink(title: 'Related article', url: '${home}a/2')],
        ),
      ),
      isTrue,
    );
  });
}
