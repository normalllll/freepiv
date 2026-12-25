import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/router/app_route.dart';
import 'package:freepiv/core/utils/text_format.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/dev/sample_images.dart';
import 'package:freepiv/features/fanbox/logic.dart';
import 'package:freepiv/features/fanbox/fanbox_plans.dart';
import 'package:freepiv/features/fanbox/post_page.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/shared/widgets/original_image_viewer_page.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/error.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/fanbox.dart';
import 'package:freepiv/ui/compositions/composer_bar.dart';
import 'package:freepiv/ui/compositions/fanbox_image.dart';
import 'package:frost_ui/frost_ui.dart';
import 'package:frost_ui/social.dart';
import 'package:go_router/go_router.dart';

import 'support/pilot_harness.dart';

Future<void> _mount(
  WidgetTester tester, {
  String postId = '5000',
  Future<FanboxPost> Function(String id)? load,
  FanboxPost? summary,
  Size size = desktopSize,
  double textScale = 1,
  FanboxApi? api,
  bool canComment = true,
  Map<Object, Override> overrides = const {},
}) => mountPilotPage(
  tester,
  FanboxPostDetailPage(postId: postId, summary: summary),
  size: size,
  textScale: textScale,
  overrides: {
    if (load != null) fanboxPostProvider: fanboxPostProvider.overrideWith((ref, id) => load(id)),
    if (api != null) fanboxApiProvider: fanboxApiProvider.overrideWith((ref) async => api),
    if (!canComment) fanboxCommentsProvider: fanboxCommentsProvider.overrideWith2((_) => _ClosedComments()),
    ...overrides,
  },
);

/// The sample comments on a post that takes no new ones.
class _ClosedComments extends SampleFanboxComments {
  @override
  Future<FanboxCommentPage> build(String postId) async {
    final page = await super.build(postId);
    return FanboxCommentPage(comments: page.comments, canComment: false);
  }
}

/// Comments that wait until the test answers them, in order.
class _CommentApi implements FanboxApi {
  final sent = <(String, String?)>[];
  final pending = <Completer<void>>[];

  @override
  Future<void> addComment({required String postId, required String body, String? rootCommentId, String? parentCommentId}) {
    sent.add((body, parentCommentId));
    final answer = Completer<void>();
    pending.add(answer);
    return answer.future;
  }

  void succeed() => pending.removeAt(0).complete();

