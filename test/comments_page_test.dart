import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/refresh/app_refresh.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/comments/logic/work_comments_source.dart';
import 'package:freepiv/features/comments/presentation/comment_thread_item.dart';
import 'package:freepiv/features/comments/presentation/work_comments_page.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:freepiv/ui/compositions/composer_bar.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:frost_ui/social.dart';
import 'package:go_router/go_router.dart';

import 'support/pilot_harness.dart';

/// Comments from [first]; sending goes through [send], deleting succeeds.
class _Comments extends WorkCommentsListSource {
  _Comments(this.first, {this.send}) : super(workType: CommentWorkType.illust, workId: 1);

  final Future<CommentPageResult> Function() first;
  final Future<Comment> Function(String text, int? parent)? send;

  /// What was sent: the text and the comment answered.
  final sent = <(String, int?)>[];
  final deleted = <int>[];

  /// While set, deleting waits for it.
  Completer<void>? deleteGate;

  @override
  Future<CommentPageResult> loadFirstPage() => first();

  @override
  Future<Comment> postOnServer({required String comment, int? stampId, int? parentCommentId}) {
    sent.add((comment, parentCommentId));
    return send!(comment, parentCommentId);
  }

  @override
  Future<void> deleteOnServer(Comment comment) async {
    await deleteGate?.future;
    deleted.add(comment.id);
  }
}

/// Sends that wait until the test answers them, in order.
class _Server {
  final pending = <Completer<Comment>>[];
  var _next = 100;

  Future<Comment> send(String text, int? parent) {
    final answer = Completer<Comment>();
    pending.add(answer);
    return answer.future;
  }

  /// Answers the oldest send with a comment of [text] by the signed-in user.
  void succeed(String text) => pending.removeAt(0).complete(_comment(_next++, text, user: _me()));

  void fail() => pending.removeAt(0).completeError(StateError('offline'));
}

class _Replies extends CommentRepliesListSource {
  _Replies(this.replies, int parent) : super(workType: CommentWorkType.illust, parentCommentId: parent);

  final List<Comment> replies;
  final deleted = <int>[];

  @override
  Future<CommentPageResult> loadFirstPage() async => CommentPageResult(comments: replies);

  @override
  Future<void> deleteOnServer(Comment comment) async => deleted.add(comment.id);
}

Future<void> _mount(
  WidgetTester tester,
  _Comments source, {
  Size size = desktopSize,
  double textScale = 1,
  CommentRepliesListSource Function(CommentWorkType workType, int parent)? replies,
  int? total = 10,
  Future<int?> Function(CommentWork work)? readTotal,
}) => mountPilotPage(
  tester,
  WorkCommentsPage(workType: CommentWorkType.illust, workId: 1, totalComments: total),
  size: size,
  textScale: textScale,
  overrides: {
    workCommentsSourceProvider: workCommentsSourceProvider.overrideWith((ref, _) => source),
    if (replies != null) commentRepliesSourceFactoryProvider: commentRepliesSourceFactoryProvider.overrideWithValue(replies),
    // No count is read from the API unless a test answers it.
    commentTotalReaderProvider: commentTotalReaderProvider.overrideWithValue(readTotal ?? (_) async => null),
  },
);

Comment _comment(int id, String text, {bool hasReplies = false, User? user}) {
  final sample = sampleComments(count: 1).single;
  return Comment(id: id, comment: text, date: sample.date, user: user ?? sample.user, hasReplies: hasReplies);
}

User _me() {
  final me = sampleAccount.user;
  return User(
    id: int.parse(me.id),
    name: me.name,
    account: me.account,
    profileImageUrls: const ProfileImageUrls(medium: ''),
  );
}

Comment _own() => _comment(sampleComments(count: 1).single.id, 'Mine', user: _me());

Finder get _field => find.descendant(of: find.byType(AppComposerBar), matching: find.byType(EditableText));

AppComposerBar _composer(WidgetTester tester) => tester.widget<AppComposerBar>(find.byType(AppComposerBar));

String _draft(WidgetTester tester) => tester.widget<EditableText>(_field).controller.text;

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_field, text);
  await tester.pump();
}

