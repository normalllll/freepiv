import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/drafts.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/app/router/leave_guards.dart';
import 'package:freepiv/app/refresh/app_refresh.dart';
import 'package:freepiv/core/utils/text_format.dart';
import 'package:freepiv/features/downloads/presentation/download_flight.dart';
import 'package:freepiv/features/downloads/presentation/download_source_scope.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/error.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/fanbox.dart';
import 'package:freepiv/ui/compositions/adjacent_links.dart';
import 'package:freepiv/ui/compositions/composer_bar.dart';
import 'package:freepiv/ui/compositions/fanbox_image.dart';
import 'package:freepiv/ui/compositions/fanbox_rows.dart';
import 'package:freepiv/ui/compositions/page_error.dart';
import 'package:freepiv/ui/compositions/skeletons.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:frost_ui/social.dart';
import 'package:html/parser.dart' as html;

import 'fanbox_actions.dart';
import 'fanbox_follow.dart';
import 'fanbox_plans.dart';
import 'fanbox_refusal.dart';
import 'logic.dart';

/// A FANBOX post, a reading column: the title, the
/// author with Follow, the date and access, the cover, the body blocks
/// (paragraphs, headings, images, files, embeds, post links; others say
/// they cannot show yet), then Like, the local bookmark, Download all, the
/// plans and the original, the previous and next posts, and the comments
/// with their input bar. A post the session cannot read shows what it needs
/// and the plans instead of a body, and no comments. One FANBOX refuses to
/// send for any other reason keeps the card's head over that reason.
class FanboxPostDetailPage extends ConsumerStatefulWidget {
  const FanboxPostDetailPage({required this.postId, this.creatorId, this.summary, super.key});

  final String postId;

  /// The card it was opened from, shown while the post loads.
  final FanboxPost? summary;

  /// Whose post it is, when what opened it knew.
  final String? creatorId;

  @override
  ConsumerState<FanboxPostDetailPage> createState() => _FanboxPostDetailPageState();
}