  void fail() => pending.removeAt(0).completeError(StateError('offline'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Saved extends FanboxSavedPosts {
  @override
  Future<Map<String, FanboxSavedPost>> build() async => {'5000': const FanboxSavedPost(title: 'Saved', creatorId: 'creator', creatorName: 'Creator')};
}

/// A FANBOX session the test switches, as signing in as someone else does.
class _Session extends FanboxSession {
  @override
  Future<String?> build() async => 'first';

  void switchTo(String? session) => state = AsyncData(session);
}

Map<Object, Override> get _switchable => {fanboxSessionProvider: fanboxSessionProvider.overrideWith(_Session.new)};

Future<void> _switchSession(WidgetTester tester, String? session) async {
  (ProviderScope.containerOf(tester.element(find.byType(FrostApp))).read(fanboxSessionProvider.notifier) as _Session).switchTo(session);
  await settlePilot(tester);
}

Finder get _field => find.descendant(of: find.byType(AppComposerBar), matching: find.byType(EditableText));

String _draft(WidgetTester tester) => tester.widget<EditableText>(_field).controller.text;

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_field, text);
  await tester.pump();
}

Future<void> _tapSend(WidgetTester tester) async {
  await tester.tap(
    find.descendant(of: find.byType(AppComposerBar), matching: find.byWidgetPredicate((widget) => widget is FrostButton && widget.label == t.fanbox.send)),
  );
  await tester.pump();
}

FrostThreadItem _comment(WidgetTester tester, String body) => tester
    .widgetList<FrostThread>(find.byType(FrostThread))
    .map((thread) => thread.item)
    .firstWhere((item) => item.body is FrostText && (item.body as FrostText).data == body);

Future<void> _scrollTo(WidgetTester tester, Finder finder) => tester.scrollUntilVisible(finder, 300, scrollable: find.byType(Scrollable).first);

FanboxPost _withTitle(FanboxPost post, String title, String author) => FanboxPost(
  id: post.id,
  creatorId: post.creatorId,
  user: FanboxUser(id: post.user.id, name: author),
  title: title,
  excerpt: post.excerpt,
  coverUrl: post.coverUrl,
  publishedDatetime: post.publishedDatetime,
  updatedDatetime: post.updatedDatetime,
  feeRequired: post.feeRequired,
  isRestricted: post.isRestricted,
  isLiked: post.isLiked,
  likeCount: post.likeCount,
  commentCount: post.commentCount,
  tags: [longText, ...post.tags],
  blocks: post.blocks,
);

void main() {
  testWidgets('the head, every kind of block, the actions, previous and next, and the comments with their input bar', (tester) async {
    await _mount(tester);
    final post = sampleFanboxPost('5000');
    expect(find.text(post.title), findsOneWidget);
    expect(find.text(post.user.name), findsOneWidget);
    expect(find.byKey(const ValueKey('fanbox-follow')), findsOneWidget);
    final paragraph = tester.widget<FrostRichText>(find.byType(FrostRichText));
    expect(paragraph.text, contains('[blog](https://example.test/blog)'));
    expect(paragraph.text, startsWith('**Thank you for your support**'));
    await _scrollTo(tester, find.text('Rough sketches'));
    await _scrollTo(tester, find.text('brushes.zip'));
    await _scrollTo(tester, find.text('Last month’s sketches'));
    await _scrollTo(tester, find.text(t.fanbox.unknown));
    await _scrollTo(tester, find.byKey(const ValueKey('fanbox-like')));
    await _scrollTo(tester, find.text(t.fanbox.next));
    await _scrollTo(tester, find.text('The harbour at dusk is lovely.'));
    expect(find.byType(FrostThread), findsNWidgets(3), reason: 'two comments and a reply');
    expect(find.byType(AppComposerBar), findsOneWidget);
    expectNoLayoutErrors(tester);
  });

  testWidgets('the header keeps the title once the list has dropped the head', (tester) async {
    await _mount(tester, size: const Size(1147, 420));
    final title = sampleFanboxPost('5000').title;
    final inHeader = find.descendant(of: find.byType(FrostPageHeader), matching: find.text(title));
    expect(inHeader, findsNothing, reason: 'the head still shows it');
    await _scrollTo(tester, find.text('The harbour at dusk is lovely.'));
    expect(find.text(title), findsOneWidget, reason: 'the head is gone from the tree');
    expect(inHeader, findsOneWidget);
  });

  testWidgets('only one\'s own comment can be deleted; Reply names who is answered', (tester) async {
    await _mount(tester);
    await _scrollTo(tester, find.text('Looking forward to the next one.'));
    final items = tester.widgetList<FrostThread>(find.byType(FrostThread)).map((thread) => thread.item).toList();
    final own = items.singleWhere((item) => item.body is FrostText && (item.body as FrostText).data == 'Looking forward to the next one.');
    expect(own.contextMenu, isNotEmpty);
    expect(items.where((item) => item != own).every((item) => item.contextMenu.isEmpty), isTrue);

    items.first.reply!.onPressed!();
    await settlePilot(tester);
    expect(tester.widget<AppComposerBar>(find.byType(AppComposerBar)).replyLabel, '${t.fanbox.reply} A supporter');
  });

  testWidgets('a post that takes no comments has no Reply on the comments it shows', (tester) async {
    await _mount(tester, canComment: false);
    await _scrollTo(tester, find.text('Looking forward to the next one.'));
    expect(find.byType(AppComposerBar), findsNothing);
    final items = tester.widgetList<FrostThread>(find.byType(FrostThread)).map((thread) => thread.item).toList();
    expect(items, isNotEmpty);
    expect(items.every((item) => item.reply == null), isTrue);
  });

  testWidgets('text typed while a comment sends stays, as does another reply target; a failed send keeps the draft', (tester) async {
    final api = _CommentApi();
    await _mount(tester, api: api);
    await _scrollTo(tester, find.text('Looking forward to the next one.'));

    await _type(tester, 'A');
    await _tapSend(tester);
    await _tapSend(tester);
    expect(api.sent, [('A', null)], reason: 'a send still going is not asked again');
    await _type(tester, 'B');
    api.succeed();
    await settlePilot(tester);
    expect(_draft(tester), 'B');

    _comment(tester, 'The harbour at dusk is lovely.').reply!.onPressed!();
    await settlePilot(tester);
    await _type(tester, 'C');
    await _tapSend(tester);
    _comment(tester, 'Thank you!').reply!.onPressed!();
    await settlePilot(tester);
    api.succeed();
    await settlePilot(tester);
    expect(api.sent.last, ('C', 'c1'));
    expect(_draft(tester), 'C');
    expect(tester.widget<AppComposerBar>(find.byType(AppComposerBar)).replyLabel, '${t.fanbox.reply} Studio Kite');

    await _type(tester, 'D');
    await _tapSend(tester);
    await _type(tester, 'Dx');
    await _type(tester, 'D');
    api.succeed();
    await settlePilot(tester);
    expect(_draft(tester), isEmpty, reason: 'what was sent is cleared, edited back or not');
    expect(tester.widget<AppComposerBar>(find.byType(AppComposerBar)).replyLabel, isNull);

    await _type(tester, 'E');
    await _tapSend(tester);
    api.fail();
    await settlePilot(tester);
    expect(_draft(tester), 'E');
    await _tapSend(tester);
    api.succeed();
    await settlePilot(tester);
    expect(api.sent.map((sent) => sent.$1), ['A', 'C', 'D', 'E', 'E']);
    expect(_draft(tester), isEmpty);
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });

  testWidgets('closing the post while a comment sends leaves no error behind', (tester) async {
    final api = _CommentApi();
    await _mount(tester, api: api);
    await _scrollTo(tester, find.text('Looking forward to the next one.'));
    await _type(tester, 'Bye');
    await _tapSend(tester);
    GoRouter.of(tester.element(find.byType(FanboxPostDetailPage))).go('/elsewhere');
    await settlePilot(tester);
    expect(find.byType(FanboxPostDetailPage), findsNothing);
    api.succeed();
    await settlePilot(tester);
    expect(tester.takeException(), isNull);
    expect(api.sent, [('Bye', null)]);
  });

  testWidgets('a comment draft taken away by a navigation comes back with the comment it answers', (tester) async {
    final api = _CommentApi();
    await _mount(tester, api: api);
    await _scrollTo(tester, find.text('Looking forward to the next one.'));
    _comment(tester, 'The harbour at dusk is lovely.').reply!.onPressed!();
    await settlePilot(tester);
    await _type(tester, 'Half written');
    GoRouter.of(tester.element(find.byType(FanboxPostDetailPage))).go('/elsewhere');
    await settlePilot(tester);
    GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).go('/');
    await settlePilot(tester);
    await _scrollTo(tester, find.text('Looking forward to the next one.'));
    expect(_draft(tester), 'Half written');
    expect(tester.widget<AppComposerBar>(find.byType(AppComposerBar)).replyLabel, '${t.fanbox.reply} A supporter');
    expect(api.sent, isEmpty);
  });

