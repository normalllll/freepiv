import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/api.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show visibleForOverriding;
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:frost_data/frost_data.dart';

enum CommentWorkType { illust, novel }

extension CommentWorkTypeX on CommentWorkType {
  bool get supportsPosting => true;
}

/// The comments page's list for a work, kept while the page is open.
final workCommentsSourceProvider = Provider.autoDispose.family<WorkCommentsListSource, (CommentWorkType, int)>((ref, work) {
  final source = WorkCommentsListSource(workType: work.$1, workId: work.$2);
  ref.onDispose(source.dispose);
  return source;
});

/// Makes the list of one comment's replies; the comments page owns each one.
final commentRepliesSourceFactoryProvider = Provider<CommentRepliesListSource Function(CommentWorkType workType, int parentCommentId)>(
  (ref) =>
      (workType, parentCommentId) => CommentRepliesListSource(workType: workType, parentCommentId: parentCommentId),
);

class WorkCommentsListSource extends FrostCursorListSource<Comment, CommentPageResult> with _LocalCommentEdits {
  WorkCommentsListSource({required this.workType, required this.workId});

  final CommentWorkType workType;
  final int workId;

  @override
  Future<CommentPageResult> loadFirstPage() {
    return switch (workType) {
      CommentWorkType.illust => pixivApi.getIllustCommentPage(illustId: workId),
      CommentWorkType.novel => pixivApi.getNovelCommentPage(novelId: workId),
    };
  }

  @override
  Future<CommentPageResult> loadNextPage(String nextUrl) {
    return pixivApi.getNextCommentPage(url: nextUrl);
  }

  @override
  String? nextUrlFromPage(CommentPageResult page) {
    return page.nextUrl;
  }

  @override
  List<Comment> itemsFromPage(CommentPageResult page) {
    return page.comments;
  }

  /// Posts a comment or, with [parentCommentId], a reply. A comment shows at
  /// the top of the list at once; a reply is its thread's to show.
  Future<Comment> addComment({required String comment, int? stampId, int? parentCommentId}) async {
    final added = await postOnServer(comment: comment, stampId: stampId, parentCommentId: parentCommentId);
    if (parentCommentId == null) _prepend(added);
    return added;
  }

  /// Posts on Pixiv; [addComment] shows the result.
  @visibleForOverriding
  Future<Comment> postOnServer({required String comment, int? stampId, int? parentCommentId}) async {
    final options = CommentAddOptions(comment: comment, stampId: stampId, parentCommentId: parentCommentId);
    final result = switch (workType) {
      CommentWorkType.illust => await pixivApi.postIllustCommentAdd(illustId: workId, options: options),
      CommentWorkType.novel => await pixivApi.postNovelCommentAdd(novelId: workId, options: options),
    };
    return result.comment;
  }

  Future<void> deleteComment(Comment comment) async {
    await deleteOnServer(comment);
    _remove(comment);
  }

  /// Deletes the comment on Pixiv; the list drops it afterwards.
  @visibleForOverriding
  Future<void> deleteOnServer(Comment comment) => switch (workType) {
    CommentWorkType.illust => pixivApi.postIllustCommentDelete(commentId: comment.id),
    CommentWorkType.novel => pixivApi.postNovelCommentDelete(commentId: comment.id),
  };
}

class CommentRepliesListSource extends FrostCursorListSource<Comment, CommentPageResult> with _LocalCommentEdits {
  CommentRepliesListSource({required this.workType, required this.parentCommentId});

  final CommentWorkType workType;
  final int parentCommentId;

  @override
  Future<CommentPageResult> loadFirstPage() {
    return switch (workType) {
      CommentWorkType.illust => pixivApi.getIllustCommentReplyPage(commentId: parentCommentId),
      CommentWorkType.novel => pixivApi.getNovelCommentReplyPage(commentId: parentCommentId),
    };
  }

  @override
  Future<CommentPageResult> loadNextPage(String nextUrl) {
    return pixivApi.getNextCommentPage(url: nextUrl);
  }

  @override
  String? nextUrlFromPage(CommentPageResult page) {
    return page.nextUrl;
  }

  @override
  List<Comment> itemsFromPage(CommentPageResult page) {
    return page.comments;
  }

  /// Shows a reply posted here, loaded or not, until a load returns it.
  void prependReply(Comment comment) => _prepend(comment);

  /// Takes over the replies posted and deleted in [previous], a source this
  /// one replaces.
  void carryLocalEdits(CommentRepliesListSource previous) {
    for (final comment in previous._added.reversed) {
      _prepend(comment);
    }
    for (final id in previous._removed) {
      _removed.add(id);
    }
  }

  Future<void> deleteComment(Comment comment) async {
    await deleteOnServer(comment);
    _remove(comment);
  }

  /// Deletes the reply on Pixiv; the list drops it afterwards.
  @visibleForOverriding
  Future<void> deleteOnServer(Comment comment) => switch (workType) {
    CommentWorkType.illust => pixivApi.postIllustCommentDelete(commentId: comment.id),
    CommentWorkType.novel => pixivApi.postNovelCommentDelete(commentId: comment.id),
  };
}

