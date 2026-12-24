import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freepiv/core/utils/text_format.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/error.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/fanbox.dart';

import 'logic.dart';

/// Asks FANBOX for something that changes nothing there. When FANBOX first
/// wants the session's key, answers that ([FanboxSessionKey]) and asks once
/// more. A provider that builds from the answer watches the client; anything
/// else passes false for [watch].
Future<T> fanboxRead<T>(Ref ref, Future<T> Function(FanboxApi api) request, {bool watch = true}) async {
  final api = await (watch ? ref.watch(fanboxApiProvider.future) : ref.read(fanboxApiProvider.future));
  if (!ref.mounted) return request(api);
  final key = ref.read(fanboxSessionKeyProvider);
  final answered = key.answered;
  final PixivError refused;
  try {
    return await request(api);
  } on PixivError catch (error) {
    if (FanboxRefusal.of(error)?.concernsKey != true) rethrow;
    refused = error;
  }
  if (!await key.answer(api, FanboxRefusal.of(refused)!, since: answered)) throw refused;
  try {
    return await request(api);
  } on PixivError catch (error) {
    if (FanboxRefusal.of(error)?.concernsKey == true) key.answerDidNotHelp();
    rethrow;
  }
}

/// Answers FANBOX when it wants a session's key before it sends posts, for one
/// session.
///
/// Signing in on FANBOX's page in the app covers the key that sign-in needs:
/// it is registered the first time FANBOX asks for one, and proves the session
/// after that. Any other session is left as it is, and so is one with a key
/// registered elsewhere, such as in the browser: the reader signs in again.
class FanboxSessionKey {
  FanboxSessionKey(this._session) : _signIn = _session.signInToken;

  /// How long an answer FANBOX did not take keeps others from being tried, and
  /// how long one that did not get through does.
  static const refusedPause = Duration(minutes: 1);
  static const lostPause = Duration(seconds: 5);

  final FanboxSession _session;
  final Object _signIn;
  Future<bool>? _answering;
  ({PixivError? lost, DateTime at})? _failure;

  /// How many answers FANBOX has taken. A request refused before another
  /// answer was taken need only be sent again.
  int get answered => _answered;
  int _answered = 0;

  /// Answers [refusal] once for every request that waits for it. False when
  /// only a new sign-in helps; throws when the answer did not get through.
  Future<bool> answer(FanboxApi api, FanboxRefusal refusal, {required int since}) async {
    if (_answered != since) return true;
    if (_answering case final answering?) return answering;
    if (_failure case (:final lost, :final at) when DateTime.now().difference(at) < (lost == null ? refusedPause : lostPause)) {
      if (lost != null) throw lost;
      return false;
    }
    final answering = _answering = _answer(api, refusal);
    try {
      return await answering;
    } finally {
      _answering = null;
    }
  }

  /// FANBOX took an answer and refused the same way again.
  void answerDidNotHelp() => _failure = (lost: null, at: DateTime.now());

  Future<bool> _answer(FanboxApi api, FanboxRefusal refusal) async {
    try {
      final access = await _session.browserAccess();
      if (access == null) return false;
      final String? replaced;
      switch ((refusal, access.key)) {
        case (FanboxRefusal.sessionKey, final key) when key == null || !key.registered:
          final registering = key ?? FanboxStoredKey(key: await api.createSessionKey(), userId: (await api.getAccount()).userId);
          // Kept before it is sent: FANBOX may take a key whose answer is lost.
          if (!await _session.storeBrowserAccess(FanboxBrowserAccess(key: registering), signIn: _signIn)) return false;
          replaced = await api.registerSessionKey(key: registering.key, userId: registering.userId);
          if (!await _session.storeBrowserAccess(FanboxBrowserAccess(key: registering.taken), signIn: _signIn)) return false;
        case (FanboxRefusal.sessionProof, final key?):
          replaced = await api.proveSessionKey(key: key.key, userId: key.userId);
          if (!key.registered && !await _session.storeBrowserAccess(FanboxBrowserAccess(key: key.taken), signIn: _signIn)) return false;
        default:
          return false;
      }
      if (replaced != null) {
        if (!await _session.replaceWith(replaced, signIn: _signIn)) return false;
        await api.useSession(session: replaced);
      }
      if (!identical(_signIn, _session.signInToken)) return false;
      _answered++;
      _failure = null;
      return true;
    } on PixivError catch (error) {
      // Neither a blocked environment nor a busy server is an answer to the key.
      final refused = const {400, 401, 403}.contains(error.status) && FanboxRefusal.of(error) != FanboxRefusal.environment;
      _failure = (lost: refused ? null : error, at: DateTime.now());
      // This sign-in's registration was turned down: it is not tried again.
      if (refused && error.status != 403 && refusal == FanboxRefusal.sessionKey) await _session.storeBrowserAccess(null, signIn: _signIn);
      if (refused) return false;
      rethrow;
    }
  }
}

final fanboxSessionKeyProvider = Provider<FanboxSessionKey>((ref) {
  ref.watch(fanboxSessionLifeProvider);
  return FanboxSessionKey(ref.read(fanboxSessionProvider.notifier));
});