class _FanboxPostDetailPageState extends ConsumerState<FanboxPostDetailPage> {
  final _scroll = ScrollController();
  final _headKey = GlobalKey();
  bool _headGone = false;
  double _headHeight = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_scrolled);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Once the title has scrolled away the header carries it. The list drops
  /// the head when it is far above; its last height still stands.
  void _scrolled() {
    _headHeight = _headKey.currentContext?.size?.height ?? _headHeight;
    final gone = _headHeight > 0 && _scroll.offset > _headHeight;
    if (gone != _headGone) setState(() => _headGone = gone);
  }

  Future<bool> _refresh() async {
    ref.invalidate(fanboxPostProvider(widget.postId));
    ref.invalidate(fanboxCommentsProvider(widget.postId));
    await ref.read(fanboxPostProvider(widget.postId).future);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final fetched = ref.watch(fanboxPostProvider(widget.postId));
    // A restricted post the card already described stays readable as such,
    // unless the refusal says nothing of what the account may see.
    final state = switch (fetched.error) {
      final error? when error is PixivError && error.status == 403 && FanboxRefusal.of(error) == null && widget.summary?.isRestricted == true =>
        AsyncData<FanboxPost>(widget.summary!),
      _ => fetched,
    };
    final post = state.value;
    // The card is no substitute for the post: it only heads the refusal. A
    // missing session key can be put right here, so that shows without a card.
    final refusal = switch (state.error) {
      final PixivError error when error.status == 403 && post == null && (widget.summary != null || FanboxRefusal.of(error)?.concernsKey == true) => error,
      _ => null,
    };
    if (post == null && state.hasError && refusal == null) {
      if (state.error case PixivError(status: 404)) return AppPageError.notFound(message: t.fanboxPage.postMissing);
      return AppPageError.fromError(error: state.error!, onRetry: () => ref.invalidate(fanboxPostProvider(widget.postId)));
    }
    final title = post?.title ?? widget.summary?.title ?? '';
    final header = FrostContentColumn(
      maxWidth: FrostMetrics.readingMaxWidth,
      child: FrostPageHeader(title: _headGone ? FrostText(title) : null),
    );
    final gallery = post == null ? const <String>[] : fanboxPostImageUrls(post);
    final children = post == null
        ? [
            if (widget.summary != null || refusal == null)
              KeyedSubtree(
                key: _headKey,
                child: widget.summary == null ? const _HeadSkeleton() : _Head(title: title, summary: widget.summary),
              ),
            if (refusal == null)
              const _BodySkeleton()
            else
              _Refusal(
                error: refusal,
                loading: fetched.isLoading,
                onRetry: () => ref.invalidate(fanboxPostProvider(widget.postId)),
                postId: widget.postId,
                creatorId: widget.summary?.creatorId ?? widget.creatorId ?? ref.watch(fanboxSavedPostsProvider).value?[widget.postId]?.creatorId,
              ),
          ]
        : [
            KeyedSubtree(
              key: _headKey,
              child: _Head(title: title, post: post),
            ),
            if (post.isRestricted) ...[
              FrostInlineBanner(
                tone: FrostBannerTone.info,
                title: t.fanbox.restricted(fee: formatCount(post.feeRequired)),
                message: [t.fanbox.restrictedInfo, if (post.excerpt.trim().isNotEmpty) post.excerpt.trim()].join('\n\n'),
              ),
              FanboxPlansList(creatorId: post.creatorId, unlocksFee: post.feeRequired),
            ] else ...[
              for (final block in post.blocks) FanboxBlockView(block: block, title: post.title, gallery: gallery),
              if (post.unknownBodyJson != null) FrostText(t.fanbox.unknown, role: FrostTextRole.footnote, tone: FrostTextTone.secondary),
            ],
            _PostActions(post: post),
            if (post.previousPostId != null || post.nextPostId != null)
              AppAdjacentLinks(
                previous: switch (post.previousPostId) {
                  final id? => (label: t.fanbox.previous, onPressed: () => openFanboxPost(context, id, creatorId: post.creatorId)),
                  null => null,
                },
                next: switch (post.nextPostId) {
                  final id? => (label: t.fanbox.next, onPressed: () => openFanboxPost(context, id, creatorId: post.creatorId)),
                  null => null,
                },
              ),
            if (!post.isRestricted) _Comments(postId: post.id),
          ];
    final page = AppRefreshScope(
      onRefresh: _refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: FrostPinnedChrome(
              chrome: header,
              body: FrostRefreshView(
                onRefresh: _refresh,
                builder: (context, physics, locators) => FrostLoadingScrollView(
                  controller: _scroll,
                  physics: physics,
                  slivers: [
                    const FrostChromeSpacer(),
                    ?locators.sliverHeader,
                    FrostSliverContentColumn(
                      maxWidth: FrostMetrics.readingMaxWidth,
                      sliver: SliverList.list(
                        children: [
                          for (final (index, child) in children.indexed)
                            Padding(
                              padding: EdgeInsets.only(top: index == 0 ? 0 : FrostGap.group),
                              child: child,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (post != null && !post.isRestricted) _CommentComposer(postId: post.id),
        ],
      ),
    );
    if (post == null) return page;
    return DownloadSourceScope(source: fanboxPostDownloadSource(post), child: page);
  }
}

/// The title, the author with Follow, the date and access, and the cover.
class _Head extends ConsumerWidget {
  const _Head({required this.title, this.post, this.summary});

  final String title;
  final FanboxPost? post;
  final FanboxPost? summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final shown = post ?? summary;
    final cover = shown?.coverUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostGap.related,
      children: [
        FrostText(title, content: true, role: FrostTextRole.title1),
        if (shown != null) ...[
          Row(
            spacing: FrostGap.related,
            children: [
              FrostClickSurface(
                shape: const FrostClickShape.circle(),
                onPressed: () => openFanboxCreator(context, shown.creatorId),
                child: AppFanboxAvatar(user: shown.user),
              ),
              Expanded(
                child: FrostText(
                  shown.user.name.isEmpty ? shown.creatorId : shown.user.name,
                  content: true,
                  role: FrostTextRole.subheadline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              FanboxFollowButton(creatorId: shown.creatorId),
            ],
          ),
          Row(
            spacing: FrostGap.related,
            children: [
              FrostBadge(
                label: shown.feeRequired == 0 ? t.fanbox.free : t.fanbox.monthlyFee(fee: shown.feeRequired),
                tone: shown.isRestricted ? FrostBadgeTone.caution : FrostBadgeTone.neutral,
              ),
              Expanded(child: FrostMetaLine(items: [formatPixivDate(shown.publishedDatetime)])),
            ],
          ),
          if (shown.tags.isNotEmpty)
            Wrap(
              spacing: FrostGap.inline,
              runSpacing: FrostGap.inline,
              children: [
                for (final tag in shown.tags)
                  FrostTag(
                    label: '#$tag',
                    onPressed: () => openFanboxTag(context, tag, creatorId: shown.creatorId),
                  ),
              ],
            ),
        ],
        if (cover != null && cover.isNotEmpty)
          post == null
              ? AppFanboxImage(url: cover, aspectRatio: AppFanboxPostCard.coverRatio)
              : FrostContextMenuRegion(
                  entries: fanboxImageMenu(context, ref, url: cover),
                  child: AppFanboxImage(url: cover, aspectRatio: AppFanboxPostCard.coverRatio, fit: BoxFit.contain),
                ),
      ],
    );
  }
}

/// The head of a post opened by its address alone, while it loads.
class _HeadSkeleton extends StatelessWidget {
  const _HeadSkeleton();

  @override
  Widget build(BuildContext context) => appBones(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostGap.related,
      children: [
        const FrostText('The title of the post', role: FrostTextRole.title1),
        Row(
          spacing: FrostGap.related,
          children: [
            const FrostAvatar(semanticLabel: ''),
            const Expanded(child: FrostText('Creator name', role: FrostTextRole.subheadline)),
            FrostButton.prominent(label: context.t.fanbox.follow, onPressed: () {}),
          ],
        ),
        Row(
          spacing: FrostGap.related,
          children: [
            FrostBadge(label: context.t.fanbox.free),
            const Expanded(child: FrostMetaLine(items: ['2026-01-01'])),
          ],
        ),
        const AppFanboxImage(url: null, aspectRatio: AppFanboxPostCard.coverRatio),
      ],
    ),
  );
}

/// Why FANBOX did not send the post, and what can be done about it.
class _Refusal extends StatelessWidget {
  const _Refusal({required this.error, required this.loading, required this.onRetry, required this.postId, required this.creatorId});

  final PixivError error;

  /// Another try is under way.
  final bool loading;
  final VoidCallback onRetry;
  final String postId;
  final String? creatorId;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      key: const ValueKey('fanbox-refusal'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostGap.related,
      children: [
        FrostInlineBanner(tone: FrostBannerTone.caution, title: t.fanbox.postRefused, message: fanboxError(context, error)),
        FanboxRefusalActions(error: error, postId: postId, creatorId: creatorId, onRetry: onRetry, loading: loading),
      ],
    );
  }
}

class _BodySkeleton extends StatelessWidget {
  const _BodySkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: FrostGap.group,
    children: [
      FrostText('The first paragraph of the post, a few lines long before its first image appears below it.', maxLines: 3),
      FrostMediaFrame(aspectRatio: 16 / 9, child: SizedBox.expand()),
      FrostText('Another paragraph follows the image.', maxLines: 2),
    ],
  ).frostSkeleton(true);
}

/// Like, the local bookmark, Download all, the plans and the original.
class _PostActions extends ConsumerWidget {
  const _PostActions({required this.post});

  final FanboxPost post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final scope = 'post:${post.id}';
    final operation = ref.watch(fanboxOperationProvider(scope));
    final saved = ref.watch(fanboxBookmarksProvider).value?.contains(post.id) ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostGap.inline,
      children: [
        Wrap(
          spacing: FrostGap.related,
          runSpacing: FrostGap.related,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (!post.isRestricted)
              FrostButton.prominent(
                key: const ValueKey('fanbox-like'),
                label: '${post.isLiked ? t.fanbox.liked : t.fanbox.like} · ${formatCount(post.likeCount)}',
                icon: post.isLiked ? PivIcons.heartFilled : PivIcons.heart,
                state: operation.isLoading ? const FrostActionState.running() : FrostActionState.idle,
                onPressed: post.isLiked || operation.isLoading
                    ? null
                    : () async {
                        final success = await ref
                            .read(fanboxOperationProvider(scope).notifier)
                            .run(() async => (await ref.read(fanboxApiProvider.future)).likePost(postId: post.id));
                        if (success) {
                          ref.invalidate(fanboxPostProvider(post.id));
                          ref.invalidate(fanboxBrowseProvider);
                        }
                      },
              ),
            FrostButton.icon(
              key: const ValueKey('fanbox-bookmark'),
              icon: saved ? PivIcons.bookmarkFilled : PivIcons.bookmark,
              label: saved ? t.fanbox.saved : t.fanbox.save,
              selected: saved,
              onPressed: () => unawaited(ref.read(fanboxBookmarksProvider.notifier).toggle(post)),
            ),
            if (!post.isRestricted)
              Builder(
                builder: (buttonContext) => FrostButton.icon(
                  icon: PivIcons.download,
                  label: t.fanbox.downloadAll,
                  onPressed: () => unawaited(downloadFanboxPost(ref, post, origin: DownloadFlight.originOf(buttonContext))),
                ),
              ),
            // A restricted post lists the plans itself.
            if (!post.isRestricted)
              FrostPopover(
                title: t.fanbox.creatorPlans,
                builder: (context, focusNode, toggle) => Focus(
                  focusNode: focusNode,
                  child: FrostButton.quiet(label: t.fanbox.viewPlans, onPressed: toggle),
                ),
                contentBuilder: (context, close) => FanboxPlansList(creatorId: post.creatorId),
              ),
            FrostMenuAnchor(
              entries: [
                FrostMenuAction(
                  t.fanbox.openOriginal,
                  leading: const FrostGlyph.icon(PivIcons.externalLink),
                  onSelected: () => unawaited(openFanboxLink(context, fanboxPostUrl(post.creatorId, post.id))),
                ),
              ],
              builder: (context, focusNode, toggle) => FrostButton.icon(icon: PivIcons.more, label: FrostScope.labelsOf(context).more, onPressed: toggle),
            ),
          ],
        ),
        if (operation.hasError) FrostText(fanboxError(context, operation.error!), role: FrostTextRole.footnote, tone: FrostTextTone.negative),
      ],
    );
  }
}

