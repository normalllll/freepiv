import 'dart:async';

import 'article_images.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:freepiv/core/services/app_settings_providers.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixivision.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Provider;
import 'package:frost_data/frost_data.dart';

part 'logic.g.dart';

String pixivisionLanguagePath(AppLocale locale) => switch (locale) {
  AppLocale.zhCn => 'zh',
  AppLocale.zhHantTw => 'zh-tw',
  AppLocale.jaJp => 'ja',
  AppLocale.enUs => 'en',
};

@riverpod
Future<PixivisionApi> pixivisionApi(Ref ref, String language) => PixivisionApi.newInstance(
  config: PixivisionConfig(
    language: switch (language) {
      'zh' => Language.simplifiedChinese,
      'zh-tw' => Language.traditionalChinese,
      'ja' => Language.japanese,
      'ko' => Language.korean,
      'th' => Language.thai,
      'ms' => Language.malay,
      _ => Language.english,
    },
    proxy: ref.watch(proxySettingsProvider).activeUrl,
    acceptInvalidCerts: false,
  ),
);

/// The first page of a listing, and when it was fetched.
class PixivisionListing {
  const PixivisionListing(this.page, {required this.fetchedAt});
  final ArticlePage page;
  final DateTime fetchedAt;
}

/// How long the first page of a listing serves everything that shows it.
const pixivisionListingFreshFor = Duration(minutes: 10);

/// A failed page says so and waits for the reader to retry.
Duration? pixivisionRetry(int retryCount, Object error) => null;

enum PixivisionSection { articles, ranking, recommended, tags }

@Riverpod(keepAlive: true)
class PixivisionBrowseSelection extends _$PixivisionBrowseSelection {
  @override
  ({String? url, PixivisionSection section}) build() => (url: null, section: PixivisionSection.articles);
  void select({required String? url, required PixivisionSection section}) => state = (url: url, section: section);
}

/// The first page of the listing at [url]: its articles and title, and what
/// Pixivision puts on every page of a language, the categories, the monthly
/// ranking and the recommendations. One fetch serves all of these.
@Riverpod(retry: pixivisionRetry)
Future<PixivisionListing> pixivisionBrowse(Ref ref, String url) async {
  final retention = ref.keepAlive();
  Timer? expiry;
  ref.onCancel(() => expiry = Timer(pixivisionListingFreshFor, retention.close));
  ref.onResume(() => expiry?.cancel());
  ref.onDispose(() => expiry?.cancel());
  final page = await ref.watch(pixivisionPageLoaderProvider)(url);
  return PixivisionListing(page, fetchedAt: DateTime.now());
}

class PixivisionDocument {
  const PixivisionDocument({required this.article, required this.imageRatios});
  final Article article;
  final Map<String, double> imageRatios;
}

@Riverpod(retry: pixivisionRetry)
Future<PixivisionDocument> pixivisionArticle(Ref ref, String url) async {
  final api = await ref.watch(pixivisionApiProvider(Uri.parse(url).pathSegments.first).future);
  final article = await api.getArticleByUrl(url: url);
  return PixivisionDocument(article: article, imageRatios: pixivisionKnownImageRatios(article));
}

@Riverpod(retry: pixivisionRetry)
Future<TagDirectory> pixivisionTags(Ref ref, String language) async => (await ref.watch(pixivisionApiProvider(language).future)).getTagDirectory();

/// Fetches one listing page of Pixivision by its address; sample data answers
/// its own.
final pixivisionPageLoaderProvider = Provider<Future<ArticlePage> Function(String url)>(
  (ref) =>
      (url) async => (await ref.read(pixivisionApiProvider(Uri.parse(url).pathSegments.first).future)).getNextArticlePage(url: url),
);

/// The articles one section of a listing shows: the latest (or a category's,
/// or a search's) page by page from the next link; the monthly ranking and
/// the recommendations in one go. An article another page already brought is
/// not shown twice. The first page is the one the listing already has;
/// loading it again, to refresh or to retry, always asks Pixivision.
class PixivisionArticleListSource extends FrostCursorListSource<ArticleSummary, ArticlePage> {
  PixivisionArticleListSource({required this.url, required this.section, required this.first, required this.load});

  final String url;
  final PixivisionSection section;
  final Future<ArticlePage> Function({required bool fresh}) first;
  final Future<ArticlePage> Function(String url) load;
  bool _asked = false;
  final _seen = <int>{};
  final _visited = <String>{};

  @override
  Future<ArticlePage> loadFirstPage() {
    _seen.clear();
    _visited
      ..clear()
      ..add(url);
    final fresh = _asked;
    _asked = true;
    return first(fresh: fresh);
  }

  @override
  Future<ArticlePage> loadNextPage(String nextUrl) {
    _visited.add(nextUrl);
    return load(nextUrl);
  }

  /// Only the latest pages on; a link back to a page already read ends it.
  @override
  String? nextUrlFromPage(ArticlePage page) => switch (page.nextUrl) {
    final next? when section == PixivisionSection.articles && !_visited.contains(next) => next,
    _ => null,
  };

  @override
  List<ArticleSummary> itemsFromPage(ArticlePage page) => [
    for (final article in switch (section) {
      PixivisionSection.ranking => page.monthlyRanking,
      PixivisionSection.recommended => page.recommended,
      _ => page.articles,
    })
      if (_seen.add(article.id)) article,
  ];
}

/// The list of [PixivisionArticleListSource] for a listing address and section.
final pixivisionArticlesProvider = Provider.autoDispose.family<PixivisionArticleListSource, (String, PixivisionSection)>((ref, key) {
  final listing = pixivisionBrowseProvider(key.$1);
  Future<ArticlePage> first({required bool fresh}) async {
    if (fresh) ref.invalidate(listing);
    final known = await ref.read(listing.future);
    if (DateTime.now().difference(known.fetchedAt) < pixivisionListingFreshFor) return known.page;
    ref.invalidate(listing);
    return (await ref.read(listing.future)).page;
  }

  final source = PixivisionArticleListSource(url: key.$1, section: key.$2, first: first, load: ref.watch(pixivisionPageLoaderProvider));
  ref.onDispose(source.dispose);
  return source;
});