  testWidgets('leaving a post with a comment draft asks first', (tester) async {
    await _mount(tester, api: _CommentApi());
    await _scrollTo(tester, find.text('Looking forward to the next one.'));
    await _type(tester, 'Half written');
    final scope = tester.widget<PopScope<Object?>>(
      find.ancestor(of: find.byType(AppComposerBar), matching: find.byWidgetPredicate((widget) => widget is PopScope<Object?>)).first,
    );
    expect(scope.canPop, isFalse);
    scope.onPopInvokedWithResult!(false, null);
    await settlePilot(tester);
    expect(find.text(t.illust.comments.discardDraftTitle), findsOneWidget);
    await tester.tap(find.text(t.illust.comments.continueEditing));
    await settlePilot(tester);
    expect(_draft(tester), 'Half written');
  });

  testWidgets('a post that is not there is said to be missing, without a retry', (tester) async {
    await _mount(
      tester,
      postId: '1',
      load: (_) async => throw const PixivError(kind: PixivErrorKind.httpStatus, message: '', status: 404),
    );
    expect(find.text(t.fanboxPage.postMissing), findsOneWidget);
    expect(find.byType(FrostErrorContent), findsNothing);
  });

  testWidgets('only a restricted post is replaced by its card when FANBOX denies it; every other refusal says why and asks once', (tester) async {
    final posts = sampleFanboxPosts();
    final open = posts.firstWhere((post) => !post.isRestricted);
    final restricted = posts.firstWhere((post) => post.isRestricted);
    const denied = PixivError(kind: PixivErrorKind.httpStatus, message: '', status: 403, body: '');
    const blocked = PixivError(kind: PixivErrorKind.httpStatus, message: '', status: 403, body: 'fanbox_environment_blocked');
    const unkeyed = PixivError(kind: PixivErrorKind.httpStatus, message: '', status: 403, body: 'fanbox_session_key_required');
    final refusal = find.byKey(const ValueKey('fanbox-refusal'));
    for (final (summary, error, message) in [
      (open, denied, t.fanbox.accessDenied),
      (open, blocked, t.fanbox.environmentBlocked),
      (restricted, blocked, t.fanbox.environmentBlocked),
      (open, unkeyed, t.fanbox.signInAgainRequired),
      (restricted, unkeyed, t.fanbox.signInAgainRequired),
    ]) {
      var asked = 0;
      await _mount(
        tester,
        postId: summary.id,
        summary: summary,
        size: phoneSize,
        load: (_) async {
          asked++;
          throw error;
        },
      );
      await settlePilot(tester, frames: 30);
      expect(asked, 1, reason: 'nothing is asked again on its own');
      expect(find.text(summary.title), findsOneWidget);
      expect(refusal, findsOneWidget);
      expect(find.text(message), findsOneWidget);
      expect(find.text(t.fanbox.openOriginal), findsOneWidget);
      expect(find.text(t.fanbox.plansUnlocking), findsNothing, reason: 'nothing says a plan would help');
      expect(find.byKey(const ValueKey('fanbox-like')), findsNothing, reason: 'the card is not the post');
      expect(find.byType(AppComposerBar), findsNothing);
      await tester.ensureVisible(find.text(t.fanbox.retry));
      await tester.tap(find.text(t.fanbox.retry));
      await settlePilot(tester);
      expect(asked, 2);
    }

    await _mount(tester, postId: restricted.id, summary: restricted, load: (_) async => throw denied);
    expect(refusal, findsNothing);
    await _scrollTo(tester, find.text(t.fanbox.plansUnlocking));

    await _mount(tester, load: (_) async => throw blocked);
    expect(find.text(t.fanbox.environmentBlocked), findsOneWidget, reason: 'opened by address, without a card');
  });

