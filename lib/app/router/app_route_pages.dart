import 'package:freepiv/ui/compositions/page_error.dart';
import 'package:freepiv/features/user_detail/logic/user_detail_logic.dart';
import 'package:freepiv/features/search/logic/search_logic.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:flutter/widgets.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:freepiv/features/about/presentation/about_page.dart';
import 'package:freepiv/features/comments/logic/work_comments_source.dart';
import 'package:freepiv/features/comments/presentation/work_comments_page.dart';
import 'package:freepiv/features/downloads/presentation/downloads_page.dart';
import 'package:freepiv/features/home/presentation/home_page.dart';
import 'package:freepiv/features/illust/presentation/illust_detail_page.dart';
import 'package:freepiv/features/illust/presentation/illust_related_page.dart';
import 'package:freepiv/features/login/presentation/login_page.dart';
import 'package:freepiv/features/history/history_page.dart';
import 'package:freepiv/features/me/presentation/following_page.dart';
import 'package:freepiv/features/me/presentation/me_page.dart';
import 'package:freepiv/features/me/presentation/account_edit_pages.dart';
import 'package:freepiv/features/series/series_page.dart';
import 'package:freepiv/features/series/watchlist_page.dart';
import 'package:freepiv/features/newest/presentation/page/newest_page.dart';
import 'package:freepiv/features/novel/presentation/detail/novel_detail_page.dart';
import 'package:freepiv/features/novel/presentation/reader/novel_reader_page.dart';
import 'package:freepiv/features/ranking/presentation/ranking_page.dart';
import 'package:freepiv/features/search/presentation/search_illust_result_page.dart';
import 'package:freepiv/features/search/presentation/search_novel_result_page.dart';
import 'package:freepiv/features/discover/page.dart';
import 'package:freepiv/features/discover/discover_sections.dart';
import 'package:freepiv/features/search/presentation/search_user_result_page.dart';
import 'package:freepiv/features/settings/presentation/settings_page.dart';
import 'package:freepiv/features/user_detail/presentation/user_detail_page.dart';
import 'package:freepiv/features/user_detail/presentation/user_related_page.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/shared/widgets/original_image_viewer_page.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:go_router/go_router.dart';

Page<void> loginPage(BuildContext context, GoRouterState state) {
  return const NoTransitionPage(child: LoginPage());
}

/// The sign-in page of another account, pushed over the current one: Back
/// cancels.
Page<void> accountsAddPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(key: state.pageKey, child: const LoginPage(addsAccount: true));
}

Page<void> homePage(BuildContext context, GoRouterState state) {
  return const NoTransitionPage(child: HomePage());
}

Page<void> newestPage(BuildContext context, GoRouterState state) {
  return const NoTransitionPage(child: NewestPage());
}

/// The ranking route (`?type=&mode=`): the ranking of one kind, starting on [mode] when it
/// names one of that kind's modes.
Page<void> rankingPage(BuildContext context, GoRouterState state) {
  final query = state.uri.queryParameters;
  final kind = AppRankingKind.values.where((kind) => kind.name == query[AppRouteQuery.type]).firstOrNull ?? AppRankingKind.illust;
  return FrostDetailPage(
    key: state.pageKey,
    child: _RankingRoute(kind: kind, mode: query[AppRouteQuery.mode]),
  );
}

/// The location an old per-kind ranking path now lives at, with its mode.
String? legacyRankingRedirect(BuildContext context, GoRouterState state) {
  final mode = state.uri.queryParameters[AppRouteQuery.mode];
  return switch (AppRoute.match(state.uri.path)) {
    AppRoute.legacyRankingIllust => AppLocations.ranking(kind: AppRankingKind.illust, mode: mode),
    AppRoute.legacyRankingManga => AppLocations.ranking(kind: AppRankingKind.manga, mode: mode),
    AppRoute.legacyRankingNovel => AppLocations.ranking(kind: AppRankingKind.novel, mode: mode),
    _ => null,
  };
}

/// One ranking page, on the route's mode when it names one of its kind's
/// modes. The mode belongs to this page: nothing shared changes on the way in.
class _RankingRoute extends StatelessWidget {
  const _RankingRoute({required this.kind, required this.mode});

  final AppRankingKind kind;
  final String? mode;

  @override
  Widget build(BuildContext context) => RankingPage(kind: kind, mode: mode);
}

/// The discover page, pushed above the destination it was opened from.
Page<void> discoverPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(
    key: state.pageKey,
    child: DiscoverPage(
      focusSearch: state.uri.queryParameters[AppRouteQuery.focus] == AppRouteQuery.on,
      section: DiscoverSection.values.where((section) => section.name == state.uri.queryParameters[AppRouteQuery.section]).firstOrNull,
    ),
  );
}