/// A creator's plans with their prices. For a post that needs [unlocksFee] a
/// month, those that reach it come first and the others are told apart.
class FanboxPlansList extends ConsumerWidget {
  const FanboxPlansList({required this.creatorId, this.unlocksFee, super.key});

  final String creatorId;
  final int? unlocksFee;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final plans = ref.watch(fanboxPlansProvider(creatorId));
    if (unlocksFee case final fee?) {
      if (plans.value case final value? when value.isNotEmpty) {
        final unlocking = [...value.where((plan) => plan.fee >= fee)];
        final lower = [...value.where((plan) => plan.fee < fee)];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FrostSectionHeader(title: t.fanbox.plansUnlocking),
            if (unlocking.isEmpty) FrostText(t.fanbox.noPlanUnlocks(fee: formatCount(fee)), tone: FrostTextTone.secondary),
            for (final plan in unlocking) FanboxPlanRow(plan: plan),
            if (lower.isNotEmpty) ...[
              const SizedBox(height: FrostGap.group),
              FrostSectionHeader(title: t.fanbox.plansLower),
              for (final plan in lower) FanboxPlanRow(plan: plan),
            ],
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FrostSectionHeader(title: t.fanbox.creatorPlans),
          FanboxPlansList(creatorId: creatorId),
        ],
      );
    }
    return switch (plans) {
      AsyncValue(:final value?) when value.isEmpty => FrostText(t.fanbox.noPlans, tone: FrostTextTone.secondary),
      AsyncValue(:final value?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final plan in value) FanboxPlanRow(plan: plan)],
      ),
      AsyncValue(:final error?) => FrostCompactMessage.error(
        error: error,
        actionLabel: t.fanbox.retry,
        onAction: () => ref.invalidate(fanboxPlansProvider(creatorId)),
      ),
      _ => appBones(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (var index = 0; index < _planRows; index++) const FanboxPlanRow(plan: _planPlaceholder)],
        ),
      ),
    };
  }
}