  testWidgets('a post FANBOX sends only after a new sign-in says so plainly, without a card too', (tester) async {
    for (final body in ['fanbox_session_key_required', 'fanbox_session_proof_required']) {
      final refused = PixivError(kind: PixivErrorKind.httpStatus, message: '', status: 403, body: body);
      await _mount(tester, size: phoneSize, load: (_) async => throw refused);
      await settlePilot(tester);
      expect(find.text(t.fanbox.signInAgainRequired), findsOneWidget);
      expect(find.text(t.fanbox.signInAgain), findsOneWidget);
      expect(find.text(t.fanbox.openOriginal), findsNothing, reason: 'whose post it is is not known');

      await _mount(tester, load: (_) async => throw refused, overrides: {fanboxSavedPostsProvider: fanboxSavedPostsProvider.overrideWith(_Saved.new)});
      await settlePilot(tester);
      expect(find.text(t.fanbox.openOriginal), findsOneWidget, reason: 'the saved list knows whose post it is');
      expect(find.text(t.fanbox.readOnWebsite), findsOneWidget);
    }
    await tester.tap(find.text(t.fanbox.signInAgain));
    await settlePilot(tester);
    expect(find.text(t.fanbox.browserLogin), findsOneWidget);
  });

  testWidgets('a restricted post tells the plans that open it from the cheaper ones, and lists them once', (tester) async {
    final restricted = sampleFanboxPosts().firstWhere((post) => post.isRestricted);
    FanboxPlan plan(int fee) => FanboxPlan(id: '$fee', creatorId: restricted.creatorId, user: restricted.user, title: 'Plan $fee', description: '', fee: fee);
    final fee = restricted.feeRequired;
    Future<void> mount(List<int> fees) => _mount(
      tester,
      postId: restricted.id,
      size: const Size(390, 3000),
      overrides: {
        fanboxPlansProvider: fanboxPlansProvider.overrideWith((ref, _) async => [for (final fee in fees) plan(fee)]),
      },
    );
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    await mount([fee - 100, fee, fee + 500]);
    expect(top(t.fanbox.plansUnlocking), lessThan(top('Plan $fee')));
    expect(top('Plan ${fee + 500}'), lessThan(top(t.fanbox.plansLower)));
    expect(top(t.fanbox.plansLower), lessThan(top('Plan ${fee - 100}')));
    expect(find.text(t.fanbox.viewPlans), findsNothing);
    await mount([fee - 100]);
    expect(find.text(t.fanbox.noPlanUnlocks(fee: formatCount(fee))), findsOneWidget);
  });

