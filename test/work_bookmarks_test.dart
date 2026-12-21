import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/services/pixiv_service.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/i18n/strings.g.dart';
import 'package:freepiv/shared/logic/bookmark_options_logic.dart';
import 'package:freepiv/shared/logic/illust_bookmark_logic.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/api.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/enums.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/models.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';
import 'package:freepiv/ui/compositions/bookmark_options.dart';
import 'package:freepiv/ui/compositions/work_actions.dart';
import 'package:frost_ui/frost_ui.dart';

import 'support/pilot_harness.dart';

/// A bookmark write: added or deleted, with how it was added.
typedef _Write = ({String kind, int id, bool novel, Restrict? restrict, List<String>? tags});

/// Pixiv's bookmarks as a fake: what it holds, the writes it was sent, and
/// gates the test opens to answer writes and reads late.
class _Api implements PixivApi {
  final held = <(int, bool), WorkBookmarkDetail>{};
  final writes = <_Write>[];
  final reads = <(int, bool)>[];
  Completer<void>? writeGate;
  Completer<void>? readGate;
  Object? failure;
  Object? readFailure;
  var tagRequests = 0;

  /// While set, the first page of tags waits for it.
  Completer<void>? tagGate;

  Future<String> _write(_Write write) async {
    if (writeGate case final gate?) await gate.future;
    if (failure case final failure?) throw failure;
    writes.add(write);
    held[(write.id, write.novel)] = write.kind == 'add'
        ? WorkBookmarkDetail(
            isBookmarked: true,
            restrict: write.restrict!,
            tags: [for (final tag in write.tags!) WorkBookmarkTag(name: tag, isRegistered: true)],
          )
        : const WorkBookmarkDetail(isBookmarked: false, restrict: Restrict.public, tags: []);
    return '';
  }

  Future<WorkBookmarkDetailResult> _read(int id, bool novel) async {
    reads.add((id, novel));
    if (readFailure case final failure?) throw failure;
    final answer = held[(id, novel)] ?? const WorkBookmarkDetail(isBookmarked: false, restrict: Restrict.public, tags: []);
    if (readGate case final gate?) await gate.future;
    return WorkBookmarkDetailResult(bookmarkDetail: answer);
  }

  @override
  Future<String> postBookmarkAdd({required int id, required BookmarkAddOptions options}) =>
      _write((kind: 'add', id: id, novel: options.isNovel, restrict: options.restrict, tags: options.tags));

  @override
  Future<String> postBookmarkDelete({required int id, required bool isNovel}) => _write((kind: 'delete', id: id, novel: isNovel, restrict: null, tags: null));

  @override
  Future<WorkBookmarkDetailResult> getIllustBookmarkDetail({required int illustId}) => _read(illustId, false);

  @override
  Future<WorkBookmarkDetailResult> getNovelBookmarkDetail({required int novelId}) => _read(novelId, true);

  @override
  Future<BookmarkTagPageResult> getBookmarkTagPage({required int userId, required BookmarkTagOptions options}) async {
    tagRequests++;
    if (tagGate case final gate?) await gate.future;
    return BookmarkTagPageResult(
      bookmarkTags: [BookmarkTag(name: 'own', count: 1)],
      nextUrl: 'next',
    );
  }