Future<void> _tapSend(WidgetTester tester) async {
  await tester.tap(
    find.descendant(of: find.byType(AppComposerBar), matching: find.byWidgetPredicate((widget) => widget is FrostButton && widget.label == t.common.send)),
  );
  await tester.pump();
}

FrostThreadItem _item(WidgetTester tester, String text) => tester
    .widgetList<FrostThread>(find.byType(FrostThread))
    .map((thread) => thread.item)
    .firstWhere((item) => (item.body as AppCommentBody).comment.comment == text);

Future<void> _reply(WidgetTester tester, String text) async {
  _item(tester, text).reply!.onPressed!();
  await settlePilot(tester);
}

Future<void> _deleteOwn(WidgetTester tester, String text) async {
  (_item(tester, text).contextMenu.whereType<FrostMenuAction>().single.onSelected)!();
  await settlePilot(tester);
  await tester.tap(find.text(t.illust.comments.delete).last);
  await settlePilot(tester);
}

String _count(int count) => t.illust.section.commentsWithCount(count: '$count');
void main() {
  testWidgets('threads show under the count; only one\'s own comment can be deleted', (tester) async {
    await _mount(tester, _Comments(() async => CommentPageResult(comments: [_own(), ...sampleComments(count: 3)])));
    expect(find.text(t.illust.section.commentsWithCount(count: '10')), findsOneWidget);
    expect(find.byType(FrostThread), findsNWidgets(4));
    final items = tester.widgetList<FrostThread>(find.byType(FrostThread)).map((thread) => thread.item).toList();
    expect(items.first.contextMenu, isNotEmpty, reason: 'the signed-in user\'s comment');
    expect(items.skip(1).every((item) => item.contextMenu.isEmpty), isTrue);
    expect(pixivAccountNotifier.value, isNotNull);
  });

  testWidgets('Load replies shows the replies; a deleted one goes; a refresh loads them afresh', (tester) async {
    final made = <_Replies>[];
    await _mount(
      tester,
      _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent', hasReplies: true)])),
      replies: (_, parent) {
        final source = _Replies([_comment(11, 'First reply', user: _me()), _comment(12, 'Second reply')], parent);
        made.add(source);
        return source;
      },
    );
    expect(find.text('First reply'), findsNothing);
    // Load replies sits under its comment, on the comment's text column, not at the avatar's edge.
    final loadStart = tester.getTopLeft(find.text(t.illust.comments.loadReplies)).dx;
    final parentText = tester.getTopLeft(find.text('Parent')).dx;
    final avatarStart = tester.getTopLeft(find.byType(FrostAvatar).first).dx;
    expect(parentText, greaterThan(avatarStart + 8));
    expect(loadStart, greaterThanOrEqualTo(parentText));
    expect(tester.getTopLeft(find.text(t.illust.comments.loadReplies)).dy, greaterThan(tester.getTopLeft(find.text('Parent')).dy));
    await tester.tap(find.text(t.illust.comments.loadReplies));
    await settlePilot(tester);
    expect(find.text('First reply'), findsOneWidget);
    expect(find.text('Second reply'), findsOneWidget);
    expect(find.text(t.illust.comments.loadReplies), findsNothing);

    final reply = tester.widgetList<FrostThread>(find.byType(FrostThread)).map((thread) => thread.item).firstWhere((item) => item.contextMenu.isNotEmpty);
    (reply.contextMenu.whereType<FrostMenuAction>().single.onSelected)!();
    await settlePilot(tester);
    await tester.tap(find.text(t.illust.comments.delete).last);
    await settlePilot(tester);
    expect(made.single.deleted, [11]);
    expect(find.text('First reply'), findsNothing);
    expect(find.text('Second reply'), findsOneWidget);

    await tester.widget<AppRefreshScope>(find.byType(AppRefreshScope)).onRefresh();
    await settlePilot(tester);
    expect(made, hasLength(2), reason: 'the refreshed thread has a new replies source');
    expect(find.text('Second reply'), findsNothing, reason: 'its replies wait for Load replies again');
    expect(find.text(t.illust.comments.loadReplies), findsOneWidget);
  });

  testWidgets('empty: the page invites the first comment and keeps the input bar', (tester) async {
    await _mount(tester, _Comments(() async => const CommentPageResult(comments: [])));
    expect(find.text(t.commentsPage.empty), findsOneWidget);
    expect(find.byType(AppComposerBar), findsOneWidget);
  });

  testWidgets('a failed send keeps the draft and says why', (tester) async {
    await _mount(tester, _Comments(() async => CommentPageResult(comments: sampleComments(count: 2)), send: (_, _) async => throw StateError('offline')));
    await tester.enterText(find.descendant(of: find.byType(AppComposerBar), matching: find.byType(EditableText)), 'A draft');
    await tester.pump();
    final send = tester.widgetList<FrostButton>(find.byType(FrostButton)).firstWhere((button) => button.label == t.common.send);
    send.onPressed!();
    await settlePilot(tester);
    expect(find.text('A draft'), findsOneWidget);
  });

  testWidgets('a first comment replaces the empty state and counts once; deleting it empties the list again', (tester) async {
    final server = _Server();
    final source = _Comments(() async => const CommentPageResult(comments: []), send: server.send);
    await _mount(tester, source, total: 0);
    expect(find.text(t.commentsPage.empty), findsOneWidget);
    expect(find.text(_count(0)), findsOneWidget);

    await _type(tester, 'Hello');
    await _tapSend(tester);
    await _tapSend(tester);
    expect(source.sent, [('Hello', null)], reason: 'a send still going is not asked again');
    expect(_composer(tester).sending, isTrue);
    server.succeed('Hello');
    await settlePilot(tester);
    expect(find.text(t.commentsPage.empty), findsNothing);
    expect(find.byType(FrostThread), findsOneWidget);
    expect(find.text(_count(1)), findsOneWidget);
    expect(_draft(tester), isEmpty);

    await _deleteOwn(tester, 'Hello');
    expect(source.deleted, [100]);
    expect(find.byType(FrostThread), findsNothing);
    expect(find.text(t.commentsPage.empty), findsOneWidget);
    expect(find.text(_count(0)), findsOneWidget);
  });

  testWidgets('a first reply to a comment without replies shows in its thread', (tester) async {
    final server = _Server();
    final source = _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent'), _comment(2, 'Other')]), send: server.send);
    await _mount(tester, source, replies: (_, parent) => _Replies([if (parent == 1) _comment(100, 'My reply', user: _me())], parent));
    expect(find.text(t.illust.comments.loadReplies), findsNothing);
    await _reply(tester, 'Parent');
    await _type(tester, 'My reply');
    await _tapSend(tester);
    server.succeed('My reply');
    await settlePilot(tester);
    expect(source.sent, [('My reply', 1)]);
    expect(find.text('My reply'), findsOneWidget, reason: 'the thread opened with the reply in it');
    expect(_composer(tester).replyLabel, isNull);
    expect(find.text(_count(11)), findsOneWidget, reason: 'a reply is a comment');
  });

  testWidgets('text typed while a comment sends stays, and so does another reply target', (tester) async {
    final server = _Server();
    final source = _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent'), _comment(2, 'Other')]), send: server.send);
    await _mount(tester, source);

    await _type(tester, 'A');
    await _tapSend(tester);
    await _type(tester, 'B');
    server.succeed('A');
    await settlePilot(tester);
    expect(_draft(tester), 'B', reason: 'the newer text stays');

    await _reply(tester, 'Parent');
    await _type(tester, 'C');
    await _tapSend(tester);
    await _reply(tester, 'Other');
    server.succeed('C');
    await settlePilot(tester);
    expect(source.sent.last, ('C', 1));
    expect(_draft(tester), 'C', reason: 'the draft now answers another comment');
    expect(_composer(tester).replyLabel, t.illust.comments.replyingTo(name: _comment(2, 'Other').user.name));
  });

  testWidgets('text edited back to what was sent is cleared with it', (tester) async {
    final server = _Server();
    final source = _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send);
    await _mount(tester, source);
    await _reply(tester, 'Parent');
    await _type(tester, 'D');
    await _tapSend(tester);
    await _type(tester, 'Dx');
    await _type(tester, 'D');
    server.succeed('D');
    await settlePilot(tester);
    expect(_draft(tester), isEmpty);
    expect(_composer(tester).replyLabel, isNull);
  });

  testWidgets('a failed send keeps the draft and its target, and a retry sends it', (tester) async {
    final server = _Server();
    final source = _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send);
    await _mount(tester, source);
    await _reply(tester, 'Parent');
    await _type(tester, 'E');
    await _tapSend(tester);
    server.fail();
    await settlePilot(tester);
    expect(_draft(tester), 'E');
    expect(_composer(tester).replyLabel, isNotNull);
    expect(find.text(_count(10)), findsOneWidget, reason: 'nothing was added');

    await _tapSend(tester);
    server.succeed('E');
    await settlePilot(tester);
    expect(source.sent, [('E', 1), ('E', 1)]);
    expect(_draft(tester), isEmpty);
    expect(find.text(_count(11)), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  group('a draft taken away by a navigation', () {
    Future<void> away(WidgetTester tester) async {
      GoRouter.of(tester.element(find.byType(WorkCommentsPage))).go('/elsewhere');
      await settlePilot(tester);
    }

    Future<void> back(WidgetTester tester) async {
      GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).go('/');
      await settlePilot(tester);
    }

    testWidgets('comes back with the comment it answers, and is never sent on its own', (tester) async {
      final server = _Server();
      final source = _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send);
      await _mount(tester, source);
      await _reply(tester, 'Parent');
      await _type(tester, 'Half written');
      await away(tester);
      await back(tester);
      expect(_draft(tester), 'Half written');
      expect(_composer(tester).replyLabel, t.illust.comments.replyingTo(name: _comment(1, 'Parent').user.name));
      expect(source.sent, isEmpty);
    });

    testWidgets('a comment sent as the page went does not come back as a draft', (tester) async {
      final server = _Server();
      final source = _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send);
      await _mount(tester, source);
      await _type(tester, 'On its way');
      await _tapSend(tester);
      await away(tester);
      server.succeed('On its way');
      await settlePilot(tester);
      await back(tester);
      expect(_draft(tester), isEmpty);
      expect(source.sent, [('On its way', null)]);
    });

    testWidgets('a comment still sending comes back waiting for its send, is not sent twice, and clears when it lands', (tester) async {
      final server = _Server();
      final source = _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send);
      await _mount(tester, source);
      await _reply(tester, 'Parent');
      await _type(tester, 'On its way');
      await _tapSend(tester);
      await away(tester);
      await back(tester);
      expect(_draft(tester), 'On its way');
      expect(_composer(tester).sending, isTrue);
      expect(_composer(tester).onSend, isNull, reason: 'it is being sent already');
      server.succeed('On its way');
      await settlePilot(tester);
      expect(_draft(tester), isEmpty);
      expect(_composer(tester).replyLabel, isNull);
      expect(source.sent, [('On its way', 1)]);
    });

    testWidgets('a comment whose send fails while it is back stays to be sent again', (tester) async {
      final server = _Server();
      final source = _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send);
      await _mount(tester, source);
      await _type(tester, 'On its way');
      await _tapSend(tester);
      await away(tester);
      await back(tester);
      server.fail();
      await settlePilot(tester);
      expect(_draft(tester), 'On its way');
      expect(_composer(tester).onSend, isNotNull);
      await _tapSend(tester);
      expect(source.sent, [('On its way', null), ('On its way', null)]);
    });

    testWidgets('Back while the comment sends leaves without asking, and the comment lands', (tester) async {
      final server = _Server();
      final source = _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send);
      await _mount(tester, source);
      await away(tester);
      unawaited(GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).push('/'));
      await settlePilot(tester);
      await _type(tester, 'On its way');
      await _tapSend(tester);
      await tester.binding.handlePopRoute();
      await settlePilot(tester);
      expect(find.text(t.illust.comments.discardDraftTitle), findsNothing);
      expect(find.byType(WorkCommentsPage), findsNothing);
      server.succeed('On its way');
      await settlePilot(tester);
      unawaited(GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).push('/'));
      await settlePilot(tester);
      expect(_draft(tester), isEmpty);
    });

    testWidgets('a draft discarded on purpose does not come back', (tester) async {
      await _mount(tester, _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')])));
      await _type(tester, 'Never mind');
      await tester.binding.handlePopRoute();
      await settlePilot(tester);
      await tester.tap(find.text(t.illust.comments.discardDraft).last);
      await settlePilot(tester);
      if (find.byType(WorkCommentsPage).evaluate().isNotEmpty) await away(tester);
      await back(tester);
      expect(_draft(tester), isEmpty);
    });
  });
  group('requests that outlast what they started from', () {
    ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(FrostApp)));
    int? shown(WidgetTester tester) => commentCountOf(container(tester).read(commentCountChangesProvider), (CommentWorkType.illust, 1), 10);
    void leave(WidgetTester tester) => GoRouter.of(tester.element(find.byType(WorkCommentsPage))).go('/elsewhere');

    testWidgets('a comment sent as another account takes over reads no count with that account', (tester) async {
      final server = _Server();
      var reads = 0;
      await _mount(
        tester,
        _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send),
        readTotal: (_) async {
          reads++;
          return 12;
        },
      );
      await _type(tester, 'Hello');
      await _tapSend(tester);
      pixivAccountNotifier.value = sampleSecondAccount;
      server.succeed('Hello');
      await settlePilot(tester);
      expect(tester.takeException(), isNull);
      expect(reads, 0);
    });

    testWidgets('closing the page while a comment sends still counts it, and says nothing failed', (tester) async {
      final server = _Server();
      await _mount(
        tester,
        _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send),
        readTotal: (_) async => 10,
      );
      await _type(tester, 'Hello');
      await _tapSend(tester);
      leave(tester);
      await settlePilot(tester);
      expect(find.byType(WorkCommentsPage), findsNothing);
      server.succeed('Hello');
      await settlePilot(tester);
      expect(tester.takeException(), isNull);
      expect(find.text(t.illust.comments.sendFailed), findsNothing);
      expect(shown(tester), 11, reason: 'a read that still says 10 does not undo the change');
    });

    testWidgets('closing the page while a comment is deleted counts it from the API', (tester) async {
      final source = _Comments(() async => CommentPageResult(comments: [_own()]))..deleteGate = Completer<void>();
      await _mount(tester, source, readTotal: (_) async => 9);
      (_item(tester, 'Mine').contextMenu.whereType<FrostMenuAction>().single.onSelected)!();
      await settlePilot(tester);
      await tester.tap(find.text(t.illust.comments.delete).last);
      await tester.pump();
      leave(tester);
      await settlePilot(tester);
      source.deleteGate!.complete();
      await settlePilot(tester);
      expect(tester.takeException(), isNull);
      expect(source.deleted, hasLength(1));
      expect(shown(tester), 9);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });

    testWidgets('a whole thread deleted counts what the API reads, not one', (tester) async {
      final source = _Comments(() async => CommentPageResult(comments: [_comment(_own().id, 'Mine', user: _me(), hasReplies: true)]));
      await _mount(tester, source, readTotal: (_) async => 6, replies: (_, parent) => _Replies(const [], parent));
      await _deleteOwn(tester, 'Mine');
      expect(find.text(_count(6)), findsOneWidget);
    });

    testWidgets('a comment posted while the first load is pending stays when that load arrives without it', (tester) async {
      final server = _Server();
      final first = Completer<CommentPageResult>();
      await _mount(tester, _Comments(() => first.future, send: server.send));
      await _type(tester, 'Early');
      await _tapSend(tester);
      server.succeed('Early');
      await settlePilot(tester);
      first.complete(CommentPageResult(comments: [_comment(1, 'Older')]));
      await settlePilot(tester);
      expect(find.text('Early'), findsOneWidget);
      expect(find.text('Older'), findsOneWidget);
    });

    testWidgets('a refresh that began before a post does not drop it, and a later one shows it once', (tester) async {
      final server = _Server();
      var reads = 0;
      final stale = Completer<CommentPageResult>();
      final source = _Comments(() {
        reads++;
        if (reads == 1) return Future.value(CommentPageResult(comments: [_comment(1, 'Older')]));
        if (reads == 2) return stale.future;
        return Future.value(
          CommentPageResult(
            comments: [
              _comment(100, 'Fresh', user: _me()),
              _comment(1, 'Older'),
            ],
          ),
        );
      }, send: server.send);
      await _mount(tester, source);
      unawaited(tester.widget<AppRefreshScope>(find.byType(AppRefreshScope)).onRefresh());
      await tester.pump();
      await _type(tester, 'Fresh');
      await _tapSend(tester);
      server.succeed('Fresh');
      await settlePilot(tester);
      stale.complete(CommentPageResult(comments: [_comment(1, 'Older')]));
      await settlePilot(tester);
      expect(find.text('Fresh'), findsOneWidget, reason: 'the stale read did not drop it');
      await tester.widget<AppRefreshScope>(find.byType(AppRefreshScope)).onRefresh();
      await settlePilot(tester);
      expect(find.text('Fresh'), findsOneWidget, reason: 'one comment, from the server now');
      expect(find.byType(FrostThread), findsNWidgets(2));
    });

    for (final (name, read) in [
      ('returns no replies yet', () async => const CommentPageResult(comments: [])),
      ('fails', () async => throw StateError('offline')),
    ]) {
      testWidgets('a first reply shows when reading its thread $name', (tester) async {
        final server = _Server();
        await _mount(
          tester,
          _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send),
          replies: (_, parent) => _ReadReplies(read, parent),
        );
        await _reply(tester, 'Parent');
        await _type(tester, 'My reply');
        await _tapSend(tester);
        server.succeed('My reply');
        await settlePilot(tester);
        expect(find.text('My reply'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a count read after a post shows what the API says', (tester) async {
      final server = _Server();
      await _mount(
        tester,
        _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send),
        readTotal: (_) async => 14,
      );
      await _type(tester, 'Hello');
      await _tapSend(tester);
      server.succeed('Hello');
      await settlePilot(tester);
      expect(find.text(_count(14)), findsOneWidget, reason: 'others commented meanwhile');
    });
  });
  group('comment counts', () {
    test('a change shows over the count it was made on until the API reports another, and never comes back', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      const work = (CommentWorkType.illust, 7);
      Map<CommentWork, CommentCountChange> changes() => container.read(commentCountChangesProvider);
      final counts = container.read(commentCountChangesProvider.notifier);
      counts.change(work, 3, 1);
      expect(commentCountOf(changes(), work, 3), 4);
      expect(commentCountOf(changes(), (CommentWorkType.novel, 7), 3), 3, reason: 'another work');
      counts
        ..change(work, 3, 1)
        ..change(work, 3, -1);
      expect(commentCountOf(changes(), work, 3), 4, reason: 're-entering with the same count');
      counts.observe(work, 4);
      expect(commentCountOf(changes(), work, 4), 4, reason: 'the API caught up');
      expect(commentCountOf(changes(), work, 3), 3, reason: 'a count back at its former number shows as reported');
      counts.settle(work, 3, 9, counts.change(work, 3, null)!);
      expect(commentCountOf(changes(), work, 3), 9, reason: 'a count read after the change');
      expect(counts.change(work, null, 1), isNull);
      expect(commentCountOf(changes(), work, null), isNull, reason: 'no count, nothing to add to');
    });

    test('reads for successive changes settle only on the read made after the latest, whatever order they return in', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      const work = (CommentWorkType.illust, 7);
      final counts = container.read(commentCountChangesProvider.notifier);
      final first = counts.change(work, 3, 1)!;
      final second = counts.change(work, 3, 1)!;
      counts.settle(work, 3, 12, second);
      counts.settle(work, 3, 11, first);
      expect(commentCountOf(container.read(commentCountChangesProvider), work, 3), 12, reason: 'the earlier read came back last');
      counts.settle(work, 3, 4, first);
      expect(commentCountOf(container.read(commentCountChangesProvider), work, 3), 12);
    });

    testWidgets('a count read returning after the account changed touches nothing', (tester) async {
      const work = (CommentWorkType.illust, 7);
      final container = ProviderContainer();
      final counts = container.read(commentCountChangesProvider.notifier);
      final change = counts.change(work, 3, 1)!;
      container.dispose();
      expect(() => counts.settle(work, 3, 9, change), returnsNormally);
      expect(counts.change(work, 3, 1), isNull);
    });

    testWidgets('two sends whose count reads return out of order show the later read', (tester) async {
      final server = _Server();
      final reads = <Completer<int?>>[];
      await _mount(
        tester,
        _Comments(() async => CommentPageResult(comments: [_comment(1, 'Parent')]), send: server.send),
        total: 10,
        readTotal: (_) {
          final read = Completer<int?>();
          reads.add(read);
          return read.future;
        },
      );
      await _type(tester, 'One');
      await _tapSend(tester);
      server.succeed('One');
      await settlePilot(tester);
      await _type(tester, 'Two');
      await _tapSend(tester);
      server.succeed('Two');
      await settlePilot(tester);
      expect(reads, hasLength(2));
      reads[1].complete(12);
      await settlePilot(tester);
      reads[0].complete(11);
      await settlePilot(tester);
      expect(find.text(_count(12)), findsOneWidget);
      expect(find.text(_count(11)), findsNothing);
    });

    testWidgets('a posted then deleted comment stays gone after a refresh that never returned it', (tester) async {
      final server = _Server();
      final source = _Comments(() async => const CommentPageResult(comments: []), send: server.send);
      await _mount(tester, source);
      await _type(tester, 'Hello');
      await _tapSend(tester);
      server.succeed('Hello');
      await settlePilot(tester);
      expect(find.text('Hello'), findsOneWidget);
      await source.deleteComment(_comment(100, 'Hello', user: _me()));
      await settlePilot(tester);
      expect(find.text('Hello'), findsNothing);
      await source.refresh(true);
      await settlePilot(tester);
      expect(find.text('Hello'), findsNothing);
    });

    testWidgets('the detail preview shows the change and opens the comments page with the API count', (tester) async {
      const work = (CommentWorkType.illust, 1);
      await mountPilotPage(
        tester,
        Consumer(
          builder: (context, ref, _) => Column(
            children: [
              FrostButton(label: 'add', onPressed: () => ref.read(commentCountChangesProvider.notifier).change(work, 10, 1)),
              AppCommentsPreview(
                work: work,
                value: AsyncData(CommentPageResult(comments: sampleComments(count: 2))),
                total: 10,
                onRetry: () {},
                location: '/comments',
              ),
            ],
          ),
        ),
      );
      expect(find.text(t.illust.section.commentsWithCount(count: 10)), findsOneWidget);
      await tester.tap(find.text('add'));
      await settlePilot(tester);
      expect(find.text(t.illust.section.commentsWithCount(count: 11)), findsOneWidget);
      expect(find.text(t.illustDetail.allComments(count: 11)), findsOneWidget);
    });
  });
  testWidgets('loading shows rows at their size; the input bar and long names fit a phone at double text size', (tester) async {
    final never = Completer<CommentPageResult>();
    await _mount(tester, _Comments(() => never.future), size: phoneSize, textScale: 2);
    expect(find.byType(AppCommentRowsSkeleton), findsOneWidget);
    expectNoLayoutErrors(tester);
    await _mount(
      tester,
      _Comments(
        () async => CommentPageResult(
          comments: [
            Comment(
              id: 1,
              comment: longText,
              date: '2026-11-01T10:00:00+09:00',
              user: const User(
                id: 9,
                name: longText,
                account: longText,
                profileImageUrls: ProfileImageUrls(medium: ''),
              ),
              hasReplies: false,
            ),
          ],
        ),
      ),
      size: phoneSize,
      textScale: 2,
    );
    expectNoLayoutErrors(tester);
  });

  test('the comment strings exist in all four languages', () => expectLocalesComplete(['commentsPage', 'illust']));
}

/// Replies read through [read], which may lag behind or fail.
class _ReadReplies extends CommentRepliesListSource {
  _ReadReplies(this.read, int parent) : super(workType: CommentWorkType.illust, parentCommentId: parent);

  final Future<CommentPageResult> Function() read;

  @override
  Future<CommentPageResult> loadFirstPage() => read();
}