  testWidgets('previous and next fit a phone in every language at double text size, alone or together', (tester) async {
    final sample = sampleFanboxPost('5000');
    FanboxPost post(String? previous, String? next) => FanboxPost(
      id: sample.id,
      creatorId: sample.creatorId,
      user: sample.user,
      title: sample.title,
      excerpt: '',
      publishedDatetime: sample.publishedDatetime,
      updatedDatetime: sample.updatedDatetime,
      feeRequired: 500,
      isRestricted: true,
      isLiked: false,
      likeCount: 0,
      commentCount: 0,
      tags: const [],
      blocks: const [],
      previousPostId: previous,
      nextPostId: next,
    );
    for (final locale in AppLocale.values) {
      for (final (previous, next) in [('1', '2'), ('1', null), (null, '2')]) {
        await mountPilotPage(
          tester,
          const FanboxPostDetailPage(postId: '5000'),
          size: const Size(390, 4000),
          textScale: 2,
          locale: locale,
          overrides: {fanboxPostProvider: fanboxPostProvider.overrideWith((ref, id) async => post(previous, next))},
        );
        expectNoLayoutErrors(tester, where: '$locale $previous $next');
        final before = find.text(t.fanbox.previous);
        final after = find.text(t.fanbox.next);
        expect(before, previous == null ? findsNothing : findsOneWidget);
        expect(after, next == null ? findsNothing : findsOneWidget);
        Rect button(Finder label) => tester.getRect(find.ancestor(of: label, matching: find.byType(FrostButton)));
        if (next != null) expect(button(after).right, lessThanOrEqualTo(374));
        if (previous == null) expect(button(after).right, 374, reason: 'next keeps its edge');
        if (previous != null) expect(button(before).left, 16);
      }
    }
  });

  testWidgets('the cover does not move when the post behind a card arrives', (tester) async {
    final summary = sampleFanboxPosts().first;
    final answer = Completer<FanboxPost>();
    await _mount(tester, load: (_) => answer.future, summary: summary, size: phoneSize);
    final cover = find.byWidgetPredicate((widget) => widget is AppFanboxImage && widget.url == summary.coverUrl);
    final before = tester.getRect(cover);
    answer.complete(sampleFanboxPost(summary.id));
    await settlePilot(tester);
    expect(tester.getRect(cover), before);
  });

  testWidgets('a restricted post shows what it needs and the plans, and no comments', (tester) async {
    final restricted = sampleFanboxPosts().firstWhere((post) => post.isRestricted);
    await _mount(tester, postId: restricted.id);
    expect(find.byType(FrostInlineBanner), findsOneWidget);
    await _scrollTo(tester, find.text('Full plan'));
    expect(find.byType(FrostRichText), findsNothing, reason: 'no invented body');
    expect(find.byType(AppComposerBar), findsNothing);
    expect(find.byKey(const ValueKey('fanbox-like')), findsNothing);
  });

  testWidgets('loading keeps the card\'s title over placeholders; a failure retries the page', (tester) async {
    final never = Completer<FanboxPost>();
    final summary = sampleFanboxPosts().first;
    await _mount(tester, load: (_) => never.future, summary: summary);
    expect(find.text(summary.title), findsOneWidget);
    expect(find.byType(FrostRichText), findsNothing);

    var attempts = 0;
    await _mount(
      tester,
      load: (id) async {
        if (attempts++ == 0) throw StateError('offline');
        return sampleFanboxPost(id);
      },
    );
    expect(find.byType(FrostErrorContent), findsOneWidget);
    await tester.tap(find.text(t.common.retry));
    await settlePilot(tester);
    expect(find.byType(FrostRichText), findsOneWidget);
  });

