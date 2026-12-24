import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/history/history_models.dart';
import 'package:freepiv/core/history/history_repository.dart';
import 'package:freepiv/core/media/image_size_store.dart';
import 'package:freepiv/dev/sample_data.dart' show sampleComments, sampleNovels;
import 'package:freepiv/dev/sample_images.dart';
import 'package:freepiv/features/novel/domain/novel_text.dart';
import 'package:freepiv/features/novel/domain/reader_model.dart';
import 'package:freepiv/features/novel/domain/reading_time.dart';
import 'package:freepiv/features/series/logic.dart';
import 'package:freepiv/features/novel/presentation/detail/widgets/novel_about.dart';
import 'package:freepiv/features/novel/presentation/detail/widgets/novel_author_novels.dart';
import 'package:freepiv/features/novel/presentation/detail/widgets/novel_series_block.dart';
import 'package:freepiv/features/novel/logic/novel_series_progress.dart';
import 'package:freepiv/features/novel/presentation/detail/widgets/novel_actions.dart';
import 'package:freepiv/features/novel/presentation/detail/widgets/novel_facts.dart';
import 'package:freepiv/features/novel/presentation/detail/widgets/novel_head.dart';
import 'package:freepiv/features/novel/presentation/detail/widgets/novel_illustrations.dart';
import 'package:freepiv/shared/widgets/original_image_viewer_page.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/ui/compositions/pixiv_image.dart';
import 'package:freepiv/features/comments/presentation/comment_thread_item.dart';
import 'package:freepiv/features/novel/logic/novel_detail_logic.dart';
import 'package:freepiv/features/novel/presentation/detail/novel_detail_page.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/error.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:freepiv/ui/compositions/page_error.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/pilot_harness.dart';

const _novel = Novel(
  id: 7,
  title: 'A novel',
  caption: 'From the details',
  restrict: 0,
  xRestrict: 0,
  isOriginal: false,
  imageUrls: ImageUrls(squareMedium: '', medium: '', large: ''),
  createDate: '',
  tags: [],
  pageCount: 2,
  textLength: 1200,
  user: User(
    id: 2,
    name: 'Author name',
    account: 'author',
    profileImageUrls: ProfileImageUrls(medium: ''),
  ),
  series: Series(),
  totalBookmarks: 12,
  isBookmarked: false,
  totalView: 30,
  visible: true,
  totalComments: 0,
  isMuted: false,
  isMypixivOnly: false,
  isXRestricted: false,
  novelAiType: 0,
);

const _text = WebviewNovel(
  id: '7',
  title: 'A novel',
  userId: '2',
  coverUrl: '',
  tags: [],
  caption: '',
  cdate: '',
  rating: NovelRating(like: 0, bookmark: 12, view: 30),
  text: 'Paragraph to read.',
  illusts: [],
  images: [],
  glossaryItems: [],
  replaceableItemIds: [],
  aiType: 0,
  isOriginal: false,
);

class _Text extends NovelText {
  _Text(this.results);

  /// What each load returns, in turn; an [Exception] fails it.
  final List<Object> results;
  int loads = 0;

  @override
  Future<WebviewNovel> build(int novelId) async => _next();

  Future<WebviewNovel> _next() async {
    final result = results[(loads++).clamp(0, results.length - 1)];
    if (result is Exception) throw result;
    return result as WebviewNovel;
  }

  @override
  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_next);
  }
}

class _Detail extends NovelDetail {
  _Detail(this.load);

  final Future<Novel> Function() load;

  @override
  FutureOr<Novel> build(NovelDetailArgs args) => load();
}

class _FailingComments extends NovelComments {
  @override
  Future<CommentPageResult> build(int novelId) async => throw StateError('offline');
}

Novel _named(String text) => Novel(
  id: 7,
  title: text,
  caption: text,
  restrict: 0,
  xRestrict: 0,
  isOriginal: false,
  imageUrls: _novel.imageUrls,
  createDate: '',
  tags: [Tag(name: text, translatedName: text)],
  pageCount: 2,
  textLength: 1200,
  user: User(
    id: 2,
    name: text,
    account: text,
    profileImageUrls: const ProfileImageUrls(medium: ''),
  ),
  series: Series(id: 1, title: text),
  totalBookmarks: 12,
  isBookmarked: false,
  totalView: 30,
  visible: true,
  totalComments: 4,
  isMuted: false,
  isMypixivOnly: false,
  isXRestricted: false,
  novelAiType: 0,
);

Future<void> _mount(
  WidgetTester tester, {
  Novel? novel,
  int? id,
  Map<Object, Override> overrides = const {},
  Size size = desktopSize,
  double textScale = 1,
  Future<void> Function(HistoryRepository history)? seedHistory,
}) => mountPilotPage(
  tester,
  NovelDetailPage(novel: novel, novelId: id),
  overrides: overrides,
  size: size,
  textScale: textScale,
  seedHistory: seedHistory,
);

FrostButton _read(WidgetTester tester) =>
    tester.widgetList<FrostButton>(find.byType(FrostButton)).firstWhere((button) => button.label == t.novel.detail.startReading);

Novel _make({
  int id = 7,
  String title = 'A novel',
  String caption = 'From the details',
  String authorName = 'Author name',
  int xRestrict = 0,
  int aiType = 0,
  bool isOriginal = false,
  int textLength = 1200,
  int pageCount = 2,
  String createDate = '',
  Series series = const Series(),
  ImageUrls? imageUrls,
  List<Tag> tags = const [],
}) => Novel(
  id: id,
  title: title,
  caption: caption,
  restrict: 0,
  xRestrict: xRestrict,
  isOriginal: isOriginal,
  imageUrls: imageUrls ?? _novel.imageUrls,
  createDate: createDate,
  tags: tags,
  pageCount: pageCount,
  textLength: textLength,
  user: User(
    id: 2,
    name: authorName,
    account: 'author',
    profileImageUrls: const ProfileImageUrls(medium: ''),
  ),
  series: series,
  totalBookmarks: 12345,
  isBookmarked: false,
  totalView: 30,
  visible: true,
  totalComments: 0,
  isMuted: false,
  isMypixivOnly: false,
  isXRestricted: false,
  novelAiType: aiType,
);

/// The text with chapters, two uploaded pictures of known proportions and one
/// embedded work, in that order.
WebviewNovel _illustrated({String? language, String cover = '', bool sharedAddress = false}) => WebviewNovel(
  id: '7',
  title: 'A novel',
  userId: '2',
  coverUrl: cover,
  tags: const [],
  caption: '',
  cdate: '',
  rating: const NovelRating(like: 0, bookmark: 12, view: 30),
  text: 'Opening\n[chapter:One]\n[uploadedimage:1]\nBody\n[pixivimage:9001]\n[chapter:Two]\n[uploadedimage:2]\nMore',
  illusts: [
    WebviewNovelEmbeddedWork(
      key: '9001',
      illustId: 9001,
      page: 1,
      visible: true,
      title: 'Lanterns',
      xRestrict: 0,
      userId: '2',
      userName: 'Author name',
      imageMedium: sampleImageUrl(3, width: 300, height: 400),
      imageOriginal: sampleImageUrl(3, width: 900, height: 1200),
    ),
  ],
  images: [
    for (final (index, (width, height)) in [(240, 135), (240, 480)].indexed)
      WebviewNovelImage(
        novelImageId: '${index + 1}',
        urls: WebviewNovelImageUrls(
          size240Mw: sampleImageUrl(10 + (sharedAddress ? 0 : index), width: width, height: sharedAddress ? 135 : height),
          size480Mw: sampleImageUrl(10 + (sharedAddress ? 0 : index), width: 480, height: (sharedAddress ? 135 : height) * 2),
          original: sampleImageUrl(10 + (sharedAddress ? 0 : index), width: 1200, height: (sharedAddress ? 135 : height) * 5),
        ),
      ),
  ],
  glossaryItems: const [],
  replaceableItemIds: const [],
  aiType: 0,
  isOriginal: false,
  language: language,
);