/// [text] with [spans] in the inline grammar of [FrostRichText]: links as
/// `[label](url)`, bold and italic marked.
String fanboxRichText(String text, List<FanboxTextSpan> spans) {
  final boundaries = <int>{0, text.length};
  for (final span in spans) {
    boundaries
      ..add(span.offset.clamp(0, text.length))
      ..add((span.offset + span.length).clamp(0, text.length));
  }
  final sorted = boundaries.toList()..sort();
  final out = StringBuffer();
  for (var index = 0; index + 1 < sorted.length; index++) {
    final start = sorted[index], end = sorted[index + 1];
    final piece = text.substring(start, end);
    if (piece.isEmpty) continue;
    final active = spans.where((span) => span.offset <= start && span.offset + span.length >= end);
    final url = active.map((span) => span.url).whereType<String>().firstOrNull;
    final uri = url == null ? null : Uri.tryParse(url);
    if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http') && piece.trim().isNotEmpty) {
      out.write('[${piece.replaceAll(']', ')')}]($uri)');
      continue;
    }
    final mark = active.any((span) => span.bold) ? '**' : (active.any((span) => span.italic) ? '*' : '');
    out.write(mark.isEmpty || piece.trim().isEmpty ? piece : '$mark$piece$mark');
  }
  return out.toString();
}