  testWidgets('a body image opens in the image viewer with the session, kept off the disk, and offers the original on the web', (tester) async {
    await _mount(tester);
    final post = sampleFanboxPost('5000');
    final image = find.byWidgetPredicate((widget) => widget is AppFanboxImage && widget.url == fanboxPostImageUrls(post).single);
    await _scrollTo(tester, image);
    await tester.ensureVisible(image);
    await settlePilot(tester);
    final top = tester.getTopLeft(image);
    expect(top.dy, inInclusiveRange(0, 400));
    await tester.tapAt(top + const Offset(100, 100));
    await settlePilot(tester);
    expect(openedLocations.last, AppRoute.originalImageViewer.path);
    final args = openedExtras.last! as OriginalImageViewerArgs;
    expect(args.title, post.title);
    expect(args.pages.map((page) => page.url), fanboxPostImageUrls(post));
    expect(args.initialIndex, 0);
    expect(args.pages.single.headers!['Referer'], 'https://www.fanbox.cc/');
    expect(args.pages.single.accountKey, isNotNull, reason: 'an image behind a sign-in is never cached on disk');
    expect(args.openOriginal!.label, t.fanbox.openOriginal);
  });

  testWidgets('a restricted post\'s plans say what they include and open with the way to support them', (tester) async {
    final restricted = sampleFanboxPosts().firstWhere((post) => post.isRestricted);
    await _mount(tester, postId: restricted.id);
    final plan = sampleFanboxPlans(restricted.creatorId).last;
    await _scrollTo(tester, find.text(plan.title));
    final row = tester.widget<FrostListRow>(find.ancestor(of: find.text(plan.title), matching: find.byType(FrostListRow)));
    expect(row.subtitle!.text, plan.description, reason: 'what the plan includes, not the creator');
    await tester.tap(find.text(plan.title));
    await settlePilot(tester);
    final dialog = tester.widget<FrostDialog>(find.byType(FrostDialog));
    expect(dialog.title, plan.title);
    expect(
      find.descendant(of: find.byType(FrostDialog), matching: find.text(plan.description)),
      findsOneWidget,
      reason: 'the whole description',
    );
    expect(dialog.actions.single.label, t.fanbox.supportOnWebsite);
    expect(fanboxPlanUrl(plan), Uri.parse('https://www.fanbox.cc/@${plan.creatorId}/plans/${plan.id}'));
  });

  testWidgets('a body image shows its thumbnail, and the viewer opens the original', (tester) async {
    final sample = sampleFanboxPost('5000');
    final thumbnail = sampleImageUrl(131, width: 600, height: 400);
    final post = FanboxPost(
      id: sample.id,
      creatorId: sample.creatorId,
      user: sample.user,
      title: sample.title,
      excerpt: sample.excerpt,
      coverUrl: sample.coverUrl,
      publishedDatetime: sample.publishedDatetime,
      updatedDatetime: sample.updatedDatetime,
      feeRequired: sample.feeRequired,
      isRestricted: sample.isRestricted,
      isLiked: sample.isLiked,
      likeCount: sample.likeCount,
      commentCount: sample.commentCount,
      tags: sample.tags,
      blocks: [
        for (final block in sample.blocks)
          if (block case FanboxBlock_Image(:final image))
            FanboxBlock.image(
              image: FanboxImage(
                id: image.id,
                originalUrl: image.originalUrl,
                thumbnailUrl: thumbnail,
                width: image.width,
                height: image.height,
                extension_: image.extension_,
              ),
            )
          else
            block,
      ],
    );
    await _mount(tester, load: (_) async => post);
    final original = fanboxPostImageUrls(post).single;
    expect(find.byWidgetPredicate((widget) => widget is AppFanboxImage && widget.url == original), findsNothing);
    final image = find.byWidgetPredicate((widget) => widget is AppFanboxImage && widget.url == thumbnail);
    await _scrollTo(tester, image);
    await tester.ensureVisible(image);
    await settlePilot(tester);
    await tester.tapAt(tester.getTopLeft(image) + const Offset(100, 100));
    await settlePilot(tester);
    final args = openedExtras.last! as OriginalImageViewerArgs;
    expect(args.pages.map((page) => page.url), [original]);
  });

