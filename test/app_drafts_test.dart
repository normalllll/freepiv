import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/drafts.dart';
import 'package:freepiv/app/router/leave_guards.dart';

/// A page answering the leave question with [answer].
class _Guard implements AppLeaveGuard {
  _Guard(this.answer, {this.work = 'work'});

  final FutureOr<bool> Function() answer;
  String? work;
  var asked = 0;
  var left = false;

  @override
  Object? get guardedWork => left ? null : work;

  @override
  Future<bool> askLeave() async {
    asked++;
    return answer();
  }

  @override
  void leave() => left = true;
}

void main() {
  group('drafts', () {
    const key = #draft;

    test('a send that succeeds forgets only the draft kept with it', () {
      final drafts = AppDrafts();
      final a = drafts.submit(key, 'A');
      drafts.keep(key, 'A', submission: a);
      final restored = drafts.take<String>(key)!;
      expect(restored.submission, same(a), reason: 'an editor taking it back sees the send under way');
      drafts.keep(key, 'B');
      a.succeed();
      expect(drafts.take<String>(key)?.draft, 'B', reason: 'newer work outlives an older send');

      final c = drafts.submit(key, 'C');
      drafts.keep(key, 'C', submission: c);
      c.succeed();
      expect(drafts.take<String>(key), isNull);
    });

    test('a send that fails leaves its draft kept, with nothing under way', () {
      final drafts = AppDrafts();
      final a = drafts.submit(key, 'A');
      drafts.keep(key, 'A', submission: a);
      a.fail();
      final kept = drafts.take<String>(key)!;
      expect(kept.draft, 'A');
      expect(kept.submission!.pending, isFalse);
      drafts.keep(key, 'A', submission: kept.submission);
      expect(drafts.take<String>(key)!.submission, isNull, reason: 'an ended send is not kept with a draft');
    });

    test('editors following a send hear once how it ended', () {
      final drafts = AppDrafts();
      final a = drafts.submit(key, 'A');
      var heard = 0;
      a.addListener(() => heard++);
      a
        ..succeed()
        ..fail();
      expect(heard, 1);
      expect(a.succeeded, isTrue);
    });
  });

  group('leave guards', () {
    Object? place() => 'here';

    test('a page underneath that keeps its work keeps the top page guarded too', () async {
      final under = _Guard(() => false);
      final top = _Guard(() => true);
      _open([under, top]);
      expect(await AppLeaveGuards.ask(place), isFalse);
      expect(top.asked, 1, reason: 'the newest page is asked first');
      expect(under.asked, 1);
      AppLeaveGuards.leave();
      expect(top.left || under.left, isFalse, reason: 'nothing is given up unless every page agrees');
    });

    test('agreeing gives nothing up until the navigation happens', () async {
      final under = _Guard(() => true);
      final top = _Guard(() => true);
      _open([under, top]);
      expect(await AppLeaveGuards.ask(place), isTrue);
      expect(top.left || under.left, isFalse);
      AppLeaveGuards.leave();
      expect(top.left && under.left, isTrue);
    });

    test('with nothing to lose the answer is immediate and asks nobody', () {
      final clean = _Guard(() => true, work: null);
      _open([clean]);
      expect(AppLeaveGuards.ask(place), isA<bool>().having((answer) => answer, 'answer', isTrue));
      expect(clean.asked, 0);
    });

    test('consent to a choice that was dropped is forgotten by the next question', () async {
      final page = _Guard(() => true);
      _open([page]);
      expect(await AppLeaveGuards.ask(place), isTrue);
      // The choice was dropped; the next one is refused.
      final keeps = _Guard(() => false);
      _open([keeps]);
      expect(await AppLeaveGuards.ask(place), isFalse);
      AppLeaveGuards.leave();
      expect(page.left, isFalse);
    });

    test('work written after the consent is not given up with it', () async {
      final page = _Guard(() => true, work: 'old');
      _open([page]);
      expect(await AppLeaveGuards.ask(place), isTrue);
      page.work = 'new';
      AppLeaveGuards.leave();
      expect(page.left, isFalse);
    });

    test('work that changed while another page was asked is asked about again', () async {
      final top = _Guard(() => true, work: 'old');
      final under = _Guard(() {
        top.work = 'new';
        return true;
      });
      _open([under, top]);
      expect(await AppLeaveGuards.ask(place), isTrue);
      expect(top.asked, 2);
      AppLeaveGuards.leave();
      expect(top.left && under.left, isTrue);
    });

    test('a page that goes while its question is open drops the choice, and the next question can be asked', () async {
      final under = _Guard(() => true);
      final top = _Guard(() => Completer<bool>().future);
      _open([under, top]);
      final answer = AppLeaveGuards.ask(place);
      await Future<void>.delayed(Duration.zero);
      expect(await AppLeaveGuards.ask(place), isFalse, reason: 'one question at a time');
      expect(top.asked, 1);
      AppLeaveGuards.remove(top);
      expect(await answer, isFalse);
      AppLeaveGuards.leave();
      expect(under.left, isFalse);

      expect(await AppLeaveGuards.ask(place), isTrue);
      AppLeaveGuards.leave();
      expect(under.left, isTrue);
    });

    test('a page replaced by another at the same depth, or shown somewhere else, drops the choice', () async {
      final answer = Completer<bool>();
      final page = _Guard(() => answer.future);
      _open([page]);
      var shown = 'first';
      final pending = AppLeaveGuards.ask(() => shown);
      shown = 'second';
      answer.complete(true);
      expect(await pending, isFalse);
      AppLeaveGuards.leave();
      expect(page.left, isFalse);
    });

    test('a guarding page opened while the question is open is not left without being asked', () async {
      final answer = Completer<bool>();
      final page = _Guard(() => answer.future);
      _open([page]);
      final pending = AppLeaveGuards.ask(place);
      final opened = _Guard(() => true);
      _open([opened]);
      answer.complete(true);
      expect(await pending, isFalse);
      AppLeaveGuards.leave();
      expect(page.left || opened.left, isFalse);
    });

    test('a question that fails leaves the next one free to be asked', () async {
      var fails = true;
      final page = _Guard(() => fails ? throw StateError('no dialog') : true);
      _open([page]);
      await expectLater(Future.sync(() => AppLeaveGuards.ask(place)), throwsStateError);
      fails = false;
      expect(await AppLeaveGuards.ask(place), isTrue);
    });
  });
}

/// Opens [guards], oldest first, until the test ends.
void _open(List<AppLeaveGuard> guards) {
  for (final guard in guards) {
    AppLeaveGuards.add(guard);
    addTearDown(() => AppLeaveGuards.remove(guard));
  }
}