/// The tag search route (`?q=&type=`): works carrying exactly the tag.
Page<void> tagSearchPage(BuildContext context, GoRouterState state) {
  final query = state.uri.queryParameters;
  final tag = query[AppRouteQuery.query] ?? '';
  final novel = query[AppRouteQuery.type] == AppSearchKind.novel.name;
  const exactTag = SearchFilterState(target: SearchTarget.exactMatchForTags, novelTarget: SearchNovelTarget.exactMatchForTags);
  return FrostDetailPage(
    key: state.pageKey,
    child: novel
        ? SearchNovelResultPage(
            keyword: tag,
            initialFilters: const SearchFiltersState(novel: exactTag),
          )
        : SearchIllustResultPage(
            keyword: tag,
            initialFilters: const SearchFiltersState(illust: exactTag),
          ),
  );
}

Page<void> searchIllustResultPage(BuildContext context, GoRouterState state) {
  return NoTransitionPage(
    child: SearchIllustResultPage(
      keyword: state.uri.queryParameters[AppRouteQuery.query] ?? '',
      initialFilters: state.extra is SearchFiltersState ? state.extra as SearchFiltersState : null,
    ),
  );
}

Page<void> searchNovelResultPage(BuildContext context, GoRouterState state) {
  return NoTransitionPage(
    child: SearchNovelResultPage(
      keyword: state.uri.queryParameters[AppRouteQuery.query] ?? '',
      initialFilters: state.extra is SearchFiltersState ? state.extra as SearchFiltersState : null,
    ),
  );
}

Page<void> searchUserResultPage(BuildContext context, GoRouterState state) {
  return NoTransitionPage(
    child: SearchUserResultPage(
      keyword: state.uri.queryParameters[AppRouteQuery.query] ?? '',
      initialFilters: state.extra is SearchFiltersState ? state.extra as SearchFiltersState : null,
    ),
  );
}

Page<void> mePage(BuildContext context, GoRouterState state) {
  return const NoTransitionPage(child: MePage());
}

Page<void> meFollowingPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(key: state.pageKey, child: const FollowingPage());
}

Page<void> meFollowersPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(key: state.pageKey, child: const FollowersPage());
}

Page<void> meMypixivPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(key: state.pageKey, child: const MypixivPage());
}

Page<void> meWatchlistPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(key: state.pageKey, child: const WatchlistPage());
}

Page<void> meHistoryPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(key: state.pageKey, child: const HistoryPage());
}

Page<void> meProfileEditPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(key: state.pageKey, child: const ProfileEditPage());
}

Page<void> meWorkspaceEditPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(key: state.pageKey, child: const WorkspaceEditPage());
}

Page<void> mangaSeriesPage(BuildContext context, GoRouterState state) => _seriesPage(state, AppSeriesKind.manga);

Page<void> novelSeriesPage(BuildContext context, GoRouterState state) => _seriesPage(state, AppSeriesKind.novel);

Page<void> _seriesPage(GoRouterState state, AppSeriesKind kind) {
  final id = int.tryParse(state.pathParameters[AppRouteParam.id] ?? '');
  if (id == null) return _missingRoutePage(key: state.pageKey, message: t.common.notFound);
  return FrostDetailPage(
    key: state.pageKey,
    child: SeriesPage(kind: kind, seriesId: id),
  );
}

Page<void> settingsPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage.secondaryDestination(
    key: state.pageKey,
    child: SettingsPage(openAccount: state.uri.queryParameters[AppRouteQuery.section] == AppRouteQuery.accountSection),
  );
}

Page<void> aboutPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(key: state.pageKey, child: const AboutPage());
}

Page<void> downloadsPage(BuildContext context, GoRouterState state) {
  return FrostDetailPage(
    key: state.pageKey,
    child: DownloadsPage(focusItem: state.uri.queryParameters[AppRouteQuery.item]),
  );
}

Page<void> originalImageViewerPage(BuildContext context, GoRouterState state) {
  final extra = state.extra;
  if (extra is! OriginalImageViewerArgs || extra.pages.isEmpty) {
    return _missingRoutePage(key: state.pageKey, message: t.common.notFound);
  }

  // Over the content area only; the page below shows as it is pulled down.
  return FrostDetailPage(
    key: state.pageKey,
    opaque: false,
    child: OriginalImageViewerPage(args: extra),
  );
}

Page<void> illustDetailPage(BuildContext context, GoRouterState state) {
  // A card opening the work passes its own hero tag with it, so exactly that
  // card's image flies into the stage.
  final (Illust? illust, FrostMediaHeroTag? heroTag) = switch (state.extra) {
    (illust: final Illust illust, heroTag: final FrostMediaHeroTag heroTag) => (illust, heroTag),
    // Cards of the pages rebuilt in step 3 still pass their old tag.
    (illust: final Illust illust, heroTag: _) => (illust, null),
    final Illust illust => (illust, null),
    _ => (null, null),
  };
  final illustId = int.tryParse(state.pathParameters[AppRouteParam.id] ?? '');

  if (illustId == null && illust == null) {
    return _missingRoutePage(key: state.pageKey, message: t.common.notFound);
  }

  return FrostDetailPage.media(
    key: state.pageKey,
    child: IllustDetailPage(illustId: illustId, illust: illust, heroTag: heroTag),
  );
}

