import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/app/drafts.dart';
import 'package:freepiv/app/router/leave_guards.dart';

/// A page answering the leave question with [answer].
class _Guard implements AppLeaveGuard {
  _Guard(this.answer);

  final FutureOr<bool> Function() answer;
  var asked = 0;
  var left = false;

  @override
  bool get guardsLeave => !left;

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
    test('a page underneath that keeps its work keeps the top page guarded too', () async {
      final under = _Guard(() => false);
      final top = _Guard(() => true);
      _open([under, top]);
      expect(await AppLeaveGuards.confirm(), isFalse);
      expect(top.asked, 1, reason: 'the newest page is asked first');
      expect(under.asked, 1);
      expect(top.left, isFalse, reason: 'nothing is given up until every page agrees');
      expect(under.left, isFalse);
    });

    test('when every page agrees, each gives its work up', () async {
      final under = _Guard(() => true);
      final top = _Guard(() => true);
      _open([under, top]);
      expect(await AppLeaveGuards.confirm(), isTrue);
      expect(top.left && under.left, isTrue);
    });

    test('a page removed while the question is open is not asked to give anything up', () async {
      final answer = Completer<bool>();
      final under = _Guard(() => true);
      final top = _Guard(() => answer.future);
      _open([under, top]);
      final confirmed = AppLeaveGuards.confirm();
      await Future<void>.delayed(Duration.zero);
      expect(await AppLeaveGuards.confirm(), isFalse, reason: 'one question at a time');
      AppLeaveGuards.remove(top);
      answer.complete(true);
      expect(await confirmed, isTrue);
      expect(top.left, isFalse);
      expect(under.left, isTrue);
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
