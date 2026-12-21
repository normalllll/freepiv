import 'package:flutter/foundation.dart';

/// A page whose work a navigation that removes it would lose.
abstract interface class AppLeaveGuard {
  /// Whether leaving now needs the user's word.
  bool get guardsLeave;

  /// Asks whether to leave without the work; true when the user agrees.
  /// Nothing changes yet: [leave] does that once every page agreed.
  Future<bool> askLeave();

  /// Gives the work up, so the navigation can take the page away.
  void leave();
}

/// The pages open now that guard their work, asked before the shell removes
/// pages on its own: back to the first page of a destination. Ordinary Back
/// reaches each page's own `PopScope` instead.
abstract final class AppLeaveGuards {
  static final List<AppLeaveGuard> _guards = [];
  static bool _asking = false;

  static void add(AppLeaveGuard guard) => _guards.add(guard);

  static void remove(AppLeaveGuard guard) => _guards.remove(guard);

  /// Asks every guarding page, the newest first, once each. Only when all
  /// agree does any of them give its work up; false as soon as one is kept,
  /// and while another question is still open.
  static Future<bool> confirm() async {
    if (_asking) return false;
    _asking = true;
    try {
      final agreed = <AppLeaveGuard>[];
      for (final guard in _guards.reversed.toList()) {
        if (!guard.guardsLeave) continue;
        if (!await guard.askLeave()) return false;
        agreed.add(guard);
      }
      for (final guard in agreed) {
        if (_guards.contains(guard)) guard.leave();
      }
      return true;
    } finally {
      _asking = false;
    }
  }

  @visibleForTesting
  static int get count => _guards.length;
}