/// The post's body images in order.
List<String> fanboxPostImageUrls(FanboxPost post) => [
  for (final block in post.blocks)
    if (block case FanboxBlock_Image(:final image)) image.originalUrl,
];

/// One block of a post's body.
class FanboxBlockView extends ConsumerWidget {
  const FanboxBlockView({required this.block, this.title = '', this.gallery = const [], super.key});

  final FanboxBlock block;

  /// What the image viewer names; the post's title.
  final String title;

  /// Every image of the post, which the viewer pages through from an image.
  final List<String> gallery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return switch (block) {
      FanboxBlock_Paragraph(:final text, :final spans) => FrostRichText(
        text: fanboxRichText(text, spans),
        onLink: (uri) => unawaited(openFanboxLink(context, '$uri')),
      ),
      FanboxBlock_Heading(:final text) => FrostText(text, content: true, role: FrostTextRole.title2),
      FanboxBlock_Image(:final image) => FrostContextMenuRegion(
        entries: fanboxImageMenu(context, ref, url: image.originalUrl, filename: '${image.id}.${image.extension_}'),
        child: FrostClickSurface(
          shape: FrostClickShape.rounded(BorderRadius.circular(FrostRadius.lg)),
          onPressed: () {
            final urls = gallery.contains(image.originalUrl) ? gallery : [image.originalUrl];
            openFanboxImages(context, ref, urls: urls, index: urls.indexOf(image.originalUrl), title: title);
          },
          // The post shows the thumbnail; the viewer and saving use the original.
          child: AppFanboxImage(
            url: image.thumbnailUrl.isEmpty ? image.originalUrl : image.thumbnailUrl,
            aspectRatio: image.width > 0 && image.height > 0 ? image.width / image.height : 16 / 9,
            fit: BoxFit.contain,
          ),
        ),
      ),
      FanboxBlock_File(:final file) => FrostListRow(
        leading: const FrostGlyph.icon(PivIcons.download),
        title: '${file.name}.${file.extension_}',
        contentTitle: true,
        subtitle: FrostRowSubtitle(formatByteSize(file.size)),
        onPressed: () => unawaited(
          downloadFanboxFile(ref, url: file.url, filename: '${file.id}_${file.name}.${file.extension_}', source: DownloadSourceScope.of(context), image: false),
        ),
      ),
      FanboxBlock_Embed(:final url, :final html) => _Embed(url: url, content: html),
      FanboxBlock_PostLink(:final postId, :final title) => FrostListRow(
        leading: const FrostGlyph.icon(PivIcons.newspaper),
        title: title,
        contentTitle: true,
        accessory: FrostRowAccessory.chevron,
        onPressed: () => openFanboxPost(context, postId),
      ),
      FanboxBlock_Unknown(:final text) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: FrostGap.inline,
        children: [
          if (text.isNotEmpty) FrostText(text, content: true),
          FrostText(t.fanbox.unknown, role: FrostTextRole.footnote, tone: FrostTextTone.secondary),
        ],
      ),
    };
  }
}

/// An embedded page: its text and a card for each of its links.
class _Embed extends StatelessWidget {
  const _Embed({this.url, this.content});

  final String? url;
  final String? content;

  @override
  Widget build(BuildContext context) {
    final document = html.parseFragment(content ?? '');
    final links = <String>{?url, ...document.querySelectorAll('a[href]').map((element) => element.attributes['href']!)};
    final text = document.text?.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostGap.related,
      children: [
        if (text.isNotEmpty) FrostText(text, content: true),
        for (final link in links)
          if (Uri.tryParse(link) case final uri? when uri.hasScheme)
            FrostLinkCard(title: uri.host, url: uri, onPressed: () => unawaited(openFanboxLink(context, link))),
        if (links.isEmpty && text.isEmpty) FrostText(context.t.fanbox.unknown, role: FrostTextRole.footnote, tone: FrostTextTone.secondary),
      ],
    );
  }
}