Page<void> illustCommentsPage(BuildContext context, GoRouterState state) {
  final illustId = int.tryParse(state.pathParameters[AppRouteParam.id] ?? '');
  if (illustId == null) {
    return _missingRoutePage(key: state.pageKey, message: t.common.notFound);
  }

  return FrostDetailPage(
    key: state.pageKey,
    child: WorkCommentsPage(workType: CommentWorkType.illust, workId: illustId, totalComments: _commentCountFromExtra(state.extra)),
  );
}

Page<void> illustRelatedPage(BuildContext context, GoRouterState state) {
  final illustId = int.tryParse(state.pathParameters[AppRouteParam.id] ?? '');
  if (illustId == null) return _missingRoutePage(key: state.pageKey, message: t.common.notFound);
  return FrostDetailPage(
    key: state.pageKey,
    child: IllustRelatedPage(illustId: illustId, sourceIllust: state.extra is Illust ? state.extra as Illust : null),
  );
}

Page<void> novelDetailPage(BuildContext context, GoRouterState state) {
  final extra = state.extra;
  final novel = extra is Novel ? extra : null;
  final novelId = int.tryParse(state.pathParameters[AppRouteParam.id] ?? '');

  if (novelId == null && novel == null) {
    return _missingRoutePage(key: state.pageKey, message: t.common.notFound);
  }

  return FrostDetailPage(
    key: state.pageKey,
    child: NovelDetailPage(novelId: novel == null ? novelId : null, novel: novel),
  );
}

Page<void> novelReaderPage(BuildContext context, GoRouterState state) {
  final extra = state.extra;
  final novel = extra is Novel ? extra : null;
  final novelId = int.tryParse(state.pathParameters[AppRouteParam.id] ?? '');

  if (novelId == null && novel == null) {
    return _missingRoutePage(key: state.pageKey, message: t.common.notFound);
  }

  return FrostDetailPage(
    key: state.pageKey,
    child: NovelReaderPage(novelId: novel == null ? novelId : null, novel: novel),
  );
}

Page<void> novelCommentsPage(BuildContext context, GoRouterState state) {
  final novelId = int.tryParse(state.pathParameters[AppRouteParam.id] ?? '');
  if (novelId == null) {
    return _missingRoutePage(key: state.pageKey, message: t.common.notFound);
  }

  return FrostDetailPage(
    key: state.pageKey,
    child: WorkCommentsPage(workType: CommentWorkType.novel, workId: novelId, totalComments: _commentCountFromExtra(state.extra)),
  );
}

Page<void> userDetailPage(BuildContext context, GoRouterState state) {
  final extra = state.extra;

  if (extra is UserDetailResult) {
    return FrostDetailPage(
      key: state.pageKey,
      child: UserDetailPage(
        userDetail: extra,
        initialTab: _userTab(state),
      ),
    );
  }

  final userId = extra is int ? extra : int.tryParse(state.pathParameters[AppRouteParam.id] ?? '');
  if (userId == null) {
    return _missingRoutePage(key: state.pageKey, message: t.user.error.missingUser);
  }

  return FrostDetailPage(
    key: state.pageKey,
    child: UserDetailPage(
      userId: userId,
      initialTab: _userTab(state),
    ),
  );
}

/// The section of an author's page its location asks for.
UserContentTabKind _userTab(GoRouterState state) => switch (AppUserTab.values.asNameMap()[state.uri.queryParameters[AppRouteQuery.tab]]) {
  AppUserTab.novel => UserContentTabKind.novel,
  AppUserTab.bookmarks => UserContentTabKind.bookmarks,
  AppUserTab.illust || null => UserContentTabKind.illust,
};

int? _commentCountFromExtra(Object? extra) {
  return extra is int ? extra : null;
}

Page<void> _missingRoutePage({required LocalKey key, required String message}) {
  return FrostDetailPage(
    key: key,
    child: AppPageError.notFound(message: message),
  );
}

Page<void> userRelatedPage(BuildContext context, GoRouterState state) {
  final userId = int.tryParse(state.pathParameters[AppRouteParam.id] ?? '');
  if (userId == null) return _missingRoutePage(key: state.pageKey, message: t.user.error.missingUser);
  return FrostDetailPage(
    key: state.pageKey,
    child: UserRelatedPage(userId: userId),
  );
}