  testWidgets('a post link opens that post', (tester) async {
    await _mount(tester);
    await _scrollTo(tester, find.text('Last month’s sketches'));
    await tester.tap(find.text('Last month’s sketches'));
    await settlePilot(tester);
    expect(openedLocations.last, AppLocations.fanboxPost('5004'));
  });

  testWidgets('a long title, author and tag fit a phone at double text size', (tester) async {
    await _mount(tester, size: phoneSize, textScale: 2, load: (id) async => _withTitle(sampleFanboxPost(id), longText, longText));
    expectNoLayoutErrors(tester, where: 'head');
    await _scrollTo(tester, find.byKey(const ValueKey('fanbox-like')));
    expectNoLayoutErrors(tester, where: 'actions');
  });

  group('another FANBOX session on an open post', () {
    testWidgets('takes neither the draft nor the comment it answers', (tester) async {
      final api = _CommentApi();
      await _mount(tester, api: api, overrides: _switchable);
      await _scrollTo(tester, find.text('Looking forward to the next one.'));
      _comment(tester, 'The harbour at dusk is lovely.').reply!.onPressed!();
      await settlePilot(tester);
      await _type(tester, 'Half written');
      await _switchSession(tester, 'second');
      expect(_draft(tester), isEmpty);
      expect(tester.widget<AppComposerBar>(find.byType(AppComposerBar)).replyLabel, isNull);
      expect(api.sent, isEmpty);
    });

    testWidgets('is neither held up nor cleared by a send the last one started', (tester) async {
      final api = _CommentApi();
      await _mount(tester, api: api, overrides: _switchable);
      await _scrollTo(tester, find.text('Looking forward to the next one.'));
      await _type(tester, 'From the first');
      await _tapSend(tester);
      await _switchSession(tester, 'second');
      await _type(tester, 'From the first');
      expect(tester.widget<AppComposerBar>(find.byType(AppComposerBar)).onSend, isNotNull, reason: 'the last session\'s send is not this one\'s');
      api.succeed();
      await settlePilot(tester);
      expect(_draft(tester), 'From the first', reason: 'the same words written again in this session stay');
      await _tapSend(tester);
      expect(api.sent, [('From the first', null), ('From the first', null)]);
      api.succeed();
      await settlePilot(tester);
      expect(_draft(tester), isEmpty);
    });

    testWidgets('does not bring back a draft kept in the last one', (tester) async {
      await _mount(tester, api: _CommentApi(), overrides: _switchable);
      await _scrollTo(tester, find.text('Looking forward to the next one.'));
      await _type(tester, 'Half written');
      GoRouter.of(tester.element(find.byType(FanboxPostDetailPage))).go('/elsewhere');
      await settlePilot(tester);
      await _switchSession(tester, 'second');
      GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).go('/');
      await settlePilot(tester);
      await _scrollTo(tester, find.text('Looking forward to the next one.'));
      expect(_draft(tester), isEmpty);
    });
  });

  testWidgets('a comment still sending comes back waiting for it, is not sent twice, and clears when it lands', (tester) async {
    final api = _CommentApi();
    await _mount(tester, api: api);
    await _scrollTo(tester, find.text('Looking forward to the next one.'));
    await _type(tester, 'On its way');
    await _tapSend(tester);
    GoRouter.of(tester.element(find.byType(FanboxPostDetailPage))).go('/elsewhere');
    await settlePilot(tester);
    GoRouter.of(tester.element(find.textContaining('opened /elsewhere'))).go('/');
    await settlePilot(tester);
    await _scrollTo(tester, find.text('Looking forward to the next one.'));
    expect(_draft(tester), 'On its way');
    expect(tester.widget<AppComposerBar>(find.byType(AppComposerBar)).onSend, isNull);
    final scope = tester.widget<PopScope<Object?>>(
      find.ancestor(of: find.byType(AppComposerBar), matching: find.byWidgetPredicate((widget) => widget is PopScope<Object?>)).first,
    );
    expect(scope.canPop, isTrue, reason: 'leaving while it sends asks nothing');
    api.succeed();
    await settlePilot(tester);
    expect(_draft(tester), isEmpty);
    expect(api.sent, [('On its way', null)]);
  });
}