/// Who is being answered, kept between the comments and the input bar.
typedef _ReplyTarget = ({String rootId, String parentId, String name});

class _Replying extends Notifier<_ReplyTarget?> {
  _Replying(this.postId);

  /// The post whose comment is being answered.
  final String postId;

  /// A comment answered in another FANBOX session is not answered in this one.
  @override
  _ReplyTarget? build() {
    ref.watch(fanboxSessionLifeProvider);
    return null;
  }

  void to(_ReplyTarget? target) => state = target;
}

final _replyingTo = NotifierProvider.autoDispose.family<_Replying, _ReplyTarget?, String>(_Replying.new);

/// The comments: each with its time, Like and Reply, the replies under it,
/// and Delete in the menu of one's own; more load on request.
class _Comments extends ConsumerWidget {
  const _Comments({required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final scope = 'comments:$postId';
    final busy = ref.watch(fanboxOperationProvider(scope)).isLoading;
    Future<void> run(Future<void> Function(FanboxApi api) action) async {
      final success = await ref.read(fanboxOperationProvider(scope).notifier).run(() async => action(await ref.read(fanboxApiProvider.future)));
      if (success && context.mounted) ref.invalidate(fanboxCommentsProvider(postId));
    }

    // Without the right to comment there is nothing to answer with.
    FrostThread thread(FanboxComment comment, String rootId, {required bool canReply}) => FrostThread(
      key: ValueKey(comment.id),
      item: FrostThreadItem(
        avatar: AppFanboxAvatar(user: comment.user, size: FrostAvatarSize.small),
        author: comment.user.name,
        body: FrostText(comment.body, content: true),
        time: formatPixivDate(comment.createdDatetime),
        like: FrostThreadAction(
          icon: comment.isLiked ? PivIcons.heartFilled : PivIcons.heart,
          label: comment.isLiked ? t.fanbox.liked : t.fanbox.like,
          count: formatCount(comment.likeCount),
          selected: comment.isLiked,
          onPressed: busy || comment.isLiked ? null : () => unawaited(run((api) => api.likeComment(commentId: comment.id))),
        ),
        reply: canReply
            ? FrostThreadAction(
                icon: PivIcons.messageCircle,
                label: t.fanbox.reply,
                onPressed: () => ref.read(_replyingTo(postId).notifier).to((rootId: rootId, parentId: comment.id, name: comment.user.name)),
              )
            : null,
        contextMenu: [
          if (comment.isOwn)
            FrostMenuAction(
              t.fanbox.deleteComment,
              leading: FrostGlyph.icon(FrostIconSet.of(context).delete),
              destructive: true,
              onSelected: () async {
                final confirmed = await showFrostConfirm(
                  context: context,
                  title: t.fanbox.deleteConfirm,
                  confirmLabel: t.fanbox.deleteComment,
                  destructive: true,
                );
                if (confirmed) await run((api) => api.deleteComment(commentId: comment.id));
              },
            ),
        ],
      ),
      replies: [for (final reply in comment.replies) thread(reply, rootId, canReply: canReply)],
    );

    return switch (ref.watch(fanboxCommentsProvider(postId))) {
      AsyncValue(:final value?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FrostSectionHeader(title: t.fanbox.comments),
          if (value.comments.isEmpty) FrostText(t.fanboxPage.noComments, tone: FrostTextTone.secondary),
          for (final comment in value.comments) thread(comment, comment.id, canReply: value.canComment),
          if (value.nextUrl != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FrostButton.quiet(
                label: t.fanbox.loadMore,
                edgeAlignment: FrostButtonEdgeAlignment.start,
                state: busy ? const FrostActionState.running() : FrostActionState.idle,
                onPressed: busy
                    ? null
                    : () =>
                          unawaited(ref.read(fanboxOperationProvider(scope).notifier).run(() => ref.read(fanboxCommentsProvider(postId).notifier).loadMore())),
              ),
            ),
        ],
      ),
      AsyncValue(:final error?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FrostSectionHeader(title: t.fanbox.comments),
          FrostCompactMessage.error(error: error, actionLabel: t.fanbox.retry, onAction: () => ref.invalidate(fanboxCommentsProvider(postId))),
        ],
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FrostSectionHeader(title: t.fanbox.comments),
          appBones(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (var index = 0; index < _commentRows; index++) FrostThread(item: _commentPlaceholder(t))],
            ),
          ),
        ],
      ),
    };
  }
}