class _PendingText extends NovelText {
  @override
  Future<WebviewNovel> build(int novelId) => Completer<WebviewNovel>().future;
}

class _SeriesSource extends NovelSeriesSource {
  _SeriesSource({required super.seriesId, required this.pages});

  /// What each load returns, in turn; an [Exception] fails it.
  final List<Object> pages;
  int loads = 0;

  @override
  Future<NovelSeriesPageResult> fetchFirstPage() async {
    final page = pages[(loads++).clamp(0, pages.length - 1)];
    if (page is Exception) throw page;
    return page as NovelSeriesPageResult;
  }
}

class _Series extends NovelSeriesWorks {
  _Series(this.pages);

  final List<Object> pages;
  late final _SeriesSource source = _SeriesSource(seriesId: 500, pages: pages);

  @override
  NovelSeriesSource build(int seriesId) => source;
}

/// A series of [titles] (works 1000, 1001, …) as its first page, of [total]
/// works in all.
NovelSeriesPageResult _seriesPage(List<String> titles, {required int total, bool concluded = false}) {
  final works = [
    for (final (index, title) in titles.indexed)
      _make(
        id: 1000 + index,
        title: title,
        series: const Series(id: 500, title: 'The series'),
      ),
  ];
  return NovelSeriesPageResult(
    novelSeriesDetail: NovelSeriesDetail(
      id: 500,
      title: 'The series',
      caption: '',
      isOriginal: true,
      isConcluded: concluded,
      contentCount: total,
      totalCharacterCount: 0,
      displayText: '',
      novelAiType: 0,
      watchlistAdded: false,
      user: works.first.user,
    ),
    novels: works,
  );
}

Map<Object, Override> _seriesOverride(List<Object> pages) => {novelSeriesWorksProvider: novelSeriesWorksProvider.overrideWith2((_) => _Series(pages))};

NovelNavigationItem _neighbour(int id, int order, {bool viewable = true}) =>
    NovelNavigationItem(id: '$id', title: 'Work $id', contentOrder: '$order', viewable: viewable);

/// The text of a novel in the series, with its neighbours there.
WebviewNovel _inSeriesText(NovelNavigationInfo navigation) => WebviewNovel(
  id: _text.id,
  title: _text.title,
  seriesNavigation: navigation,
  userId: _text.userId,
  coverUrl: _text.coverUrl,
  tags: _text.tags,
  caption: _text.caption,
  cdate: _text.cdate,
  rating: _text.rating,
  text: _text.text,
  illusts: _text.illusts,
  images: _text.images,
  glossaryItems: _text.glossaryItems,
  replaceableItemIds: _text.replaceableItemIds,
  aiType: _text.aiType,
  isOriginal: _text.isOriginal,
);

/// A novel of the series 500 with a title made from its id.
Novel _inSeries(int id) => _make(
  id: id,
  title: 'Work $id',
  series: const Series(id: 500, title: 'The series'),
);

/// The two lines of facts: what reading takes, then date and reception.
List<String> _facts(WidgetTester tester) => [
  for (final text in tester.widgetList<FrostText>(find.descendant(of: find.byType(NovelFacts), matching: find.byType(FrostText)))) text.data!,
];

Finder _titleText(String title) => find.descendant(of: find.byType(NovelTitleBlock), matching: find.text(title));

/// Sections that load on their own, each held until its completer completes.
class _GatedText extends NovelText {
  _GatedText(this.result);

  final Future<WebviewNovel> result;

  @override
  Future<WebviewNovel> build(int novelId) => result;
}

class _GatedSeriesSource extends NovelSeriesSource {
  _GatedSeriesSource(this.page) : super(seriesId: 500);

  final Future<NovelSeriesPageResult> page;

  @override
  Future<NovelSeriesPageResult> fetchFirstPage() => page;
}

class _GatedSeries extends NovelSeriesWorks {
  _GatedSeries(this.page);

  final Future<NovelSeriesPageResult> page;

  @override
  NovelSeriesSource build(int seriesId) => _GatedSeriesSource(page);
}

class _GatedComments extends NovelComments {
  _GatedComments(this.page);

  final Future<CommentPageResult> page;

  @override
  Future<CommentPageResult> build(int novelId) => page;
}

class _GatedUserWorks extends NovelUserWorks {
  _GatedUserWorks(this.page);

  final Future<NovelPageResult> page;

  @override
  Future<NovelPageResult> build(int userId) => page;
}

class _GatedRelatedSource extends NovelRelatedListSource {
  _GatedRelatedSource(this.page, {required super.novelId});

  final Future<NovelPageResult> page;

  @override
  Future<NovelPageResult> loadFirstPage() => page;

  @override
  Future<NovelPageResult> loadNextPage(String nextUrl) async => const NovelPageResult(novels: [], rankingNovels: []);
}

class _GatedRelated extends NovelRelatedWorks {
  _GatedRelated(this.page);

  final Future<NovelPageResult> page;

  @override
  NovelRelatedListSource build(int novelId) {
    final source = _GatedRelatedSource(page, novelId: novelId);
    ref.onDispose(source.dispose);
    return source;
  }
}

/// What each section loads, with the one named [gated] held until [release].
class _Sections {
  _Sections({this.gated, this.cover = ''}) {
    if (gated != null) _gate = Completer<void>();
  }

  final String? gated;

  /// The cover address the text brings, when it differs from the novel's own.
  final String cover;
  Completer<void>? _gate;

  Future<T> _load<T>(String name, T value) => gated == name ? _gate!.future.then((_) => value) : Future.value(value);

  void release() => _gate?.complete();

  Map<Object, Override> overrides() {
    final works = [for (var i = 0; i < 9; i++) 'Work ${1000 + i}'];
    final seriesPage = _seriesPage(works, total: 9);
    final comments = CommentPageResult(comments: sampleComments(count: 4));
    final userWorks = NovelPageResult(novels: sampleNovels(count: 5), rankingNovels: const []);
    final related = NovelPageResult(novels: sampleNovels(count: 6), rankingNovels: const []);
    return {
      novelTextProvider: novelTextProvider.overrideWith2((_) => _GatedText(_load('text', _illustrated(cover: cover)))),
      novelSeriesWorksProvider: novelSeriesWorksProvider.overrideWith2((_) => _GatedSeries(_load('series', seriesPage))),
      novelCommentsProvider: novelCommentsProvider.overrideWith2((_) => _GatedComments(_load('comments', comments))),
      novelUserWorksProvider: novelUserWorksProvider.overrideWith2((_) => _GatedUserWorks(_load('author', userWorks))),
      novelRelatedWorksProvider: novelRelatedWorksProvider.overrideWith2((_) => _GatedRelated(_load('related', related))),
      novelBatchReadingProgressProvider: novelBatchReadingProgressProvider.overrideWith(
        (ref, batch) => _load<Map<int, ReadingProgress>>('progress', {
          for (final id in batch.ids.take(3)) id: ReadingProgress(offset: 400, totalLength: 1000, updatedAt: DateTime.utc(2026, 11, 1)),
        }),
      ),
    };
  }
}

