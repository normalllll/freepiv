import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/app/refresh/app_refresh.dart';
import 'package:freepiv/features/downloads/presentation/download_flight.dart';
import 'package:freepiv/features/downloads/presentation/download_source_scope.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/error.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/fanbox.dart';
import 'package:freepiv/ui/compositions/avatar_flight.dart';
import 'package:freepiv/ui/compositions/fanbox_image.dart';
import 'package:freepiv/ui/compositions/fanbox_rows.dart';
import 'package:freepiv/ui/compositions/identity_header.dart';
import 'package:freepiv/ui/compositions/page_error.dart';
import 'package:freepiv/ui/compositions/skeletons.dart';
import 'package:frost_ui/frost_ui.dart';

import 'browse_page.dart' show fanboxCollectionSlivers;
import 'fanbox_actions.dart';
import 'fanbox_follow.dart';
import 'logic.dart';

/// A FANBOX creator, a home page: the identity (avatar,
/// name, @ID, description) with Follow and More (download every post, the
/// original page, the Fan Card where supported), then Posts, Plans and
/// Profile (links, profile pictures, tags that open the tag's posts). The
/// header names the creator once the identity has scrolled away.
class FanboxCreatorDetailPage extends ConsumerStatefulWidget {
  const FanboxCreatorDetailPage({required this.creatorId, this.showPlans = false, this.summary, super.key});

  final String creatorId;

  /// Opens on Plans.
  final bool showPlans;

  /// The row it was opened from, shown while the creator loads.
  final FanboxCreator? summary;

  @override
  ConsumerState<FanboxCreatorDetailPage> createState() => _FanboxCreatorDetailPageState();
}

enum _CreatorTab { posts, plans, profile }

class _FanboxCreatorDetailPageState extends ConsumerState<FanboxCreatorDetailPage> with SingleTickerProviderStateMixin {
  late final _tabs = FrostTabController(
    length: _CreatorTab.values.length,
    initialIndex: widget.showPlans ? _CreatorTab.plans.index : 0,
    animationDuration: FrostMotion.navigation,
    vsync: this,
  );
  final _outer = ScrollController();

  FanboxLocation _location(_CreatorTab tab) =>
      (section: tab == _CreatorTab.plans ? FanboxSection.creatorPlans : FanboxSection.creatorPosts, creatorId: widget.creatorId, query: '');

  @override
  void dispose() {
    _tabs.dispose();
    _outer.dispose();
    super.dispose();
  }