/// Comments posted or deleted here, reconciled with the loaded pages by id.
/// A posted comment shows until a load returns it, and a deleted one stays
/// hidden until a load no longer returns it, so a read that started before
/// the change, or a server slow to show it, neither drops a post nor brings a
/// deleted comment back. The loaded pages themselves only change by loading.
mixin _LocalCommentEdits on FrostListSource<Comment> {
  final List<Comment> _added = [];
  final Set<int> _removed = {};

  @override
  UnmodifiableListView<Comment> get items {
    final loaded = super.items;
    if (_added.isEmpty && _removed.isEmpty) return loaded;
    final loadedIds = {for (final comment in loaded) comment.id};
    return UnmodifiableListView([
      for (final comment in _added)
        if (!_removed.contains(comment.id) && !loadedIds.contains(comment.id)) comment,
      for (final comment in loaded)
        if (!_removed.contains(comment.id)) comment,
    ]);
  }

  /// The phase of what is shown: a first comment posted into an empty list
  /// is content, and deleting the last one shown leaves the list empty.
  @override
  FrostLoadPhase get phase {
    final loaded = super.phase;
    if (_added.isEmpty && _removed.isEmpty) return loaded;
    return switch (loaded) {
      FrostLoadPhase.empty when items.isNotEmpty => FrostLoadPhase.content,
      FrostLoadPhase.content when items.isEmpty && !hasMore => FrostLoadPhase.empty,
      _ => loaded,
    };
  }

  void _prepend(Comment comment) {
    _added
      ..removeWhere((added) => added.id == comment.id)
      ..insert(0, comment);
    _removed.remove(comment.id);
    notifyDataChanged();
  }

  void _remove(Comment comment) {
    // A deleted post must not come back once a load stops returning it.
    _added.removeWhere((added) => added.id == comment.id);
    _removed.add(comment.id);
    notifyDataChanged();
  }

  @override
  Future<bool> refresh([bool notifyStateChanged = false]) async {
    final refreshed = await super.refresh(notifyStateChanged);
    if (refreshed) {
      final loadedIds = {for (final comment in super.items) comment.id};
      _added.removeWhere((comment) => loadedIds.contains(comment.id));
      _removed.removeWhere((id) => !loadedIds.contains(id));
      notifyDataChanged();
    }
    return refreshed;
  }
}

/// A work whose comments are counted: its type and id.
typedef CommentWork = (CommentWorkType, int);

/// One work's comment count as changed here: the count the API reported
/// when the change was made, and the count to show instead.
typedef CommentCountChange = ({int reported, int count});

/// Reads a work's comment count from the API.
final commentTotalReaderProvider = Provider<Future<int?> Function(CommentWork work)>(
  (ref) =>
      (work) async => switch (work.$1) {
        CommentWorkType.illust => (await pixivApi.getIllustDetail(illustId: work.$2)).illust.totalComments,
        CommentWorkType.novel => (await pixivApi.getNovelDetail(novelId: work.$2)).novel.totalComments,
      },
);

/// The comment counts this app changed by posting and deleting. While the
/// API still reports the count a change was made on, the changed count shows
/// instead; once any other count is reported the change is forgotten, so a
/// count that later returns to its former number shows as reported.
final commentCountChangesProvider = NotifierProvider<CommentCountChanges, Map<CommentWork, CommentCountChange>>(CommentCountChanges.new);

class CommentCountChanges extends Notifier<Map<CommentWork, CommentCountChange>> {
  /// The latest change made to each work; a read made for an earlier change
  /// may predate a later one and is not settled on.
  final Map<CommentWork, int> _changes = {};

  @override
  Map<CommentWork, CommentCountChange> build() => const {};

  /// Records a change to [work] made while the API reports [reported]: adds
  /// [delta] to the count shown, or nothing when the change cannot tell.
  /// Returns the change for [settle]; null without a reported count.
  int? change(CommentWork work, int? reported, int? delta) {
    if (reported == null || !ref.mounted) return null;
    final change = (_changes[work] ?? 0) + 1;
    _changes[work] = change;
    if (delta != null) {
      final shown = commentCountOf(state, work, reported)!;
      _set(work, reported, math.max(0, shown + delta));
    }
    return change;
  }

  /// Shows [count], read from the API after [change], while it still reports
  /// [reported] elsewhere. A read for a change since followed by another is
  /// ignored, whichever order the reads return in.
  void settle(CommentWork work, int? reported, int count, int change) {
    if (reported == null || !ref.mounted || _changes[work] != change) return;
    _set(work, reported, count);
  }

  /// Forgets the change to [work] when the API now reports something other
  /// than the count it was made on.
  void observe(CommentWork work, int? reported) {
    if (reported == null || !ref.mounted) return;
    final change = state[work];
    if (change == null || change.reported == reported) return;
    state = Map.unmodifiable({...state}..remove(work));
  }

  void _set(CommentWork work, int reported, int count) => state = Map.unmodifiable({...state, work: (reported: reported, count: count)});
}

/// The count to show for [work] given the API's [reported] count and the
/// recorded [changes].
int? commentCountOf(Map<CommentWork, CommentCountChange> changes, CommentWork work, int? reported) {
  if (reported == null) return null;
  final change = changes[work];
  return change != null && change.reported == reported ? change.count : reported;
}

/// The count to show for [work], forgetting a recorded change once the API
/// reports another count.
int? watchCommentCount(WidgetRef ref, CommentWork work, int? reported) {
  final changes = ref.watch(commentCountChangesProvider);
  if (changes[work] case final change? when reported != null && change.reported != reported) {
    final counts = ref.read(commentCountChangesProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) => counts.observe(work, reported));
  }
  return commentCountOf(changes, work, reported);
}
