import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/app/drafts.dart';
import 'package:freepiv/app/frost_config.dart';
import 'package:freepiv/app/router/leave_guards.dart';
import 'package:freepiv/app/refresh/app_refresh.dart';
import 'package:freepiv/core/core.dart';
import 'package:freepiv/features/comments/domain/pixiv_comment_assets.dart';
import 'package:freepiv/features/comments/logic/work_comments_source.dart';
import 'package:freepiv/features/comments/presentation/comment_thread_item.dart';
import 'package:freepiv/features/illust/logic/illust_detail_logic.dart';
import 'package:freepiv/features/novel/logic/novel_detail_logic.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/ui/compositions/composer_bar.dart';
import 'package:frost_data/frost_data.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:frost_ui/social.dart';

/// A work's comments in a centred reading column:
/// threads with their replies in a light block, the signed-in user's own
/// comments deletable from their menu, and the input bar at the bottom.
/// Leaving with a draft asks whether to keep editing or discard it.
class WorkCommentsPage extends ConsumerStatefulWidget {
  const WorkCommentsPage({required this.workType, required this.workId, this.totalComments, super.key});

  final CommentWorkType workType;
  final int workId;
  final int? totalComments;

  @override
  ConsumerState<WorkCommentsPage> createState() => _WorkCommentsPageState();
}

/// A comment not yet sent, with the comment it answers.
typedef _CommentDraft = ({String text, Comment? replyTo});

class _WorkCommentsPageState extends ConsumerState<WorkCommentsPage> implements AppLeaveGuard {
  late final _keep = ref.listenManual(workCommentsSourceProvider((widget.workType, widget.workId)), (_, _) {});
  WorkCommentsListSource get _source => _keep.read();
  final _replies = <int, CommentRepliesListSource>{};

  /// Reply sources a refresh replaced, until their threads take over what was
  /// posted and deleted in them.
  final _carried = <int, CommentRepliesListSource>{};

  /// Comments answered here for the first time: the loaded list still says
  /// they have no replies until it is refreshed.
  final _repliedTo = <int>{};
  final _draft = TextEditingController();
  final _input = FocusNode();
  Comment? _replyingTo;
  bool _sending = false;
  bool _allowPop = false;

  /// The draft was discarded on purpose; nothing is kept for later.
  bool _discarded = false;

  /// The send of a draft this page shows, its own or one a page before it
  /// started; null once it has ended.
  DraftSubmission<_CommentDraft>? _submission;