  Future<bool> _refresh(_CreatorTab tab) async {
    switch (tab) {
      case _CreatorTab.profile:
        ref.invalidate(fanboxCreatorProvider(widget.creatorId));
        ref.invalidate(fanboxTagsProvider(widget.creatorId));
        await ref.read(fanboxCreatorProvider(widget.creatorId).future);
      case _:
        final provider = fanboxBrowseProvider(_location(tab));
        ref.invalidate(provider);
        await ref.read(provider.future);
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final state = ref.watch(fanboxCreatorProvider(widget.creatorId));
    final creator = state.value ?? widget.summary;
    if (creator == null && state.hasError) {
      // FANBOX calls an ID nobody has a bad request.
      if (state.error case PixivError(status: 400 || 404)) return AppPageError.notFound(message: t.fanboxPage.creatorMissing);
      return AppPageError.fromError(error: state.error!, onRetry: () => ref.invalidate(fanboxCreatorProvider(widget.creatorId)));
    }
    final page = AppRefreshScope(
      onRefresh: () => _refresh(_CreatorTab.values[_tabs.index]),
      child: AppAvatarFlightHost(
        controller: _outer,
        avatar: (size) => creator == null ? FrostAvatar(semanticLabel: '', size: size) : AppFanboxAvatar(user: creator.user, size: size),
        child: FrostPinnedChrome(
          chrome: AppFlightChrome(name: creator?.user.name),
          body: NestedScrollView(
            controller: _outer,
            headerSliverBuilder: (context, _) => [
              FrostSliverSectionsHeader(
                lead: AppFlightLead(
                  child: creator == null ? const _IdentitySkeleton() : _Identity(creator: creator, loaded: state.hasValue),
                ),
                tabs: FrostTabBar(
                  controller: _tabs,
                  scrollable: true,
                  tabs: [
                    FrostTab(label: t.fanbox.posts),
                    FrostTab(label: t.fanbox.creatorPlans),
                    FrostTab(label: t.user.tabs.profile),
                  ],
                ),
              ),
            ],
            body: ListenableBuilder(
              listenable: _tabs,
              builder: (context, _) => FrostTabView(
                controller: _tabs,
                children: [
                  for (final tab in _CreatorTab.values)
                    FrostChromeActiveBody(
                      active: _tabs.index == tab.index,
                      child: FrostNestedRefreshView(
                        onRefresh: () => _refresh(tab),
                        // Every tab starts at the tab bar's left edge.
                        builder: (context, refresh) => FrostColumnPlacement(
                          alignment: FrostColumnAlignment.start,
                          child: FrostLoadingScrollView(
                            key: PageStorageKey(tab),
                            // Joins the NestedScrollView on desktop too.
                            primary: true,
                            physics: refresh.physics,
                            slivers: [
                              SliverOverlapInjector(handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context)),
                              ?refresh.locators.sliverHeader,
                              ...switch (tab) {
                                _CreatorTab.profile => [
                                  FrostSliverContentColumn(
                                    maxWidth: double.infinity,
                                    sliver: SliverToBoxAdapter(child: creator == null ? const _ProfileSkeleton() : _Profile(creator: creator)),
                                  ),
                                ],
                                _CreatorTab.plans => fanboxCollectionSlivers(context, ref, _location(tab), maxWidth: double.infinity),
                                _ => fanboxCollectionSlivers(context, ref, _location(tab)),
                              },
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (creator == null) return page;
    return DownloadSourceScope(source: fanboxCreatorDownloadSource(creator), child: page);
  }
}

/// Avatar, name, @ID, Follow and More, then the description.
class _Identity extends ConsumerWidget {
  const _Identity({required this.creator, required this.loaded});

  final FanboxCreator creator;

  /// The page has fetched the creator, not only the row it came from.
  final bool loaded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final collecting = ref.watch(fanboxDownloadsProvider.select((creators) => creators.containsKey(creator.creatorId)));
    final description = creator.description.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FrostGap.group),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FrostGap.related,
        children: [
          Builder(
            builder: (headerContext) => AppIdentityHeader(
              avatar: const AppFlightAvatar(),
              name: creator.user.name,
              subtitle: '@${creator.creatorId}',
              primary: FanboxFollowButton(creatorId: creator.creatorId),
              more: [
                FrostMenuAction(
                  collecting ? t.fanboxPage.collecting : t.fanbox.downloadCreator,
                  leading: const FrostGlyph.icon(PivIcons.download),
                  enabled: loaded && !collecting,
                  onSelected: () => unawaited(downloadFanboxCreator(ref, creator, origin: DownloadFlight.originOf(headerContext))),
                ),
                FrostMenuAction(
                  t.fanbox.openOriginal,
                  leading: const FrostGlyph.icon(PivIcons.externalLink),
                  onSelected: () => unawaited(openFanboxLink(context, fanboxCreatorUrl(creator.creatorId))),
                ),
                if (creator.isSupported)
                  FrostMenuAction(
                    t.fanbox.fanCard,
                    leading: const FrostGlyph.icon(PivIcons.images),
                    onSelected: () => unawaited(showFanCard(context, creator)),
                  ),
              ],
            ),
          ),
          if (description.isNotEmpty) FrostExpandableText(text: description, maxLines: 2),
        ],
      ),
    );
  }
}

/// The identity while the creator loads, laid out as [_Identity] with a
/// description longer than it shows, as most creators write.
class _IdentitySkeleton extends StatelessWidget {
  const _IdentitySkeleton();

  static const _description =
      'What the creator draws and posts here, and how often.\nWhat each plan brings.\nWhere else to find them.\nThank you for the support.';

  @override
  Widget build(BuildContext context) => appBones(
    Padding(
      padding: const EdgeInsets.symmetric(vertical: FrostGap.group),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FrostGap.related,
        children: [
          AppIdentityHeader(
            avatar: const FrostAvatar(semanticLabel: '', size: FrostAvatarSize.xxlarge),
            name: 'Creator',
            subtitle: '@sample_creator',
            primary: FrostButton.prominent(label: context.t.fanbox.follow, onPressed: () {}),
            more: [FrostMenuAction(context.t.fanbox.openOriginal, onSelected: () {})],
          ),
          const FrostExpandableText(text: _description, maxLines: 2),
        ],
      ),
    ),
  );
}

/// The creator's tags while they load.
class _TagsSkeleton extends StatelessWidget {
  const _TagsSkeleton();

  static const _tags = ['#illustration', '#process', '#sketch', '#works'];

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: FrostGap.inline,
    runSpacing: FrostGap.inline,
    children: [for (final tag in _tags) FrostTag.skeleton(label: tag)],
  );
}

/// The creator's links and tags, laid out as [_Profile], while the creator loads.
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  static const _links = 2;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: FrostGap.group,
    children: [
      FrostGroupedSection(
        children: [
          for (var index = 0; index < _links; index++)
            FrostListRow.skeleton(title: 'example.com', icon: true, subtitle: 'https://example.com/creator', value: null),
        ],
      ),
      FrostSectionHeader(title: context.t.fanbox.searchTags),
      const _TagsSkeleton(),
    ],
  );
}

/// The creator's links, profile pictures and tags.
class _Profile extends ConsumerWidget {
  const _Profile({required this.creator});

  final FanboxCreator creator;

  /// Profile pictures share a row at this width.
  static const _pictureWidth = 160.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final tags = ref.watch(fanboxTagsProvider(creator.creatorId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostGap.group,
      children: [
        if (creator.profileLinks.isNotEmpty)
          FrostGroupedSection(
            children: [
              for (final url in creator.profileLinks)
                FrostListRow(
                  leading: const FrostGlyph.icon(PivIcons.link),
                  title: Uri.tryParse(url)?.host ?? url,
                  subtitle: FrostRowSubtitle(url, tone: FrostTextTone.tertiary),
                  accessory: FrostRowAccessory.external,
                  onPressed: () => unawaited(openFanboxLink(context, url)),
                ),
            ],
          ),
        if (creator.profileImages.isNotEmpty)
          FrostGrid(
            minItemWidth: _pictureWidth,
            aspectRatio: 1,
            children: [
              for (final (index, url) in creator.profileImages.indexed)
                FrostContextMenuRegion(
                  entries: fanboxImageMenu(context, ref, url: url),
                  child: FrostClickSurface(
                    shape: FrostClickShape.rounded(BorderRadius.circular(FrostRadius.lg)),
                    onPressed: () => openFanboxImages(context, ref, urls: creator.profileImages, index: index, title: creator.user.name),
                    child: AppFanboxImage(url: url, aspectRatio: 1, decodeAtLayoutSize: true),
                  ),
                ),
            ],
          ),
        FrostSectionHeader(title: t.fanbox.searchTags),
        switch (tags) {
          AsyncValue(:final value?) when value.isEmpty => FrostText(t.fanbox.empty, tone: FrostTextTone.secondary),
          AsyncValue(:final value?) => Wrap(
            spacing: FrostGap.inline,
            runSpacing: FrostGap.inline,
            children: [
              for (final tag in value)
                FrostTag(
                  label: '#${tag.name}',
                  onPressed: () => openFanboxTag(context, tag.name, creatorId: creator.creatorId),
                ),
            ],
          ),
          AsyncValue(:final error?) => FrostCompactMessage.error(
            error: error,
            actionLabel: t.fanbox.retry,
            onAction: () => ref.invalidate(fanboxTagsProvider(creator.creatorId)),
          ),
          _ => const _TagsSkeleton(),
        },
        if (creator.profileLinks.isEmpty && creator.profileImages.isEmpty && creator.description.trim().isEmpty)
          FrostText(t.fanbox.empty, tone: FrostTextTone.secondary),
      ],
    );
  }
}

/// The Fan Card of a supported creator, with its download.
Future<void> showFanCard(BuildContext context, FanboxCreator creator) {
  final source = fanboxCreatorDownloadSource(creator);
  return showFrostDialog<void>(
    context: context,
    builder: (dialogContext) => DownloadSourceScope(
      source: source,
      child: FrostDialog(
        title: dialogContext.t.fanbox.fanCard,
        showsCloseButton: true,
        content: _FanCard(creatorId: creator.creatorId),
      ),
    ),
  );
}

class _FanCard extends ConsumerWidget {
  const _FanCard({required this.creatorId});

  final String creatorId;

  static const _cardRatio = 1.6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return switch (ref.watch(fanboxSupportProvider(creatorId))) {
      AsyncValue(:final value?) => switch (value.fanCardUrl) {
        final url? => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FrostGap.related,
          children: [
            AppFanboxImage(url: url, aspectRatio: _cardRatio, fit: BoxFit.contain, decodeAtLayoutSize: true),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FrostButton.outlined(
                label: t.fanbox.download,
                icon: PivIcons.download,
                onPressed: () => unawaited(
                  downloadFanboxFile(ref, url: url, filename: 'fanbox-card-${Uri.encodeComponent(creatorId)}.png', source: DownloadSourceScope.of(context)),
                ),
              ),
            ),
          ],
        ),
        null => FrostText(t.fanbox.empty, tone: FrostTextTone.secondary),
      },
      AsyncValue(:final error?) => FrostCompactMessage.error(
        error: error,
        actionLabel: t.fanbox.retry,
        onAction: () => ref.invalidate(fanboxSupportProvider(creatorId)),
      ),
      _ => const FrostMediaFrame(aspectRatio: _cardRatio, child: SizedBox.expand()),
    };
  }
}