  @override
  Future<BookmarkTagPageResult> getNextBookmarkTagPage({required String url}) async {
    tagRequests++;
    return BookmarkTagPageResult(bookmarkTags: [BookmarkTag(name: 'more', count: 1)]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #setAccount) return null;
    if (invocation.memberName == #account) return sampleAccount;
    throw StateError('unexpected request: ${invocation.memberName}');
  }
}

void main() {
  late _Api api;

  setUp(() {
    pixivApi = api = _Api();
    pixivAccountNotifier.value = sampleAccount;
    addTearDown(() => pixivAccountNotifier.value = null);
  });

  for (final novel in [false, true]) {
    final kind = novel ? 'novel' : 'illustration';
    IllustBookmarkArgs card({bool bookmarked = false, String? account}) =>
        IllustBookmarkArgs(accountId: account ?? sampleAccount.user.id, illustId: 7, isBookmarked: bookmarked, isNovel: novel);

    group(kind, () {
      late ProviderContainer container;
      setUp(() {
        container = ProviderContainer();
        addTearDown(container.dispose);
      });

      /// A control of the work, as long as the returned subscription is open.
      ProviderSubscription<IllustBookmarkState> open(IllustBookmarkArgs args) => container.listen(illustBookmarkProvider(args), (_, _) {});

      test('saved privately, then shown by a control built from an old model, it shows bookmarked and its heart removes it', () async {
        final options = open(card());
        await container.read(illustBookmarkProvider(card()).notifier).save(restrict: Restrict.private, tags: ['mine']);
        options.close();
        await pumpEventQueue();

        final stale = open(card());
        addTearDown(stale.close);
        expect(stale.read().isBookmarked, isTrue, reason: 'the old model still says unbookmarked');
        await container.read(illustBookmarkProvider(card()).notifier).toggle();
        expect(api.writes.map((write) => write.kind), ['add', 'delete'], reason: 'no public add with empty tags');
        expect(api.writes.first.restrict, Restrict.private);
        expect(stale.read().isBookmarked, isFalse);
      });

      test('the heart of a work Pixiv holds privately writes nothing and shows it bookmarked', () async {
        api.held[(7, novel)] = const WorkBookmarkDetail(
          isBookmarked: true,
          restrict: Restrict.private,
          tags: [WorkBookmarkTag(name: 'mine', isRegistered: true)],
        );
        final heart = open(card());
        addTearDown(heart.close);
        await container.read(illustBookmarkProvider(card()).notifier).toggle();
        expect(api.writes, isEmpty);
        expect(heart.read().isBookmarked, isTrue);
        final known = container.read(workBookmarksProvider)[(id: 7, novel: novel)]!;
        expect(known.restrict, Restrict.private);
        expect(known.tags, ['mine']);
      });

      test('the heart of a work Pixiv does not hold adds it publicly, without tags, and asks again before every add', () async {
        final heart = open(card());
        addTearDown(heart.close);
        await container.read(illustBookmarkProvider(card()).notifier).toggle();
        expect(api.writes.single, (kind: 'add', id: 7, novel: novel, restrict: Restrict.public, tags: const <String>[]));
        await container.read(illustBookmarkProvider(card()).notifier).toggle();
        await container.read(illustBookmarkProvider(card()).notifier).toggle();
        expect(api.reads, hasLength(2), reason: 'removed here, yet another client may have bookmarked it since');
        expect(api.writes.map((write) => write.kind), ['add', 'delete', 'add']);
      });

      test('after a removal here, a private bookmark another client made since is kept as it is', () async {
        final heart = open(card(bookmarked: true));
        addTearDown(heart.close);
        await container.read(illustBookmarkProvider(card(bookmarked: true)).notifier).toggle();
        expect(heart.read().isBookmarked, isFalse);
        api.held[(7, novel)] = const WorkBookmarkDetail(
          isBookmarked: true,
          restrict: Restrict.private,
          tags: [WorkBookmarkTag(name: 'elsewhere', isRegistered: true)],
        );
        await container.read(illustBookmarkProvider(card(bookmarked: true)).notifier).toggle();
        expect(api.writes.map((write) => write.kind), ['delete'], reason: 'no public add over it');
        expect(heart.read().isBookmarked, isTrue);
        expect(container.read(workBookmarksProvider)[(id: 7, novel: novel)]!.tags, ['elsewhere']);
      });

      test('when Pixiv cannot be asked, the heart adds nothing and goes back', () async {
        final heart = open(card());
        addTearDown(heart.close);
        api.readFailure = StateError('offline');
        await expectLater(container.read(illustBookmarkProvider(card()).notifier).toggle(), throwsStateError);
        expect(api.writes, isEmpty);
        expect(heart.read().isBookmarked, isFalse);
        expect(heart.read().updating, isFalse);
      });
      test('a failed change goes back to what was shown and says so', () async {
        final heart = open(card(bookmarked: true));
        addTearDown(heart.close);
        api.failure = StateError('offline');
        await expectLater(container.read(illustBookmarkProvider(card(bookmarked: true)).notifier).toggle(), throwsStateError);
        expect(heart.read().isBookmarked, isTrue);
        expect(heart.read().updating, isFalse);
      });

      test('while a change is on its way another control of the work waits for it', () async {
        final first = open(card(bookmarked: true));
        addTearDown(first.close);
        api.writeGate = Completer<void>();
        final removing = container.read(illustBookmarkProvider(card(bookmarked: true)).notifier).toggle();
        await pumpEventQueue();
        final other = open(card(bookmarked: true));
        addTearDown(other.close);
        expect(other.read().updating, isTrue);
        await container
            .read(workBookmarksProvider.notifier)
            .save((id: 7, novel: novel), restrict: Restrict.public, tags: const [], account: sampleAccount.user.id);
        api.writeGate!.complete();
        await removing;
        expect(api.writes.map((write) => write.kind), ['delete']);
        expect(other.read().isBookmarked, isFalse);
      });

      test('a read that began before a change does not replace it, whichever returns last', () async {
        final heart = open(card());
        addTearDown(heart.close);
        final gate = api.readGate = Completer<void>();
        final key = (accountId: sampleAccount.user.id, workId: 7, novel: novel);
        final options = container.listen(workBookmarkOptionsProvider(key), (_, _) {});
        addTearDown(options.close);
        await pumpEventQueue();
        expect(api.reads, hasLength(1), reason: 'the options are reading what Pixiv holds now: not bookmarked');
        api.readGate = null;
        await container.read(illustBookmarkProvider(card()).notifier).save(restrict: Restrict.private, tags: ['mine']);
        expect(heart.read().isBookmarked, isTrue);
        gate.complete();
        await pumpEventQueue();
        expect(heart.read().isBookmarked, isTrue, reason: 'the older read came back last');
        expect(container.read(workBookmarksProvider)[(id: 7, novel: novel)]!.restrict, Restrict.private);
      });

      test('a read with nothing changed since shows what Pixiv holds on every control', () async {
        api.held[(7, novel)] = const WorkBookmarkDetail(isBookmarked: true, restrict: Restrict.private, tags: []);
        final heart = open(card());
        addTearDown(heart.close);
        final key = (accountId: sampleAccount.user.id, workId: 7, novel: novel);
        await container
            .read(workBookmarkOptionsProvider(key).future)
            .catchError((Object _) => const WorkBookmarkOptions(restrict: Restrict.public, tags: [], chosen: {}));
        expect(heart.read().isBookmarked, isTrue);
      });

      test('a change still on its way when the account switches lands nowhere, and the next account starts afresh', () async {
        final heart = open(card());
        addTearDown(heart.close);
        api.writeGate = Completer<void>();
        final saving = container.read(illustBookmarkProvider(card()).notifier).save(restrict: Restrict.private, tags: ['mine']);
        await pumpEventQueue();
        pixivAccountNotifier.value = sampleSecondAccount;
        await pumpEventQueue();
        api.writeGate!.complete();
        await saving;
        expect(container.read(workBookmarksProvider), isEmpty);
        final other = open(card(account: sampleSecondAccount.user.id));
        addTearDown(other.close);
        expect(other.read().isBookmarked, isFalse);
        expect(other.read().updating, isFalse);
      });

      WorkBookmarkKey optionsKey() => (accountId: sampleAccount.user.id, workId: 7, novel: novel);

      test('options asked for during a removal wait for it, and neither bring the bookmark back nor offer its old values', () async {
        api.held[(7, novel)] = const WorkBookmarkDetail(
          isBookmarked: true,
          restrict: Restrict.private,
          tags: [WorkBookmarkTag(name: 'mine', isRegistered: true)],
        );
        final heart = open(card(bookmarked: true));
        addTearDown(heart.close);
        api.writeGate = Completer<void>();
        final removing = container.read(illustBookmarkProvider(card(bookmarked: true)).notifier).toggle();
        await pumpEventQueue();
        final read = api.readGate = Completer<void>();
        final listening = container.listen(workBookmarkOptionsProvider(optionsKey()).future, (_, _) {});
        addTearDown(listening.close);
        final options = listening.read();
        await pumpEventQueue();
        expect(api.reads, isEmpty, reason: 'nothing is read while the removal waits');
        api.readGate = null;
        api.writeGate!.complete();
        await removing;
        read.complete();
        final shown = await options;
        expect(heart.read().isBookmarked, isFalse);
        expect(shown.restrict, Restrict.public);
        expect(shown.chosen, isEmpty);
      });

      test('of two options reads, the one that began later wins whichever answers last', () async {
        api.held[(7, novel)] = const WorkBookmarkDetail(
          isBookmarked: true,
          restrict: Restrict.private,
          tags: [WorkBookmarkTag(name: 'old', isRegistered: true)],
        );
        final heart = open(card());
        addTearDown(heart.close);
        final first = api.readGate = Completer<void>();
        final options = container.listen(workBookmarkOptionsProvider(optionsKey()), (_, _) {});
        addTearDown(options.close);
        await pumpEventQueue();
        api.readGate = null;
        // Another client removed it; the options are read again.
        api.held.remove((7, novel));
        container.invalidate(workBookmarkOptionsProvider(optionsKey()));
        final second = await container.read(workBookmarkOptionsProvider(optionsKey()).future);
        expect(second.chosen, isEmpty);
        first.complete();
        await pumpEventQueue();
        expect(heart.read().isBookmarked, isFalse, reason: 'the older read came back last');
      });

      test('options read during a private save show the saved restriction and tags, and saving them again sends those', () async {
        final heart = open(card());
        addTearDown(heart.close);
        final read = api.readGate = Completer<void>();
        final options = container.read(workBookmarkOptionsProvider(optionsKey()).future);
        await pumpEventQueue();
        api.readGate = null;
        await container.read(illustBookmarkProvider(card()).notifier).save(restrict: Restrict.private, tags: ['mine']);
        read.complete();
        final shown = await options;
        expect(shown.restrict, Restrict.private, reason: 'not the public answer of the older read');
        expect(shown.chosen, {'mine'});
        await container.read(illustBookmarkProvider(card()).notifier).save(restrict: shown.restrict, tags: shown.chosen.toList());
        expect((api.writes.last.kind, api.writes.last.restrict), ('add', Restrict.private));
        expect(api.writes.last.tags, ['mine']);
      });

      test('options whose account changes while they are read stop, ask nothing more of either client and leave the next account alone', () async {
        api.held[(7, novel)] = const WorkBookmarkDetail(isBookmarked: true, restrict: Restrict.private, tags: []);
        final heart = open(card());
        addTearDown(heart.close);
        api.tagGate = Completer<void>();
        final options = container.read(workBookmarkOptionsProvider(optionsKey()).future);
        await pumpEventQueue();
        final next = _Api();
        pixivApi = next;
        pixivAccountNotifier.value = sampleSecondAccount;
        await pumpEventQueue();
        api.tagGate!.complete();
        await expectLater(options, throwsStateError);
        expect(api.tagRequests, 2, reason: 'one first page for each restriction, no further page');
        expect(next.tagRequests + next.reads.length, 0);
        expect(container.read(workBookmarksProvider), isEmpty);
      });

      test('nothing is written for a control of an account that is not the current one', () async {
        final heart = open(card(account: sampleSecondAccount.user.id));
        addTearDown(heart.close);
        await container.read(illustBookmarkProvider(card(account: sampleSecondAccount.user.id)).notifier).toggle();
        expect(api.writes, isEmpty);
        expect(api.reads, isEmpty);
      });
    });
  }

  group('the options dialog', () {
    Future<void> mount(WidgetTester tester, {required bool bookmarked}) => mountPilotPage(
      tester,
      Column(
        children: [
          AppBookmarkOptionsButton(workId: 7, initiallyBookmarked: bookmarked),
          AppCardBookmarkButton(workId: 7, initiallyBookmarked: bookmarked),
        ],
      ),
      overrides: {workBookmarkOptionsProvider: workBookmarkOptionsProvider.overrideWith(workBookmarkOptions)},
    );

    /// Whether the tag [name] is offered and chosen.
    bool chosen(WidgetTester tester, String name) =>
        find.widgetWithText(FrostTag, name).evaluate().isNotEmpty && tester.widget<FrostTag>(find.widgetWithText(FrostTag, name)).selected == true;

    Restrict restrict(WidgetTester tester) => tester.widget<AppRestrictPicker>(find.byType(AppRestrictPicker)).value;

    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await settlePilot(tester);
    }

    testWidgets('read while a private save lands, it offers the saved values and saves them again as they are', (tester) async {
      pixivApi = api;
      await mount(tester, bookmarked: false);
      final read = api.readGate = Completer<void>();
      await tester.tap(find.byType(AppBookmarkOptionsButton));
      await settle(tester);
      api.readGate = null;
      final container = ProviderScope.containerOf(tester.element(find.byType(AppBookmarkOptionsButton)));
      await container
          .read(workBookmarksProvider.notifier)
          .save((id: 7, novel: false), restrict: Restrict.private, tags: ['mine'], account: sampleAccount.user.id);
      read.complete();
      await settle(tester);
      expect(restrict(tester), Restrict.private);
      expect(tester.widget<FrostTag>(find.widgetWithText(FrostTag, 'mine')).selected, isTrue);
      expect(find.text(t.bookmarkOptions.remove), findsOneWidget);
      await tester.tap(find.text(t.bookmarkOptions.save));
      await settle(tester);
      expect((api.writes.last.kind, api.writes.last.restrict), ('add', Restrict.private));
      expect(api.writes.last.tags, ['mine']);
    });

    testWidgets('read while the heart removes the bookmark, it offers no bookmark to remove and the old values are gone', (tester) async {
      pixivApi = api;
      api.held[(7, false)] = const WorkBookmarkDetail(
        isBookmarked: true,
        restrict: Restrict.private,
        tags: [WorkBookmarkTag(name: 'mine', isRegistered: true)],
      );
      await mount(tester, bookmarked: true);
      api.writeGate = Completer<void>();
      await tester.tap(find.descendant(of: find.byType(AppCardBookmarkButton), matching: find.byType(FrostButton)));
      await tester.pump();
      final read = api.readGate = Completer<void>();
      await tester.tap(find.byType(AppBookmarkOptionsButton));
      await settle(tester);
      api.readGate = null;
      api.writeGate!.complete();
      await settle(tester);
      read.complete();
      await settle(tester);
      expect(find.text(t.bookmarkOptions.remove), findsNothing);
      expect(restrict(tester), Restrict.public);
      expect(chosen(tester, 'mine'), isFalse);
      expect(tester.widget<FrostButton>(find.descendant(of: find.byType(AppCardBookmarkButton), matching: find.byType(FrostButton))).selected, isFalse);
    });

    bool saveEnabled(WidgetTester tester) => tester.widget<FrostDialog>(find.byType(FrostDialog)).actions.last.enabled;

    for (final fails in [false, true]) {
      testWidgets(
        fails
            ? 'opened while a private save waits and the save fails, it enables Save with the values from before'
            : 'opened while a private save waits and the old answer comes first, it enables Save only with the saved values',
        (tester) async {
          pixivApi = api;
          await mount(tester, bookmarked: false);
          final container = ProviderScope.containerOf(tester.element(find.byType(AppBookmarkOptionsButton)));
          final write = api.writeGate = Completer<void>();
          final saved = container
              .read(workBookmarksProvider.notifier)
              .save((id: 7, novel: false), restrict: Restrict.private, tags: ['mine'], account: sampleAccount.user.id)
              .then((_) => true, onError: (_) => false);
          await tester.pump();
          await tester.tap(find.byType(AppBookmarkOptionsButton));
          await settle(tester);
          expect(saveEnabled(tester), isFalse, reason: 'nothing is offered while the save waits');
          if (fails) api.failure = StateError('offline');
          write.complete();
          expect(await saved, !fails);
          await settle(tester);
          expect(saveEnabled(tester), isTrue);
          expect(restrict(tester), fails ? Restrict.public : Restrict.private);
          expect(chosen(tester, 'mine'), !fails);
          expect(find.text(t.bookmarkOptions.remove), fails ? findsNothing : findsOneWidget);
        },
      );
    }

    testWidgets('left untouched, it follows a change the heart makes while it is open', (tester) async {
      pixivApi = api;
      await mount(tester, bookmarked: false);
      await tester.tap(find.byType(AppBookmarkOptionsButton));
      await settle(tester);
      expect(find.text(t.bookmarkOptions.remove), findsNothing);
      final container = ProviderScope.containerOf(tester.element(find.byType(AppBookmarkOptionsButton)));
      await container
          .read(workBookmarksProvider.notifier)
          .save((id: 7, novel: false), restrict: Restrict.private, tags: ['mine'], account: sampleAccount.user.id);
      await settle(tester);
      expect(saveEnabled(tester), isTrue);
      expect(restrict(tester), Restrict.private);
      expect(tester.widget<FrostTag>(find.widgetWithText(FrostTag, 'mine')).selected, isTrue);
    });
  });
}