  late final AppDrafts _drafts = ref.read(appDraftsProvider);
  late final Object _draftKey = (#workComments, widget.workType, widget.workId);

  @override
  void initState() {
    super.initState();
    _keep;
    // A draft this page held when a navigation took it away comes back.
    if (_drafts.take<_CommentDraft>(_draftKey) case final kept?) {
      _draft.text = kept.draft.text;
      _replyingTo = kept.draft.replyTo;
      if (kept.submission case final submission?) _follow(submission);
    }
    _draft.addListener(() => setState(() {}));
    AppLeaveGuards.add(this);
  }

  @override
  void dispose() {
    AppLeaveGuards.remove(this);
    _submission?.removeListener(_submissionEnded);
    if (_hasDraft && !_discarded) {
      _drafts.keep<_CommentDraft>(_draftKey, (text: _draft.text, replyTo: _replyingTo), submission: _sendingShown ? _submission : null);
    }
    _keep.close();
    for (final source in _replies.values) {
      source.dispose();
    }
    _draft.dispose();
    _input.dispose();
    super.dispose();
  }

  bool get _hasDraft => _draft.text.trim().isNotEmpty;

  /// Whether [draft] is what the page shows now.
  bool _shows(_CommentDraft draft) => draft.text.trim() == _draft.text.trim() && draft.replyTo?.id == _replyingTo?.id;

  /// The draft shown is being sent: it is not sent again, and leaving does
  /// not lose it.
  bool get _sendingShown => _submission != null && _submission!.pending && _shows(_submission!.draft);

  void _follow(DraftSubmission<_CommentDraft> submission) {
    _submission?.removeListener(_submissionEnded);
    _submission = submission..addListener(_submissionEnded);
  }

  /// A draft sent while shown here is done with; one that failed stays.
  void _submissionEnded() {
    final submission = _submission!..removeListener(_submissionEnded);
    _submission = null;
    if (!mounted) return;
    setState(() {
      if (submission.succeeded && _shows(submission.draft)) {
        _draft.clear();
        _replyingTo = null;
      }
    });
  }

  bool _hasThread(Comment comment) => comment.hasReplies || _repliedTo.contains(comment.id);

  CommentRepliesListSource _repliesOf(Comment comment) => _replies.putIfAbsent(comment.id, () {
    final source = ref.read(commentRepliesSourceFactoryProvider)(widget.workType, comment.id);
    // Replies posted and deleted here outlast the refresh that replaced their source.
    if (_carried.remove(comment.id) case final previous?) source.carryLocalEdits(previous);
    return source;
  });

  /// The detail page's comment preview shows the change.
  void _syncDetail() => switch (widget.workType) {
    CommentWorkType.illust => ref.invalidate(illustCommentsProvider(widget.workId)),
    CommentWorkType.novel => ref.invalidate(novelCommentsProvider(widget.workId)),
  };

  @override
  Object? get guardedWork => _hasDraft && !_allowPop && !_sendingShown ? (_draft.text, _replyingTo?.id) : null;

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

  Future<void> _confirmDiscard() async {
    if (!await askLeave() || !mounted) return;
    leave();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(Navigator.of(context).maybePop());
    });
  }

  /// Sends [text] or a stamp to the comment being answered. The draft and the
  /// reply target may change while it goes: only a composer still holding
  /// what was sent is cleared, so newer text and another target stay.
  Future<void> _send({String? text, int? stampId}) async {
    if (_sending || (text != null && _sendingShown)) return;
    final parent = _replyingTo;
    final submission = text == null ? null : _drafts.submit<_CommentDraft>(_draftKey, (text: text, replyTo: parent));
    if (submission != null) _follow(submission);
    final source = _source;
    // What the count needs is taken now: it changes even when the page has
    // closed meanwhile.
    final recount = _recounter();
    setState(() => _sending = true);
    final Comment added;
    try {
      added = await source.addComment(comment: text ?? '', stampId: stampId, parentCommentId: parent?.id);
    } catch (error) {
      // The draft stays for another try.
      submission?.fail();
      if (mounted) {
        setState(() => _sending = false);
        toastErrorWithCause(t.illust.comments.sendFailed, error);
      }
      return;
    }
    recount(1);
    // The draft is done with wherever it is shown or kept now.
    submission?.succeed();
    if (!mounted) return;
    if (parent != null) {
      // A first reply gives its comment a thread, open with the reply in it;
      // the reply shows whatever reading the thread returns.
      _repliedTo.add(parent.id);
      final replies = _repliesOf(parent)..prependReply(added);
      if (!replies.initialized && !replies.busy) unawaited(replies.refresh(true));
    }
    _syncDetail();
    setState(() => _sending = false);
  }

  Future<void> _delete(Comment comment, CommentRepliesListSource? replies) async {
    final t = context.t;
    final confirmed = await showFrostConfirm(context: context, title: t.illust.comments.deleteConfirm, confirmLabel: t.illust.comments.delete);
    if (!mounted || !confirmed) return;
    // A deleted thread may take its replies with it: only the API can say
    // how many comments are left.
    final recount = _recounter();
    final thread = replies == null && _hasThread(comment);
    final source = _source;
    try {
      await (replies == null ? source.deleteComment(comment) : replies.deleteComment(comment));
    } catch (error) {
      if (mounted) toastErrorWithCause(t.illust.comments.deleteFailed, error);
      return;
    }
    recount(thread ? null : -1);
    if (!mounted) return;
    _syncDetail();
    if (_replyingTo?.id == comment.id) setState(() => _replyingTo = null);
  }

  /// Changes the count shown by [delta] comments, or by none when it cannot
  /// tell, then settles it on the count the API reads afterwards. Everything
  /// it needs is taken when it is made, so it works after the page closes.
  void Function(int? delta) _recounter() {
    final work = (widget.workType, widget.workId);
    final reported = widget.totalComments;
    final counts = ref.read(commentCountChangesProvider.notifier);
    final account = pixivAccountNotifier.value?.user.id;
    final read = ref.read(commentTotalReaderProvider);
    return (delta) {
      final change = counts.change(work, reported, delta);
      if (change == null) return;
      // The count is read with the account that made the change, never with
      // one that took over since.
      if (pixivAccountNotifier.value?.user.id != account) return;
      unawaited(
        read(work).then((total) {
          // The same count as before is a read that may not show the change yet.
          if (total != null && total != reported) counts.settle(work, reported, total, change);
        }, onError: (Object _) {}),
      );
    };
  }

  /// Reloads the comments; every thread's replies load afresh after it.
  Future<bool> _refresh() async {
    final stale = [..._replies.values];
    _carried.addAll(_replies);
    _replies.clear();
    setState(() {});
    // The old sources go once no thread is built from them any more.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final source in stale) {
        source.dispose();
      }
    });
    return _source.refresh(false);
  }

  void _reply(Comment comment) {
    setState(() => _replyingTo = comment);
    _input.requestFocus();
  }

  void _insertEmoji(PixivCommentAsset asset) {
    final token = '(${asset.name})';
    final value = _draft.value;
    final selection = value.selection;
    final start = selection.isValid ? math.min(selection.start, selection.end) : value.text.length;
    final end = selection.isValid ? math.max(selection.start, selection.end) : value.text.length;
    _draft.value = value.copyWith(
      text: value.text.replaceRange(start, end, token),
      selection: TextSelection.collapsed(offset: start + token.length),
      composing: TextRange.empty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final total = watchCommentCount(ref, (widget.workType, widget.workId), widget.totalComments);
    final me = int.tryParse(pixivAccountNotifier.value?.user.id ?? '');
    final canPost = widget.workType.supportsPosting;
    return PopScope(
      // Leaving while the draft is being sent keeps it until the send ends.
      canPop: guardedWork == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && guardedWork != null) unawaited(_confirmDiscard());
      },
      child: FutureBuilder(
        future: pixivCommentAssets,
        builder: (context, snapshot) {
          final assets = snapshot.data ?? PixivCommentAssets.empty;
          FrostThread thread(Comment comment, {CommentRepliesListSource? parentReplies}) {
            final replies = _hasThread(comment) && parentReplies == null ? _repliesOf(comment) : null;
            return FrostThread(
              item: appCommentItem(
                context,
                comment,
                assets: assets,
                onReply: canPost && parentReplies == null ? () => _reply(comment) : null,
                onDelete: comment.user.id == me ? () => unawaited(_delete(comment, parentReplies)) : null,
                // Loading the replies sits in the comment's footer, on its text column.
                actions: replies == null ? null : _RepliesFooter.of(context, replies),
              ),
              replies: [
                if (replies != null)
                  for (final reply in replies.items) thread(reply, parentReplies: replies),
              ],
            );
          }

          return AppRefreshScope(
            onRefresh: _refresh,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FrostPinnedChrome(
                    chrome: FrostContentColumn(
                      maxWidth: FrostMetrics.readingMaxWidth,
                      child: FrostPageHeader(
                        title: FrostText(total == null ? t.illust.section.comments : t.illust.section.commentsWithCount(count: formatCount(total))),
                      ),
                    ),
                    body: FrostRefreshView(
                      onRefresh: _refresh,
                      builder: (context, physics, locators) => FrostLoadingScrollView(
                        physics: physics,
                        slivers: [
                          const FrostChromeSpacer(),
                          ?locators.sliverHeader,
                          FrostSliverContentColumn(
                            maxWidth: FrostMetrics.readingMaxWidth,
                            sliver: FrostSliverDataList<Comment>(
                              source: _source,
                              firstLoadSkeleton: const AppCommentRowsSkeleton(),
                              empty: FrostEmptyState(icon: PivIcons.messageCircle, title: t.commentsPage.empty),
                              itemBuilder: (context, comment, index) {
                                if (!_hasThread(comment)) return thread(comment);
                                // The thread follows its replies as they load and change.
                                final replies = _repliesOf(comment);
                                return StreamBuilder(stream: replies.rebuild, builder: (context, _) => thread(comment));
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (canPost)
                  SafeArea(
                    top: false,
                    child: FrostContentColumn(
                      maxWidth: FrostMetrics.readingMaxWidth,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: FrostGap.related),
                        child: AppComposerBar(
                          controller: _draft,
                          focusNode: _input,
                          placeholder: switch (_replyingTo) {
                            final parent? => t.illust.comments.replyInputHint(name: parent.user.name),
                            null => t.illust.comments.inputHint,
                          },
                          sendLabel: t.common.send,
                          sending: _sending || _sendingShown,
                          onSend: _hasDraft && !_sending && !_sendingShown ? () => unawaited(_send(text: _draft.text.trim())) : null,
                          replyLabel: switch (_replyingTo) {
                            final parent? => t.illust.comments.replyingTo(name: parent.user.name),
                            null => null,
                          },
                          onCancelReply: () => setState(() => _replyingTo = null),
                          emojiLabel: t.illust.comments.emoji,
                          emojiPanel: assets.emojis.isEmpty
                              ? null
                              : (context, close) => _AssetGrid(assets: assets.emojis, extent: _AssetGrid.emojiExtent, onSelected: _insertEmoji),
                          stampLabel: t.illust.comments.stamp,
                          stampPanel: assets.stamps.isEmpty
                              ? null
                              : (context, close) => _AssetGrid(
                                  assets: assets.stamps,
                                  extent: _AssetGrid.stampExtent,
                                  onSelected: (asset) {
                                    close();
                                    if (int.tryParse(asset.name) case final id?) unawaited(_send(stampId: id));
                                  },
                                ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Loads a comment's replies into its thread, then more of them: a compact
/// action in the comment's footer, so it lines up with the comment's text.
abstract final class _RepliesFooter {
  /// The footer action for [source], or null once every reply is shown.
  static Widget? of(BuildContext context, CommentRepliesListSource source) {
    final t = context.t;
    final String label;
    if (source.lastError != null) {
      label = t.common.retry;
    } else if (!source.initialized) {
      label = t.illust.comments.loadReplies;
    } else if (source.hasMore) {
      label = t.illust.comments.loadMoreReplies;
    } else {
      return null;
    }
    return FrostButton.quiet(
      key: const ValueKey('comment-replies-action'),
      label: label,
      edgeAlignment: FrostButtonEdgeAlignment.start,
      size: FrostControlSize.compact,
      state: source.busy ? const FrostActionState.running() : FrostActionState.idle,
      onPressed: source.busy ? null : () => unawaited(source.initialized ? source.loadMore() : source.refresh(true)),
    );
  }
}

/// The emoji or stamp picker.
class _AssetGrid extends StatelessWidget {
  const _AssetGrid({required this.assets, required this.extent, required this.onSelected});

  final List<PixivCommentAsset> assets;
  final double extent;
  final ValueChanged<PixivCommentAsset> onSelected;

  static const emojiExtent = 32.0;
  static const stampExtent = 64.0;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: FrostGap.inline,
    runSpacing: FrostGap.inline,
    children: [
      for (final asset in assets)
        Semantics(
          button: true,
          label: asset.name,
          excludeSemantics: true,
          child: FrostClickSurface(
            onPressed: () => onSelected(asset),
            child: Padding(
              padding: const EdgeInsets.all(FrostGap.inline),
              child: Image.asset(asset.path, width: extent, height: extent, filterQuality: FilterQuality.medium),
            ),
          ),
        ),
    ],
  );
}
