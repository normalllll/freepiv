import 'dart:async';

import 'package:flutter/foundation.dart';

/// A page whose work a navigation that removes it would lose.
abstract interface class AppLeaveGuard {
  /// The work leaving now would lose, comparable by value; null when there is
  /// none. Consent to lose it covers this work only, not what replaces it.
  Object? get guardedWork;

  /// Asks whether to leave without the work; true when the user agrees.
  /// Nothing changes yet: [leave] does that once the navigation goes ahead.
  Future<bool> askLeave();

  /// Gives the work up, as the navigation takes the page away.
  void leave();
}

/// The pages open now that guard their work, asked before the shell removes
/// pages on its own: for a chosen destination, or back to the first page of
/// one. Ordinary Back reaches each page's own `PopScope` instead.
///
/// Consent and departure are two steps, since a navigation can still be
/// dropped after the user agreed: [ask] changes nothing in any page, and
/// [leave] gives up the work agreed to once the navigation happens.
abstract final class AppLeaveGuards {
  static final List<AppLeaveGuard> _guards = [];

  /// The work given up by the last question, by its page, until [leave].
  static final Map<AppLeaveGuard, Object> _agreed = {};

  /// Completes, with false, when a page goes while the question is open.
  static Completer<bool>? _question;

  static void add(AppLeaveGuard guard) => _guards.add(guard);

  static void remove(AppLeaveGuard guard) {
    _guards.remove(guard);
    _agreed.remove(guard);
    // The dialog can go with its page and never answer.
    if (_question case final question? when !question.isCompleted) question.complete(false);
  }

  /// Asks every page that holds work, the newest first. True only when all
  /// agree and the user is still where the question was asked: the same
  /// guarding pages are open and [place], which names the pages shown, has not
  /// changed. False while another question is open. With nothing to lose the
  /// answer is an immediate true, so the navigation runs within the same press.
  static FutureOr<bool> ask(Object? Function() place) {
    if (_question != null) return false;
    _agreed.clear();
    return _nextToAsk(const {}) == null ? true : _askAll(place);
  }

  /// Gives up the work the last question was agreed for, as the navigation it
  /// was asked for happens. A page that went, or whose work has changed since,
  /// keeps what it holds.
  static void leave() {
    final agreed = {..._agreed};
    _agreed.clear();
    for (final MapEntry(key: guard, value: work) in agreed.entries) {
      if (guard.guardedWork == work) guard.leave();
    }
  }

  static Future<bool> _askAll(Object? Function() place) async {
    final question = _question = Completer<bool>();
    final asked = place();
    final pages = [..._guards];
    final agreed = <AppLeaveGuard, Object>{};
    try {
      for (var next = _nextToAsk(agreed); next != null; next = _nextToAsk(agreed)) {
        final (guard, work) = next;
        final agrees = await Future.any([guard.askLeave(), question.future]);
        if (!agrees || !listEquals(pages, _guards) || place() != asked) return false;
        agreed[guard] = work;
      }
      _agreed.addAll(agreed);
      return true;
    } finally {
      _question = null;
    }
  }

  /// The newest page holding work that [agreed] does not cover.
  static (AppLeaveGuard, Object)? _nextToAsk(Map<AppLeaveGuard, Object> agreed) {
    for (final guard in _guards.reversed) {
      final work = guard.guardedWork;
      if (work != null && agreed[guard] != work) return (guard, work);
    }
    return null;
  }

  @visibleForTesting
  static int get count => _guards.length;
}