/// Where each section of the page is, by name, top to bottom.
Map<String, Rect> _sections(WidgetTester tester) {
  Rect? rect(Finder finder) => finder.evaluate().isEmpty ? null : tester.getRect(finder.first);
  Rect? union(List<Finder> finders) {
    final rects = [for (final f in finders) ?rect(f)];
    return rects.isEmpty ? null : rects.reduce((a, b) => a.expandToInclude(b));
  }

  final all = <String, Rect?>{
    'head': union([find.byType(NovelCover), find.byType(NovelTitleBlock)]),
    'controls': union([find.byType(NovelReadButton), find.byType(NovelSecondaryActions)]),
    'about': rect(find.byType(NovelAbout)),
    'facts': rect(find.byType(NovelFacts)),
    'series': rect(find.byType(NovelSeriesBlock)),
    'illustrations': rect(find.byType(NovelIllustrations)),
    'comments': rect(find.byType(AppCommentsPreview)),
    'author': rect(find.byType(NovelAuthorNovels)),
    'relatedHeader': rect(find.widgetWithText(FrostSectionHeader, t.novelDetail.related)),
  };
  final present = all.entries.where((entry) => entry.value != null).toList()..sort((a, b) => a.value!.top.compareTo(b.value!.top));
  return {for (final entry in present) entry.key: entry.value!};
}

