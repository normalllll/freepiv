import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/services/app_settings.dart';
import 'package:freepiv/core/utils/text_format.dart';
import 'package:freepiv/dev/sample_data.dart';
import 'package:freepiv/features/fanbox/logic.dart';
import 'package:freepiv/features/fanbox/login_logic.dart';
import 'package:freepiv/features/fanbox/login_platform.dart';
import 'package:freepiv/features/fanbox/session_key.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/error.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/fanbox.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

PixivError _refused(String body, [int status = 403]) => PixivError(kind: PixivErrorKind.httpStatus, message: '', status: status, body: body);
final _noKey = _refused('fanbox_session_key_required');
final _noProof = _refused('fanbox_session_proof_required');

/// FANBOX for every client of a test: which key it took, and whether it wants
/// proof before it sends a post.
class _Fanbox {
  String? registered;
  bool wantsProof = false;

  /// What a registration or proof answers with: the session it replaces the
  /// current one with, if any.
  Future<String?> Function() answer = () async => null;
  final calls = <String>[];
  int _keys = 0;
}

class _Api implements FanboxApi {
  _Api(this.fanbox, this.session);

  final _Fanbox fanbox;
  String session;

  @override
  Future<void> validateSession() async {
    if (session == 'bad') throw _refused('', 401);
  }

  @override
  Future<FanboxPost> getPost({required String postId}) async {
    fanbox.calls.add('post $postId as $session');
    final refusal = fanbox.registered == null
        ? _noKey
        : fanbox.wantsProof
        ? _noProof
        : null;
    await Future<void>.delayed(Duration.zero);
    if (refusal != null) throw refusal;
    return sampleFanboxPost(postId);
  }

  @override
  Future<void> likePost({required String postId}) async {
    fanbox.calls.add('like $postId');
    throw _noProof;
  }

  @override
  Future<FanboxAccount> getAccount() async => const FanboxAccount(userId: '7', name: 'Reader');

  @override
  Future<String> createSessionKey() async => 'key ${++fanbox._keys}';

  @override
  Future<String?> registerSessionKey({required String key, required String userId}) async {
    fanbox.calls.add('register $key for $userId');
    if (fanbox.registered != null) throw _refused('', 401);
    final replaced = await fanbox.answer();
    fanbox.registered = key;
    return replaced;
  }

  @override
  Future<String?> proveSessionKey({required String key, required String userId}) async {
    fanbox.calls.add('prove $key for $userId');
    final replaced = await fanbox.answer();
    if (key != fanbox.registered) throw _refused('', 401);
    fanbox.wantsProof = false;
    return replaced;
  }

  @override
  Future<void> useSession({required String session}) async => this.session = session;

  @override
  void dispose() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;
  late _Fanbox fanbox;