/// The input bar under the post's comments, answering one when asked.
class _CommentComposer extends ConsumerStatefulWidget {
  const _CommentComposer({required this.postId});

  final String postId;

  @override
  ConsumerState<_CommentComposer> createState() => _CommentComposerState();
}

/// A comment not yet sent, with the comment it answers.
typedef _FanboxCommentDraft = ({String text, _ReplyTarget? replyTo});

class _CommentComposerState extends ConsumerState<_CommentComposer> implements AppLeaveGuard {
  final _draft = TextEditingController();
  final _input = FocusNode();

  /// The comment being answered, as last built.
  _ReplyTarget? _target;

  /// The draft was discarded on purpose; nothing is kept for later.
  bool _discarded = false;
  bool _allowPop = false;
  bool _sending = false;

  /// The FANBOX session the draft is written in. Its drafts and sends stay
  /// with it: signing in again, as anyone, starts the input bar afresh.
  late FanboxSessionLife _life = ref.read(fanboxSessionLifeProvider);
  late final _session = ref.listenManual(fanboxSessionLifeProvider, (_, next) => _startSession(next));
  late final Object _draftKey = (#fanboxComment, widget.postId);

  /// The send of a draft this input bar shows, its own or one an earlier
  /// one started; null once it has ended.
  DraftSubmission<_FanboxCommentDraft>? _submission;

  bool get _hasDraft => _draft.text.trim().isNotEmpty;

  _ReplyTarget? get _replying => ref.read(_replyingTo(widget.postId));

  /// Whether [draft] is what the input bar shows now.
  bool _shows(_FanboxCommentDraft draft) => draft.text.trim() == _draft.text.trim() && draft.replyTo == _target;

  /// The draft shown is being sent: it is not sent again, and leaving does
  /// not lose it.
  bool get _sendingShown => _submission != null && _submission!.pending && _shows(_submission!.draft);

  @override
  void initState() {
    super.initState();
    _session;
    // A draft this post held when a navigation took it away comes back.
    if (_life.drafts.take<_FanboxCommentDraft>(_draftKey) case final kept?) {
      _draft.text = kept.draft.text;
      if (kept.draft.replyTo case final target?) {
        final life = _life;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && life == _life) ref.read(_replyingTo(widget.postId).notifier).to(target);
        });
      }
      if (kept.submission case final submission?) _follow(submission);
    }
    _draft.addListener(() => setState(() {}));
    AppLeaveGuards.add(this);
  }

  @override
  void dispose() {
    AppLeaveGuards.remove(this);
    _session.close();
    _submission?.removeListener(_submissionEnded);
    if (_hasDraft && !_discarded) {
      _life.drafts.keep<_FanboxCommentDraft>(_draftKey, (text: _draft.text, replyTo: _target), submission: _sendingShown ? _submission : null);
    }
    _draft.dispose();
    _input.dispose();
    super.dispose();
  }

  /// Another FANBOX session began: what was written, answered or sent in the
  /// last one is not this one's.
  void _startSession(FanboxSessionLife next) {
    _submission?.removeListener(_submissionEnded);
    _submission = null;
    _life = next;
    _target = null;
    _discarded = false;
    _allowPop = false;
    _sending = false;
    _draft.clear();
    if (mounted) setState(() {});
  }

  void _follow(DraftSubmission<_FanboxCommentDraft> submission) {
    _submission?.removeListener(_submissionEnded);
    _submission = submission..addListener(_submissionEnded);
  }

  /// A draft sent while shown here is done with; one that failed stays.
  void _submissionEnded() {
    final submission = _submission!..removeListener(_submissionEnded);
    _submission = null;
    if (!mounted) return;
    if (submission.succeeded && _shows(submission.draft)) {
      _draft.clear();
      ref.read(_replyingTo(widget.postId).notifier).to(null);
    }
    setState(() {});
  }

  @override
  Object? get guardedWork => _hasDraft && !_allowPop && !_sendingShown ? (_life, _draft.text, _target) : null;

  /// Asks whether to discard the draft.
  @override
  Future<bool> askLeave() async {
    final t = context.t;
    final discard = await showFrostConfirm(
      context: context,
      title: t.illust.comments.discardDraftTitle,
      message: t.illust.comments.discardDraftMessage,
      confirmLabel: t.illust.comments.discardDraft,
      cancelLabel: t.illust.comments.continueEditing,
    );
    return mounted && discard;
  }

  @override
  void leave() => setState(() {
    _discarded = true;
    _allowPop = true;
  });

  /// Sends the draft to the comment being answered. The draft and the target
  /// may change while it goes: only an input bar still holding what was sent
  /// is cleared, so newer text and another target stay.
  Future<void> _send() async {
    final text = _draft.text.trim();
    if (text.isEmpty || _sending || _sendingShown) return;
    // Taken now: the post may close, or the session change, while it goes.
    final life = _life;
    final postId = widget.postId;
    final reply = _replying;
    final scope = 'comments:$postId';
    final api = ref.read(fanboxApiProvider.future);
    final submission = life.drafts.submit<_FanboxCommentDraft>(_draftKey, (text: text, replyTo: reply));
    _follow(submission);
    _sending = true;
    final operation = ref.read(fanboxOperationProvider(scope).notifier);
    final success = await operation.run(() async {
      await (await api).addComment(postId: postId, body: text, rootCommentId: reply?.rootId, parentCommentId: reply?.parentId);
    });
    if (success) {
      submission.succeed();
    } else {
      submission.fail();
    }
    if (!mounted || life != _life) return;
    _sending = false;
    if (success) {
      ref.invalidate(fanboxCommentsProvider(postId));
    } else {
      FrostToast.error(fanboxError(context, ref.read(fanboxOperationProvider(scope)).error ?? StateError('')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final comments = ref.watch(fanboxCommentsProvider(widget.postId));
    // Watched before anything else, so a target restored while the comments
    // load is still there when they arrive.
    final reply = ref.watch(_replyingTo(widget.postId));
    if (!(comments.value?.canComment ?? false)) return const SizedBox.shrink();
    ref.listen(_replyingTo(widget.postId), (_, next) {
      if (next != null) _input.requestFocus();
    });
    final sending = ref.watch(fanboxOperationProvider('comments:${widget.postId}')).isLoading || _sendingShown;
    _target = reply;
    // Leaving with a draft asks first, as on a work's comments page; leaving
    // while it is being sent keeps it until the send ends.
    return PopScope(
      canPop: guardedWork == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || guardedWork == null) return;
        unawaited(
          askLeave().then((agreed) {
            if (!agreed || !mounted) return;
            leave();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) unawaited(Navigator.of(context).maybePop());
            });
          }),
        );
      },
      child: SafeArea(
        top: false,
        child: FrostContentColumn(
          maxWidth: FrostMetrics.readingMaxWidth,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: FrostGap.related),
            child: AppComposerBar(
              controller: _draft,
              focusNode: _input,
              placeholder: t.fanbox.commentHint,
              sendLabel: t.fanbox.send,
              sending: sending,
              onSend: _draft.text.trim().isNotEmpty && !sending ? () => unawaited(_send()) : null,
              replyLabel: reply == null ? null : '${t.fanbox.reply} ${reply.name}',
              onCancelReply: () => ref.read(_replyingTo(widget.postId).notifier).to(null),
            ),
          ),
        ),
      ),
    );
  }
}

// A creator offers few plans, and comments start well below the fold.
const _planRows = 2;
const _commentRows = 3;

const _planPlaceholder = FanboxPlan(
  id: '',
  creatorId: '',
  user: FanboxUser(id: '', name: 'Creator name'),
  title: 'A plan title',
  description: 'What supporters of this plan receive each month.',
  fee: 500,
);

/// A post's comment, like and reply included, to paint as bones.
FrostThreadItem _commentPlaceholder(Translations t) => FrostThreadItem(
  avatar: const FrostAvatar(semanticLabel: '', size: FrostAvatarSize.small),
  author: 'Sample reader',
  body: const FrostText('A comment of usual length', content: true),
  time: '2026-01-01',
  like: FrostThreadAction(icon: PivIcons.heart, label: t.fanbox.like, count: '0', onPressed: () {}),
  reply: FrostThreadAction(icon: PivIcons.messageCircle, label: t.fanbox.reply, onPressed: () {}),
);