void main() {
  testWidgets('the reading button offers the start of the text, or continuing from where the account stopped', (tester) async {
    await _mount(tester, novel: _novel);
    expect(_read(tester).label, t.novel.detail.startReading);
    expect(find.text(t.novel.detail.continueReading(percent: 38)), findsNothing);

    await _mount(
      tester,
      novel: _novel,
      seedHistory: (history) =>
          history.saveReadingProgress('1000', _novel.id, ReadingProgress(offset: 3800, totalLength: 10000, updatedAt: DateTime.utc(2026, 11, 1))),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settlePilot(tester);
    final labels = tester.widgetList<FrostButton>(find.byType(FrostButton)).map((button) => button.label);
    expect(labels, contains(t.novel.detail.continueReading(percent: 38)));
    expect(labels, isNot(contains(t.novel.detail.startReading)));
  });

  testWidgets('More under the author\'s other novels opens the author on their novels', (tester) async {
    await _mount(tester, novel: _novel);
    final more = find.descendant(of: find.byType(NovelAuthorNovels), matching: find.text(t.home.seeMore));
    await tester.scrollUntilVisible(more, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(more);
    await settlePilot(tester);
    expect(openedLocations, [AppLocations.user(_novel.user.id, tab: AppUserTab.novel)]);
    expect(openedLocations.single, endsWith('?tab=novel'));
  });

  testWidgets('a failed text leaves the details on the page, with reading off and a retry', (tester) async {
    final text = _Text([Exception('text unavailable'), _text]);
    await _mount(tester, novel: _novel, overrides: {novelTextProvider: novelTextProvider.overrideWith2((_) => text)});
    expect(find.text('A novel'), findsWidgets, reason: 'the details show without the text');
    expect(find.text(t.novelText.loadFailed), findsOneWidget);
    expect(_read(tester).onPressed, isNull);

    await tester.tap(find.text(t.common.retry).first);
    await settlePilot(tester);
    expect(text.loads, 2);
    expect(find.text(t.novelText.loadFailed), findsNothing);
    expect(_read(tester).onPressed, isNotNull);
  });

  testWidgets('loading: a novel known only by its id shows the head at its size', (tester) async {
    final never = Completer<Novel>();
    await _mount(tester, id: 7, overrides: {novelDetailProvider: novelDetailProvider.overrideWith2((_) => _Detail(() => never.future))});
    expect(find.byType(FrostMediaCard), findsOneWidget);
    expect(find.text('A novel'), findsNothing);
  });

  testWidgets('error: a failed load offers a retry; a missing novel says so', (tester) async {
    await _mount(tester, id: 7, overrides: {novelDetailProvider: novelDetailProvider.overrideWith2((_) => _Detail(() async => throw StateError('offline')))});
    expect(find.byType(FrostErrorContent), findsOneWidget);
    await _mount(
      tester,
      id: 8,
      overrides: {
        novelDetailProvider: novelDetailProvider.overrideWith2(
          (_) => _Detail(() async => throw const PixivError(kind: PixivErrorKind.httpStatus, status: 404, message: 'gone')),
        ),
      },
    );
    expect(find.byType(AppPageError), findsOneWidget);
    expect(find.text(t.novelDetail.missing), findsOneWidget);
  });

  testWidgets('partial failure: comments that fail retry in place while the rest shows', (tester) async {
    await _mount(tester, novel: _novel, overrides: {novelCommentsProvider: novelCommentsProvider.overrideWith2((_) => _FailingComments())});
    await tester.scrollUntilVisible(find.byType(AppCommentsPreview), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text(t.illust.comments.failed), findsOneWidget);
    expect(_read(tester).onPressed, isNotNull);
  });

  testWidgets('a long title does not push the reading button away, at double text size on a phone', (tester) async {
    await _mount(tester, novel: _named(longText), size: phoneSize, textScale: 2);
    expect(find.text(t.novel.detail.startReading), findsOneWidget, reason: 'the bar keeps the button in view');
    expectNoLayoutErrors(tester);
  });

  testWidgets('the read button waits for the text, and shows a progress bar only once the account has read', (tester) async {
    await _mount(tester, novel: _novel, overrides: {novelTextProvider: novelTextProvider.overrideWith2((_) => _PendingText())});
    expect(_read(tester).onPressed, isNull, reason: 'off while the text loads');
    expect(find.byType(FrostProgressBar), findsNothing);

    await _mount(
      tester,
      novel: _novel,
      seedHistory: (history) =>
          history.saveReadingProgress('1000', _novel.id, ReadingProgress(offset: 3800, totalLength: 10000, updatedAt: DateTime.utc(2026, 11, 1))),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settlePilot(tester);
    final bar = tester.widget<FrostProgressBar>(find.byType(FrostProgressBar));
    expect(bar.value, closeTo(0.38, 0.001));
  });

  testWidgets('wide: the cover and read button form a column beside the title, facts, caption and illustrations', (tester) async {
    await _mount(
      tester,
      novel: _novel,
      size: const Size(1400, 900),
      overrides: {
        novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([_illustrated()])),
      },
    );
    final cover = tester.getTopLeft(find.byType(NovelCover));
    final title = tester.getTopLeft(_titleText('A novel'));
    expect(tester.getSize(find.byType(NovelCover)).width, 300);
    expect(title.dx, greaterThan(cover.dx + 300), reason: 'the title is in the right column');
    expect(tester.getTopLeft(find.byType(NovelReadButton)).dx, cover.dx);
    expect(tester.getTopLeft(find.byType(NovelSecondaryActions)).dx, cover.dx);
    expect(tester.getTopLeft(find.byType(NovelFacts)).dx, title.dx, reason: 'the facts are in the right column');
    expect(tester.getTopLeft(find.byType(NovelFacts)).dy, greaterThan(tester.getBottomLeft(_titleText('A novel')).dy));
    expect(tester.getTopLeft(find.byType(NovelIllustrations)).dx, title.dx, reason: 'the strip is in the right column');
    expect(find.byType(NovelBottomActionBar), findsNothing);
    expectNoLayoutErrors(tester);
  });

  testWidgets('at 1147 wide the read button is as wide as its progress bar, and the length reads on one line beside the cover', (tester) async {
    await _mount(
      tester,
      novel: _novel,
      size: const Size(1147, 717),
      seedHistory: (history) =>
          history.saveReadingProgress('1000', _novel.id, ReadingProgress(offset: 3800, totalLength: 10000, updatedAt: DateTime.utc(2026, 11, 1))),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await settlePilot(tester);
    final button = tester.getRect(find.descendant(of: find.byType(NovelReadButton), matching: find.byType(FrostButton)));
    final bar = tester.getRect(find.byType(FrostProgressBar));
    expect(button.left, bar.left);
    expect(button.width, bar.width);
    final cover = tester.getRect(find.byType(NovelCover));
    final facts = tester.getRect(find.byType(NovelFacts));
    expect(facts.left, greaterThan(cover.right), reason: 'the facts sit beside the cover, with room for their lines');
    for (final paragraph in tester.renderObjectList<RenderParagraph>(find.descendant(of: find.byType(NovelFacts), matching: find.byType(RichText)))) {
      expect(
        paragraph.size.height,
        closeTo(paragraph.getMaxIntrinsicHeight(double.infinity), 0.5),
        reason: 'each fact on one line: ${paragraph.text.toPlainText()}',
      );
    }
    expectNoLayoutErrors(tester);
  });

  testWidgets('narrow: one column, the facts after the caption', (tester) async {
    await _mount(
      tester,
      novel: _novel,
      size: const Size(900, 800),
      overrides: {
        novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([_illustrated()])),
      },
    );
    final cover = tester.getTopLeft(find.byType(NovelCover));
    expect(tester.getSize(find.byType(NovelCover)).width, 160);
    expect(_titleText('A novel'), findsOneWidget);
    expect(tester.getTopLeft(_titleText('A novel')).dx, greaterThan(cover.dx + 160), reason: 'cover and title side by side from 600');
    for (final finder in [find.byType(NovelAbout), find.byType(NovelFacts), find.byType(NovelIllustrations)]) {
      expect(tester.getTopLeft(finder).dx, cover.dx, reason: 'one column');
    }
    expect(
      tester.getTopLeft(find.byType(NovelReadButton)).dx,
      tester.getTopLeft(_titleText('A novel')).dx,
      reason: 'the controls are under the title, beside the cover',
    );
    expect(tester.getBottomLeft(find.byType(NovelReadButton)).dy, lessThanOrEqualTo(tester.getBottomLeft(find.byType(NovelCover)).dy + 0.01));
    expect(tester.getTopLeft(find.byType(NovelFacts)).dy, lessThan(tester.getTopLeft(find.byType(NovelAbout)).dy));
    expect(tester.getTopLeft(find.byType(NovelIllustrations)).dy, greaterThan(tester.getTopLeft(find.byType(NovelAbout)).dy));
    expectNoLayoutErrors(tester);
  });

  testWidgets('narrow: the read button and the bookmark row share one row; wide stacks them', (tester) async {
    await _mount(tester, novel: _novel, size: const Size(900, 800));
    final read = find.byType(NovelReadButton), more = find.byType(NovelSecondaryActions);
    expect(tester.getCenter(read).dy, closeTo(tester.getCenter(more).dy, 24), reason: 'one row');
    expect(tester.getTopLeft(more).dx, greaterThan(tester.getTopRight(read).dx - 1));
    expectNoLayoutErrors(tester);

    await _mount(tester, novel: _novel, size: const Size(1400, 900));
    expect(
      tester.getTopLeft(find.byType(NovelSecondaryActions)).dy,
      greaterThan(tester.getBottomLeft(find.byType(NovelReadButton)).dy - 1),
      reason: 'stacked in the left column',
    );
  });

  testWidgets('phone: the read button is in a bar at the bottom and the in-page buttons are gone', (tester) async {
    await _mount(tester, novel: _novel, size: phoneSize);
    final bar = find.byType(NovelBottomActionBar);
    expect(bar, findsOneWidget);
    expect(tester.getBottomLeft(bar).dy, phoneSize.height);
    expect(find.descendant(of: bar, matching: find.byType(NovelReadButton)), findsOneWidget);
    expect(find.byType(NovelReadButton), findsOneWidget, reason: 'the page keeps none of its own');
    expect(find.byType(NovelSecondaryActions), findsNothing);
    expect(find.text(t.novel.detail.startReading), findsOneWidget);
    expect(tester.getTopLeft(_titleText('A novel')).dx, greaterThan(tester.getTopRight(find.byType(NovelCover)).dx), reason: 'the title beside the cover');
    expectNoLayoutErrors(tester);
  });

  testWidgets('phone: the title goes under the cover once large text leaves it too little room beside it', (tester) async {
    await _mount(tester, novel: _novel, size: phoneSize, textScale: 2);
    expect(tester.getTopLeft(_titleText('A novel')).dy, greaterThan(tester.getBottomLeft(find.byType(NovelCover)).dy));
    expectNoLayoutErrors(tester);
  });

  testWidgets('badges mark AI and original works, and a plain one carries none', (tester) async {
    final labels = [t.artworkCard.ai, t.novelDetail.original];
    Future<List<String>> shown(Novel novel) async {
      await _mount(
        tester,
        novel: novel,
        overrides: {
          novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([_text])),
        },
      );
      return [
        for (final label in labels)
          if (find.widgetWithText(FrostBadge, label).evaluate().isNotEmpty) label,
      ];
    }

    expect(await shown(_make()), isEmpty);
    expect(await shown(_make(aiType: 2)), [t.artworkCard.ai]);
    expect(await shown(_make(isOriginal: true)), [t.novelDetail.original]);
    expect(await shown(_make(xRestrict: 1, aiType: 2, isOriginal: true)), [t.artworkCard.ai, t.novelDetail.original]);
    expect(find.text('A novel'), findsWidgets, reason: 'nothing is hidden behind a mark');
  });

  for (final (xRestrict, label) in [(1, 'R-18'), (2, 'R-18G')]) {
    testWidgets('$label shows once, as the work\'s tag', (tester) async {
      await _mount(
        tester,
        novel: _make(
          xRestrict: xRestrict,
          tags: [Tag(name: label)],
        ),
        overrides: {
          novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([_text])),
        },
      );
      expect(find.widgetWithText(FrostBadge, label), findsNothing);
      expect(find.text('#$label'), findsOneWidget);
    });
  }

  testWidgets('facts: length, reading time, chapters and sections on one line, date and reception on the next', (tester) async {
    final n = t.novelDetail;
    final reception = '${n.bookmarks(count: '12,345')} · ${n.views(count: '30')}';
    Future<List<String>> facts(Novel novel, NovelText Function() text) async {
      await _mount(tester, novel: novel, overrides: {novelTextProvider: novelTextProvider.overrideWith2((_) => text())});
      return _facts(tester);
    }

    final characters = t.novel.detail.totalChars(count: '12,000');
    final loaded = ReaderModel(parseWebviewNovel(_illustrated(language: 'ja'))).totalLength;
    expect(loaded, lessThan(12000));
    expect(await facts(_make(textLength: 12000, pageCount: 3, createDate: '2026-11-01T12:00:00+09:00'), () => _Text([_illustrated(language: 'ja')])), [
      '$characters · ${n.readingTime(minutes: readingMinutes(loaded, language: 'ja'))} · ${n.chapterCount(count: 2)} · ${n.sectionCount(count: 3)}',
      '${n.factPublished} 2026-11-01 · $reception',
    ], reason: 'the loaded text is counted, at the Japanese 500 a minute');
    final plain = readingMinutes(ReaderModel(parseWebviewNovel(_text)).totalLength);
    expect(await facts(_make(textLength: 12000), () => _Text([_text])), [
      '$characters · ${n.readingTime(minutes: plain)} · ${n.sectionCount(count: 2)}',
      reception,
    ], reason: 'no language reads as Chinese, 400 a minute; no chapter markers, no date');
    expect(await facts(_make(textLength: 12000, pageCount: 1), () => _Text([Exception('offline')])), [
      '$characters · ${n.readingTime(minutes: readingMinutes(12000))} · ${n.sectionCount(count: 1)}',
      reception,
    ], reason: 'a text that failed leaves out only the chapters; a single section is counted too');
    expect((await facts(_make(textLength: 240000), _PendingText.new)).first, contains(n.readingTimeWholeHours(hours: 10)));
    expect((await facts(_make(textLength: 270000), _PendingText.new)).first, contains(n.readingTimeHours(hours: 11, minutes: 15)));
  });

  for (final size in [phoneSize, desktopSize]) {
    testWidgets('a long caption is cut short and opens in full, with a link that works, at ${size.width}', (tester) async {
      final caption = [for (var line = 1; line <= 20; line++) 'Line $line of the caption', '<a href="pixiv://illusts/42">illust/42</a>'].join('<br />');
      await _mount(
        tester,
        novel: _make(caption: caption),
        size: size,
        overrides: {novelTextProvider: novelTextProvider.overrideWith2((_) => _PendingText())},
      );
      final text = find.byType(FrostExpandableText);
      final link = find.descendant(of: text, matching: find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.link == true));
      final closed = tester.getSize(text).height;
      expect(link, findsNothing);
      Future<void> tapInView(Finder finder) async {
        // Clear of the bars over the page's ends.
        await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
        await tester.pump();
        await tester.tap(finder);
      }

      await tapInView(find.descendant(of: text, matching: find.text(t.frost.expandText)));
      await settlePilot(tester);
      expect(tester.getSize(text).height, greaterThan(closed * 2.5), reason: 'all of its lines');
      expectNoLayoutErrors(tester);

      openedLocations.clear();
      await tapInView(link);
      await settlePilot(tester);
      expect(openedLocations, [AppLocations.illust(42)]);
    });
  }

  for (final (size, textScale) in [(phoneSize, 1.0), (phoneSize, 2.0), (desktopSize, 1.0)]) {
    testWidgets('the button opens the reader of this novel, new and in progress, at ${size.width} and text size $textScale', (tester) async {
      final novel = _make(id: 4321, title: 'Another novel');
      for (final progress in [null, ReadingProgress(offset: 3800, totalLength: 10000, updatedAt: DateTime.utc(2026, 11, 1))]) {
        await _mount(
          tester,
          novel: novel,
          size: size,
          textScale: textScale,
          seedHistory: progress == null ? null : (history) => history.saveReadingProgress('1000', novel.id, progress),
          overrides: {
            novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([_text])),
          },
        );
        final button = find.widgetWithText(FrostButton, progress == null ? t.novel.detail.startReading : t.novel.detail.continueReading(percent: 38));
        openedLocations.clear();
        await tester.tap(button);
        await settlePilot(tester);
        expect(openedLocations, [AppLocations.novelReader(4321)]);
      }
    });
  }

  group('the series block', () {
    List<String> titles(int count) => [for (var index = 0; index < count; index++) 'Work ${1000 + index}'];

    List<FrostListRow> rows(WidgetTester tester) => tester.widgetList<FrostListRow>(find.byType(FrostListRow)).toList();

    FrostListRow header(WidgetTester tester) => rows(tester).firstWhere((row) => row.title == 'The series');

    List<FrostListRow> works(WidgetTester tester) => rows(tester).where((row) => row.title.startsWith('Work ')).toList();

    testWidgets('centres on the novel, marks it, and says which part of how many it is', (tester) async {
      await _mount(tester, novel: _inSeries(1004), overrides: _seriesOverride([_seriesPage(titles(9), total: 9)]));
      expect([for (final row in works(tester)) row.title], ['Work 1002', 'Work 1003', 'Work 1004', 'Work 1005', 'Work 1006']);
      expect(
        [
          for (final row in works(tester))
            if (row.selected) row.title,
        ],
        ['Work 1004'],
      );
      expect(header(tester).subtitle?.text, '${t.novelDetail.partOf(part: 5, total: 9)} · ${t.series.ongoing}');
      expect(find.text(t.novelDetail.allParts(count: 9)), findsOneWidget);
    });

    testWidgets('keeps five rows at either end of the series, and says it is completed', (tester) async {
      await _mount(tester, novel: _inSeries(1000), overrides: _seriesOverride([_seriesPage(titles(9), total: 9, concluded: true)]));
      expect([for (final row in works(tester)) row.title], titles(5));
      expect(header(tester).subtitle?.text, '${t.novelDetail.partOf(part: 1, total: 9)} · ${t.series.concluded}');
      await _mount(tester, novel: _inSeries(1008), overrides: _seriesOverride([_seriesPage(titles(9), total: 9)]));
      expect([for (final row in works(tester)) row.title], titles(9).sublist(4));
    });

    Map<Object, Override> further({NovelNavigationItem? previous, NovelNavigationItem? next}) => {
      ..._seriesOverride([_seriesPage(titles(10), total: 40)]),
      novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([_inSeriesText(NovelNavigationInfo(prevNovel: previous, nextNovel: next))])),
    };

    testWidgets('a novel beyond the first page stands between the neighbours its own page names, each with its number', (tester) async {
      await _mount(
        tester,
        novel: _inSeries(5000),
        overrides: further(previous: _neighbour(4999, 30), next: _neighbour(5001, 32)),
      );
      expect([for (final row in works(tester)) row.title], ['Work 1000', 'Work 4999', 'Work 5000', 'Work 5001']);
      final gap = tester.getTopLeft(find.byKey(const ValueKey('series-gap'))).dy;
      expect(gap, greaterThan(tester.getTopLeft(find.text('Work 1000')).dy), reason: 'the parts left out show as left out');
      expect(gap, lessThan(tester.getTopLeft(find.text('Work 4999')).dy));
      expect(
        [
          for (final row in works(tester))
            if (row.selected) row.title,
        ],
        ['Work 5000'],
      );
      for (final number in ['30', '31', '32']) {
        expect(find.descendant(of: find.byType(NovelSeriesBlock), matching: find.text(number)), findsOneWidget);
      }
      expect(header(tester).subtitle?.text, startsWith(t.novelDetail.partOf(part: 31, total: 40)));
      await Scrollable.ensureVisible(tester.element(find.text('Work 5001')), alignment: .5);
      await tester.pump();
      await tester.tap(find.text('Work 5001'));
      await settlePilot(tester);
      expect(openedLocations.last, AppLocations.novel(5001));
    });

    testWidgets('the last part has only the one before it, and a neighbour that cannot be read is not opened', (tester) async {
      await _mount(
        tester,
        novel: _inSeries(5000),
        overrides: further(previous: _neighbour(4999, 39, viewable: false)),
      );
      expect([for (final row in works(tester)) row.title], ['Work 1000', 'Work 1001', 'Work 4999', 'Work 5000']);
      await Scrollable.ensureVisible(tester.element(find.text('Work 4999')), alignment: .5);
      await tester.pump();
      await tester.tap(find.text('Work 4999'), warnIfMissed: false);
      await settlePilot(tester);
      expect(openedLocations, isEmpty);
      expect(works(tester)[2].subtitle?.text, t.novel.reader.seriesNextUnavailable);
      expect(header(tester).subtitle?.text, startsWith(t.novelDetail.partOf(part: 40, total: 40)));
    });

    testWidgets('a novel beyond the first page whose neighbours are unknown follows the first parts without a number', (tester) async {
      await _mount(tester, novel: _inSeries(5000), overrides: further());
      expect([for (final row in works(tester)) row.title], [...titles(3), 'Work 5000']);
      expect(find.byKey(const ValueKey('series-gap')), findsOneWidget);
      expect(find.descendant(of: find.byType(NovelSeriesBlock), matching: find.text('–')), findsOneWidget);
      expect(header(tester).subtitle?.text, startsWith(t.series.episodes(count: 40)));
      expect(header(tester).subtitle?.text, isNot(contains(t.novelDetail.partOf(part: 1, total: 40))));
      expect(find.text(t.novelDetail.allParts(count: 40)), findsOneWidget);
    });

    testWidgets('neighbours that do not settle the number leave it out', (tester) async {
      for (final (previous, next) in [
        // A gap, hidden or renumbered parts, and numbers that contradict each
        // other or the count of the series.
        (_neighbour(4999, 30), _neighbour(5001, 33)),
        (_neighbour(4999, 30), _neighbour(5001, 31)),
        (_neighbour(4999, 32), _neighbour(5001, 30)),
        (_neighbour(4999, 40), _neighbour(5001, 42)),
        (_neighbour(4999, 30), null),
        (null, _neighbour(5001, 1)),
        (null, _neighbour(5001, 32)),
      ]) {
        await _mount(
          tester,
          novel: _inSeries(5000),
          overrides: further(previous: previous, next: next),
        );
        expect(works(tester), hasLength(NovelSeriesBlock.rows - 1));
        expect(
          find.descendant(of: find.byType(NovelSeriesBlock), matching: find.text('–')),
          findsOneWidget,
          reason: '$previous $next',
        );
        expect(header(tester).subtitle?.text, startsWith(t.series.episodes(count: 40)));
      }
    });

    testWidgets('a novel beyond the first page takes little less than the room its bones held', (tester) async {
      await _mount(tester, novel: _inSeries(5000), overrides: {...further(), novelTextProvider: novelTextProvider.overrideWith2((_) => _PendingText())});
      final bones = tester.getSize(find.byType(NovelSeriesBlock)).height;
      for (final (previous, next) in [(_neighbour(4999, 30), _neighbour(5001, 32)), (_neighbour(4999, 39), null), (null, null)]) {
        await _mount(
          tester,
          novel: _inSeries(5000),
          overrides: further(previous: previous, next: next),
        );
        // Only the row for the parts between is lower than its bone.
        expect(bones - tester.getSize(find.byType(NovelSeriesBlock)).height, inInclusiveRange(0, 60));
      }
    });

    testWidgets('rows the account has started carry a progress bar, and a tap opens the novel', (tester) async {
      await _mount(
        tester,
        novel: _inSeries(1004),
        overrides: _seriesOverride([_seriesPage(titles(9), total: 9)]),
        seedHistory: (history) =>
            history.saveReadingProgress('1000', 1003, ReadingProgress(offset: 500, totalLength: 1000, updatedAt: DateTime.utc(2026, 11, 1))),
      );
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await settlePilot(tester);
      // Every row has room for its bar; only the started one shows it.
      final shown = find.descendant(of: find.byWidgetPredicate((widget) => widget is Opacity && widget.opacity == 1), matching: find.byType(FrostProgressBar));
      expect(tester.widget<FrostProgressBar>(shown).value, 0.5);
      await tester.tap(find.text('Work 1003'));
      await settlePilot(tester);
      expect(openedLocations.last, AppLocations.novel(1003));
    });

    testWidgets('a series that fails to load offers a retry in place', (tester) async {
      await _mount(tester, novel: _inSeries(1004), overrides: _seriesOverride([Exception('offline'), _seriesPage(titles(9), total: 9)]));
      expect(find.text(t.novelDetail.seriesFailed), findsOneWidget);
      expect(works(tester), isEmpty);
      expect(find.text(t.novelText.loadFailed), findsNothing, reason: 'the rest of the page is unaffected');
      await tester.tap(find.text(t.common.retry));
      await settlePilot(tester);
      expect(find.text(t.novelDetail.seriesFailed), findsNothing);
      expect(works(tester), hasLength(5));
    });
  });

  group('the illustrations strip', () {
    final text = _illustrated();
    final uploaded = text.images.map((image) => image.urls.size240Mw!).toList();
    final workUrl = text.illusts.single.imageMedium!;

    Future<void> mountStrip(WidgetTester tester, {Size size = desktopSize}) {
      final sizes = MemoryImageSizeStore();
      unawaited(sizes.record(uploaded[0], const Size(240, 135)));
      unawaited(sizes.record(uploaded[1], const Size(240, 480)));
      return _mount(
        tester,
        novel: _novel,
        size: size,
        overrides: {
          novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([text])),
          imageSizeStoreProvider: imageSizeStoreProvider.overrideWithValue(sizes),
        },
      );
    }

    Finder tiles() => find.descendant(of: find.byType(NovelIllustrations), matching: find.byType(FrostMediaCard));

    testWidgets('shows the small pictures, each at its own proportions, with the total', (tester) async {
      await mountStrip(tester);
      expect(find.text(t.novel.reader.illustrationsCount(count: 3)), findsOneWidget);
      final urls = tester
          .widgetList<AppPixivImage>(find.descendant(of: find.byType(NovelIllustrations), matching: find.byType(AppPixivImage)))
          .map((image) => image.url);
      expect(urls, [uploaded[0], workUrl, uploaded[1]], reason: 'the 240-wide pictures and the work\'s medium one, never the originals');
      final sizes = [for (var index = 0; index < 3; index++) tester.getSize(tiles().at(index))];
      expect(sizes.map((size) => size.height), everyElement(120));
      expect(sizes[0].width, closeTo(120 * 240 / 135, 0.5));
      expect(sizes[1].width, closeTo(120 * 3 / 4, 0.5));
      expect(sizes[2].width, closeTo(60, 0.5));
    });

    testWidgets('is smaller on a phone', (tester) async {
      await mountStrip(tester, size: phoneSize);
      expect(tester.getSize(tiles().first).height, 96);
    });

    testWidgets('an uploaded picture opens the viewer on all of them, a work opens its page', (tester) async {
      await mountStrip(tester);
      await tester.tap(tiles().at(2));
      await settlePilot(tester);
      expect(openedLocations.last, AppRoute.originalImageViewer.path);
      final viewer = openedExtras.last as OriginalImageViewerArgs;
      expect(viewer.pages.map((page) => page.url), text.images.map((image) => image.urls.original));
      expect(viewer.initialIndex, 1);

      await mountStrip(tester);
      await tester.tap(tiles().at(1));
      await settlePilot(tester);
      expect(openedLocations.last, AppLocations.illust(9001));
    });

    testWidgets('a linked work is marked as one, and two uploads that share an address each open at their own place', (tester) async {
      final shared = _illustrated(sharedAddress: true);
      await _mount(
        tester,
        novel: _novel,
        overrides: {
          novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([shared])),
        },
      );
      expect(tiles(), findsNWidgets(3));
      expect(
        find.descendant(of: tiles().at(1), matching: find.byWidgetPredicate((widget) => widget is FrostBadge && widget.label == t.novel.reader.linkedWork)),
        findsOneWidget,
        reason: 'the work shows it is a link to a work',
      );
      expect(
        find.descendant(of: find.byType(NovelIllustrations), matching: find.byType(FrostBadge)),
        findsOneWidget,
        reason: 'the uploaded images carry no mark',
      );
      expect(tester.widget<FrostMediaCard>(tiles().at(1)).semanticLabel, t.novel.reader.linkedWorkAt(number: 2));
      expect(tester.widget<FrostMediaCard>(tiles().at(2)).semanticLabel, t.novel.reader.illustrationAt(number: 3));

      await tester.tap(tiles().at(2));
      await settlePilot(tester);
      final viewer = openedExtras.last as OriginalImageViewerArgs;
      expect(viewer.pages, hasLength(2));
      expect(viewer.pages[0].url, viewer.pages[1].url, reason: 'one address for both');
      expect(viewer.initialIndex, 1, reason: 'the second upload, though its address is the first one\'s');
    });

    testWidgets('a novel without pictures has no strip', (tester) async {
      await _mount(
        tester,
        novel: _novel,
        overrides: {
          novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([_text])),
        },
      );
      expect(find.byType(NovelIllustrations), findsNothing, reason: 'left out of the head, which would space it like a shown block');
      expect(tiles(), findsNothing);
      expect(find.textContaining(t.novel.reader.illustrations), findsNothing);
    });
  });

  test('the novel strings exist in all four languages', () => expectLocalesComplete(['novelDetail', 'novel', 'novelText']));
  group('sections loading', () {
    for (final width in [390.0, 750.0]) {
      for (final name in ['text', 'series', 'progress', 'comments', 'author', 'related']) {
        testWidgets('nothing moves when "$name" has loaded, at $width', (tester) async {
          final sections = _Sections(gated: name);
          await _mount(tester, novel: _inSeries(1002), size: Size(width, 7000), overrides: sections.overrides());
          await tester.pump(const Duration(seconds: 1));
          final before = _sections(tester);
          sections.release();
          await tester.pump();
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
          await tester.pump(const Duration(seconds: 1));
          final after = _sections(tester);

          // The section that loaded; the text fills the sections of its own.
          final filled = switch (name) {
            'text' => 'about',
            'series' || 'progress' => 'series',
            'comments' => 'comments',
            'author' => 'author',
            _ => 'relatedHeader',
          };
          final names = before.keys.where((key) => key != 'controls' || width >= 600).toList();
          // The strip of pictures appears below the series block; its presence is not known before the text.
          final textSections = const {'illustrations'};
          for (final key in names) {
            if (!after.containsKey(key)) continue;
            final isAbove = names.indexOf(key) < names.indexOf(filled);
            if (isAbove && !(name == 'text' && textSections.contains(key))) {
              expect(after[key]!.top, closeTo(before[key]!.top, 0.01), reason: '$key lies above "$filled": it does not move');
            }
          }
          if (name == 'text') {
            // The rows the text adds to the facts are there as bones before it: the facts
            // keep their height, and the series block and what lies above it do not move.
            expect(after['facts']!.height, closeTo(before['facts']!.height, 0.01), reason: 'the facts keep their height');
            expect(after['series']!.top, closeTo(before['series']!.top, 0.01), reason: 'the series block does not move');
            return;
          }
          // Below it, nothing moves unless the loaded section ended up smaller.
          final grown = after[filled]!.bottom - before[filled]!.bottom;
          expect(grown, lessThanOrEqualTo(0.01), reason: '"$filled" does not grow when its content arrives');
          for (final key in names.skip(names.indexOf(filled) + 1)) {
            if (!after.containsKey(key)) continue;
            expect(after[key]!.top - before[key]!.top, closeTo(grown, 0.01), reason: '$key lies below "$filled" and moves only by what it shrank');
          }
        });
      }
    }
  });

  group('cover', () {
    for (final width in [390.0, 750.0]) {
      for (final (w, h) in [(180, 500), (400, 400), (707, 500), (800, 450)]) {
        testWidgets('a ${w}x$h picture changes neither the head nor what lies below it, at $width', (tester) async {
          final novel = _make(
            id: 1002,
            title: 'Work 1002',
            series: const Series(id: 500, title: 'The series'),
            imageUrls: ImageUrls(squareMedium: '', medium: '', large: sampleImageUrl(5, width: 300, height: 400)),
          );
          final sections = _Sections(
            gated: 'text',
            cover: sampleImageUrl(6, width: w, height: h),
          );
          await _mount(tester, novel: novel, size: Size(width, 7000), overrides: sections.overrides());
          final frames = <Rect>[tester.getRect(find.byType(NovelCover))];
          final heads = <double>[_sections(tester)['head']!.height];
          await tester.pump(const Duration(seconds: 1));
          final before = _sections(tester);
          heads.add(before['head']!.height);
          sections.release();
          await tester.pump();
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
          await tester.pump(const Duration(seconds: 1));
          final after = _sections(tester);
          heads.add(after['head']!.height);
          frames.add(tester.getRect(find.byType(NovelCover)));

          expect(frames.last.height, closeTo(frames.last.width * 1.414, 0.01), reason: 'the frame has a fixed proportion');
          for (final head in heads) {
            expect(head, closeTo(heads.first, 0.01), reason: 'the head keeps its height');
          }
          expect(after['about']!.top, closeTo(before['about']!.top, 0.01), reason: 'the about text does not move');
        });
      }
    }

    testWidgets('the picture is drawn whole in its frame', (tester) async {
      await _mount(tester, novel: _inSeries(1002), overrides: _Sections().overrides());
      await tester.pump(const Duration(seconds: 1));
      final image = tester.widget<AppPixivImage>(find.descendant(of: find.byType(NovelCover), matching: find.byType(AppPixivImage)));
      expect(image.fit, BoxFit.contain);
    });
  });

  group('facts', () {
    for (final width in [390.0, 750.0]) {
      for (final (name, text) in [('chapters and pictures', _illustrated()), ('neither', _text)]) {
        testWidgets('keep their height when the text loads, a novel with $name, at $width', (tester) async {
          final done = Completer<WebviewNovel>();
          await _mount(
            tester,
            novel: _make(textLength: ReaderModel(parseWebviewNovel(text)).totalLength, pageCount: 3),
            size: Size(width, 3000),
            // The test font is about twice as wide as the app's: this keeps a value that fits on one line in the app on one line here.
            textScale: 0.55,
            overrides: {novelTextProvider: novelTextProvider.overrideWith2((_) => _GatedText(done.future))},
          );
          await tester.pump(const Duration(seconds: 1));
          final loading = tester.getSize(find.byType(NovelFacts)).height;
          done.complete(text);
          await tester.pump();
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
          await tester.pump(const Duration(seconds: 1));
          expect(tester.getSize(find.byType(NovelFacts)).height, closeTo(loading, 0.01), reason: 'the same height before and after');
        });
      }
    }
  });

  group('skeleton', () {
    for (final width in [390.0, 750.0, 1200.0]) {
      testWidgets('has the head where the loaded page has it, at $width', (tester) async {
        final detail = Completer<Novel>();
        final overrides = {..._Sections().overrides(), novelDetailProvider: novelDetailProvider.overrideWith2((_) => _Detail(() => detail.future))};
        await _mount(tester, id: 1002, size: Size(width, 3000), overrides: overrides);
        await tester.pump(const Duration(seconds: 1));

        Finder controls() => find.byType(NovelReadButton).evaluate().isNotEmpty ? find.byType(NovelReadButton) : find.byType(NovelBottomActionBar);
        ({Rect cover, double title, double controls}) head() => (
          cover: tester.getRect(find.byType(NovelCover)),
          title: tester.getTopLeft(find.byType(NovelTitleBlock)).dy,
          controls: tester.getTopLeft(controls().first).dy,
        );

        final skeleton = head();
        detail.complete(_inSeries(1002));
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(seconds: 1));
        final loaded = head();

        expect(skeleton.cover, loaded.cover, reason: 'the cover keeps its place and size');
        expect(skeleton.title, closeTo(loaded.title, 0.01), reason: 'the title block keeps its top');
        expect(skeleton.controls, closeTo(loaded.controls, 0.01), reason: 'the controls keep their top');
      });
    }
  });

  group('head', () {
    Rect rect(WidgetTester tester, Type type) => tester.getRect(find.byType(type).first);

    for (final width in [390.0, 750.0, 1200.0]) {
      testWidgets('leaves no blank below it: the next section follows at the section gap, at $width', (tester) async {
        await _mount(tester, novel: _inSeries(1002), size: Size(width, 3000), overrides: _Sections().overrides());
        await tester.pump(const Duration(seconds: 1));
        final cover = rect(tester, NovelCover), title = rect(tester, NovelTitleBlock), facts = rect(tester, NovelFacts);
        // A phone has the controls in its bottom bar.
        final controls = width < 600 ? null : rect(tester, NovelReadButton);
        if (width >= 960) {
          expect(facts.top - title.bottom, FrostGap.section, reason: 'two columns: the facts under the title');
        } else {
          final head = [cover, title, ?controls].reduce((a, b) => a.expandToInclude(b));
          expect(facts.top - head.bottom, FrostGap.section, reason: 'one column: the facts under the head');
          if (width >= 600) {
            expect(controls!.bottom, closeTo(cover.bottom, 0.01), reason: 'the controls fill the space beside the cover');
          }
        }
      });
    }

    for (final width in [390.0, 750.0, 1200.0]) {
      testWidgets('the header shows the title once the title block has scrolled under it, at $width', (tester) async {
        await _mount(tester, novel: _inSeries(1002), size: Size(width, 700), overrides: _Sections().overrides());
        await tester.pump(const Duration(seconds: 1));
        final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
        final header = MediaQuery.paddingOf(tester.element(find.byType(NovelTitleBlock))).top;
        final bottom = tester.getRect(find.byType(NovelTitleBlock)).bottom + position.pixels;
        Finder inHeader() => find.descendant(of: find.byType(FrostPageHeader), matching: find.text('Work 1002'));

        expect(inHeader(), findsNothing);
        position.jumpTo(bottom - header - 1);
        await tester.pump(const Duration(milliseconds: 400));
        expect(inHeader(), findsNothing, reason: 'one pixel of the title block is still below the header');
        position.jumpTo(bottom - header + 0.01);
        await tester.pump(const Duration(milliseconds: 400));
        expect(inHeader(), findsOneWidget, reason: 'the title block is under the header');
      });
    }
  });

  group('gaps between sections', () {
    for (final width in [390.0, 750.0]) {
      testWidgets('are single, at $width', (tester) async {
        await _mount(tester, novel: _inSeries(1002), size: Size(width, 7000), overrides: _Sections().overrides());
        await tester.pump(const Duration(seconds: 1));
        final sections = _sections(tester);
        final names = sections.keys.toList();
        expect(names, containsAll(['head', 'facts', 'about', 'series', 'illustrations', 'comments', 'author', 'relatedHeader']));
        _expectSingleGaps(sections);
      });

      testWidgets('are single with no caption, tags or pictures, at $width', (tester) async {
        await _mount(
          tester,
          novel: _make(caption: ''),
          size: Size(width, 7000),
          overrides: {
            ..._Sections().overrides(),
            novelTextProvider: novelTextProvider.overrideWith2((_) => _Text([_text])),
          },
        );
        await tester.pump(const Duration(seconds: 1));
        final sections = _sections(tester);
        expect(sections.keys, isNot(contains('about')));
        expect(sections.keys, isNot(contains('illustrations')));
        expect(sections.keys, containsAll(['head', 'facts', 'comments']));
        _expectSingleGaps(sections);
      });
    }
  });
}

void _expectSingleGaps(Map<String, Rect> sections) {
  final names = sections.keys.toList();
  for (var i = 0; i + 1 < names.length; i++) {
    // On a phone the controls are in the bottom bar, not between sections.
    if (names[i] == 'controls' || names[i + 1] == 'controls') continue;
    final gap = sections[names[i + 1]]!.top - sections[names[i]]!.bottom;
    expect(gap, closeTo(FrostGap.section, 1e-6), reason: '${names[i]} to ${names[i + 1]}');
  }
}