  /// How often the sign-in's browser was cleared.
  late int cleared;

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('fanbox_session_key');
    Hive.init(folder.path);
    fanbox = _Fanbox();
    cleared = 0;
    await AppSettings.initialize(store: SampleSettingsStore(sampleSettings));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(fanboxLoginChannel, (_) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => folder.path,
    );
  });
  tearDown(() async {
    await Hive.close();
    folder.deleteSync(recursive: true);
  });

  ProviderContainer open() {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        fanboxClientProvider.overrideWithValue((session, _) => _Api(fanbox, session)),
        fanboxBrowserDataProvider.overrideWithValue(() async => cleared++),
      ],
    );
    addTearDown(container.dispose);
    // As the pages showing FANBOX do.
    container.listen(fanboxApiProvider, (_, _) {}, onError: (_, _) {});
    return container;
  }

  /// Signed in on FANBOX's page in the app, or by a pasted session.
  Future<ProviderContainer> signedIn({bool inBrowser = true}) async {
    final container = open();
    expect(await container.read(fanboxSessionProvider.notifier).signIn('one', inBrowser: inBrowser), isTrue);
    await container.read(fanboxApiProvider.future);
    return container;
  }

  Future<Object?> read(ProviderContainer container, [String id = '1']) async {
    final subscription = container.listen(fanboxPostProvider(id), (_, _) {}, onError: (_, _) {});
    try {
      await container.read(fanboxPostProvider(id).future);
      return null;
    } catch (error) {
      return FanboxRefusal.of(error) ?? error;
    } finally {
      subscription.close();
    }
  }

  FanboxSession session(ProviderContainer container) => container.read(fanboxSessionProvider.notifier);
  Future<FanboxStoredKey?> key(ProviderContainer container) async => (await session(container).browserAccess())?.key;
  Future<Box<String>> store() => Hive.openBox<String>('fanbox');
  Iterable<String> sent(String call) => fanbox.calls.where((sent) => sent.startsWith(call));

  test('signing in on the page in the app registers nothing until FANBOX asks for it, then opens every post that waits', () async {
    final container = await signedIn();
    await pumpEventQueue();
    expect(fanbox.calls, isEmpty);

    expect(await Future.wait([read(container, '1'), read(container, '2'), read(container, '3')]), [null, null, null]);
    expect(sent('register'), ['register key 1 for 7']);
    expect(sent('post'), hasLength(6));
    expect((await key(container))!.registered, isTrue);
  });

  test('a pasted session, or one from before, registers nothing and is not asked for again on its own', () async {
    final pasted = await signedIn(inBrowser: false);
    expect(await read(pasted), FanboxRefusal.sessionKey);
    await pasted.pump();
    expect(await read(pasted), FanboxRefusal.sessionKey);
    expect(fanbox.calls, ['post 1 as one']);
    pasted.invalidate(fanboxPostProvider('1'));
    await read(pasted);
    expect(fanbox.calls, hasLength(2), reason: 'the reader asked');
    expect((await store()).keys, ['session']);
    pasted.dispose();
    await Hive.close();

    fanbox.calls.clear();
    final restored = open();
    expect(await read(restored), FanboxRefusal.sessionKey);
    expect(fanbox.calls, ['post 1 as one'], reason: 'starting the app is no sign-in');

    expect(await session(restored).signIn('one', inBrowser: true), isTrue);
    restored.invalidate(fanboxPostProvider('1'));
    expect(await read(restored), isNull, reason: 'the same session, now signed in here');
  });

  test('a session that needs no key works as before', () async {
    await (await store()).put('session', 'one');
    fanbox.registered = 'a browser';
    expect(await read(open()), isNull);
  });

  test('a registered key is kept across a restart and proves the session once for every post that waits', () async {
    var container = await signedIn();
    expect(await read(container), isNull);
    container.dispose();
    await Hive.close();

    fanbox
      ..calls.clear()
      ..wantsProof = true;
    container = open();
    expect(await Future.wait([read(container, '1'), read(container, '2'), read(container, '3')]), [null, null, null]);
    expect(sent('prove'), ['prove key 1 for 7']);
    expect(sent('register'), isEmpty);
  });

  test('a session whose key is elsewhere is left alone', () async {
    final container = await signedIn();
    fanbox
      ..registered = 'a browser'
      ..wantsProof = true;
    expect(await read(container), FanboxRefusal.sessionProof);
    expect(fanbox.calls, ['post 1 as one'], reason: 'no key is registered in its place');
  });

  test('a registered key FANBOX no longer knows is not replaced', () async {
    final container = await signedIn();
    expect(await read(container), isNull);
    fanbox
      ..registered = null
      ..calls.clear();
    expect(await read(container, '2'), FanboxRefusal.sessionKey);
    expect(sent('register'), isEmpty);
  });

  test('a proof FANBOX refuses is not tried for every post', () async {
    final container = await signedIn();
    await read(container);
    fanbox
      ..registered = 'another'
      ..wantsProof = true
      ..calls.clear();
    expect(await read(container, '2'), FanboxRefusal.sessionProof);
    expect(await read(container, '3'), FanboxRefusal.sessionProof);
    expect(fanbox.calls, ['post 2 as one', 'prove key 1 for 7', 'post 3 as one']);
  });

  test('what changes something on FANBOX is never sent twice', () async {
    final container = await signedIn();
    await read(container);
    fanbox.calls.clear();
    final api = await container.read(fanboxApiProvider.future);
    container.listen(fanboxOperationProvider('post:1'), (_, _) {});
    await container.read(fanboxOperationProvider('post:1').future);
    await container.read(fanboxOperationProvider('post:1').notifier).run(() => api.likePost(postId: '1'));
    expect(fanbox.calls, ['like 1']);
  });

  test('a replaced session goes on with its key, its drafts and the same client', () async {
    final container = await signedIn();
    final life = container.read(fanboxSessionLifeProvider);
    final api = await container.read(fanboxApiProvider.future);
    fanbox.answer = () async => 'two';
    expect(await read(container), isNull);
    expect(container.read(fanboxSessionProvider).value, 'two');
    expect((await store()).get('session'), 'two');
    expect((await key(container))!.key, 'key 1');
    expect(container.read(fanboxSessionLifeProvider), same(life));
    expect(await container.read(fanboxApiProvider.future), same(api));
    expect(fanbox.calls.last, 'post 1 as two');
  });

  test('a registration FANBOX turns down is not tried again', () async {
    final container = await signedIn();
    fanbox.answer = () async => throw _refused('', 401);
    expect(await read(container), FanboxRefusal.sessionKey);
    expect(await session(container).browserAccess(), isNull);
    container.invalidate(fanboxPostProvider('1'));
    await read(container);
    expect(sent('register'), hasLength(1));
  });

  test('a registration whose answer is lost says so, and its key goes on', () async {
    final container = await signedIn();
    for (final error in [const PixivError(kind: PixivErrorKind.httpClient, message: ''), _refused('', 503), _refused('fanbox_environment_blocked')]) {
      fanbox.answer = () async => throw error;
      container.invalidate(fanboxSessionKeyProvider);
      container.invalidate(fanboxPostProvider('1'));
      expect(await read(container), FanboxRefusal.of(error) ?? error);
      expect((await key(container))!.registered, isFalse);
    }
    // FANBOX had taken it all the same.
    fanbox
      ..answer = (() async => null)
      ..registered = 'key 1'
      ..wantsProof = true;
    container.invalidate(fanboxSessionKeyProvider);
    container.invalidate(fanboxPostProvider('1'));
    expect(await read(container), isNull);
    expect((await key(container))!.registered, isTrue);
  });

  for (final (name, leave) in [
    ('signing out', (ProviderContainer container) => session(container).signOut()),
    ('signing in as someone else', (ProviderContainer container) => session(container).signIn('other')),
  ]) {
    test('$name drops the key, and an answer that comes after changes nothing', () async {
      final container = await signedIn();
      final late = Completer<String?>();
      fanbox.answer = () => late.future;
      final reading = read(container);
      await pumpEventQueue();
      expect(await key(container), isNotNull);

      await leave(container);
      final after = Map.of((await store()).toMap());
      late.complete('two');
      await reading;
      await pumpEventQueue();
      expect((await store()).toMap(), after);
      expect(after.containsKey('session_access'), isFalse);
      expect(after['session'], isNot('two'));
      expect(container.read(fanboxSessionProvider).value, after['session']);
    });
  }

  test('a sign-in that is cancelled or fails allows nothing and keeps what there was', () async {
    final container = await signedIn(inBrowser: false);
    expect(await session(container).signIn('one', canCommit: () => false, inBrowser: true), isFalse);
    expect(await session(container).browserAccess(), isNull);

    expect(await session(container).signIn('one', inBrowser: true), isTrue);
    expect(await read(container), isNull);
    expect(await session(container).signIn('other', canCommit: () => false, inBrowser: true), isFalse);
    await expectLater(session(container).signIn('bad', inBrowser: true), throwsA(isA<PixivError>()));
    expect(container.read(fanboxSessionProvider).value, 'one');
    expect(await key(container), isNotNull);
    expect(await session(container).signIn('one'), isTrue, reason: 'the same session pasted again');
    expect(await key(container), isNotNull);
  });

  test('the browser sign-in allows a key only once it is verified and still wanted, and starts over without losing the session', () async {
    final container = await signedIn(inBrowser: false);
    final login = container.read(fanboxWebLoginProvider.notifier);
    expect(await login.check('two'), isFalse, reason: 'nobody began it');
    expect(login.begin(), isTrue);
    expect(await login.check('two', canCommit: () => false), isFalse, reason: 'FANBOX is still checking the browser');
    expect(await login.check('bad'), isFalse);
    final cancelled = login.check('two');
    login.cancel();
    expect(await cancelled, isFalse);
    expect(await session(container).browserAccess(), isNull);

    expect(await login.startOver(), isTrue);
    expect(cleared, 1);
    expect(container.read(fanboxSessionProvider).value, 'one');
    expect(login.begin(), isTrue);
    expect(await login.check('two'), isTrue);
    expect(container.read(fanboxSessionProvider).value, 'two');
    expect(await read(container), isNull);
    expect(sent('register'), hasLength(1));
  });

  test('what is stored for another session or cannot be read counts as nothing', () async {
    for (final stored in [
      jsonEncode({'session': 'another', 'userId': '7', 'key': 'k', 'registered': true}),
      '{',
      '[]',
      '{"session":"one","key":"k"}',
    ]) {
      await (await store()).putAll({'session': 'one', 'session_access': stored});
      expect(await session(open()).browserAccess(), isNull, reason: stored);
    }
  });

  test('the key is in no text a log could print', () {
    const key = FanboxStoredKey(key: 'secret', userId: '7');
    expect('$key ${const FanboxBrowserAccess(key: key)}', isNot(contains('secret')));
  });

  test('only the check of FANBOX itself holds the sign-in', () {
    expect(isFanboxBrowserCheck('https://www.fanbox.cc/pop?mode=register'), isTrue);
    for (final url in [null, '', 'https://www.fanbox.cc/', 'https://www.fanbox.cc/@popular', 'https://example.com/pop']) {
      expect(isFanboxBrowserCheck(url), isFalse, reason: url);
    }
  });
}
