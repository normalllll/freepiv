import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/features/illust/logic/ugoira_playback.dart';
import 'package:freepiv/src/rust/third_party/pixiv_rs/pixiv/responses.dart';

/// Frames of [kib] KiB in all.
List<Uint8List> _frames(int kib) => [Uint8List(kib * 512), Uint8List(kib * 512)];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final budget = ugoiraIdleBudgetBytes;

  setUp(() {
    debugClearUgoiraCaches();
    ugoiraIdleBudgetBytes = 3 * 1024;
  });
  tearDown(() {
    debugClearUgoiraCaches();
    ugoiraIdleBudgetBytes = budget;
  });

  /// Opens [id], gives it [kib] KiB of frames and closes it again.
  void watch(int id, int kib) {
    final playback = UgoiraPlayback(id);
    debugRetainUgoiraFrames(id, _frames(kib));
    playback.dispose();
  }

  test('distinct animations watched one after another keep only the most recent within the budget', () {
    for (var id = 1; id <= 6; id++) {
      watch(id, 1);
    }
    expect(retainedUgoiraWorks, {4, 5, 6});
  });

  test('an animation opened again counts as the most recently opened', () {
    watch(1, 1);
    watch(2, 1);
    watch(3, 1);
    final again = UgoiraPlayback(1);
    again.dispose();
    watch(4, 1);
    expect(retainedUgoiraWorks, {1, 3, 4}, reason: 'the least recently opened goes first');
  });

  test('an animation playing or being exported is kept however much it holds', () {
    final playing = UgoiraPlayback(1);
    debugRetainUgoiraFrames(1, _frames(8));
    for (var id = 2; id <= 4; id++) {
      watch(id, 1);
    }
    expect(retainedUgoiraWorks, containsAll([1, 2, 3, 4]), reason: 'what is in use does not count against the rest');
    playing.dispose();
    expect(retainedUgoiraWorks, isNot(contains(1)), reason: 'once closed, it is too large to keep');
  });

  test('an animation larger than the budget is released when its playback closes', () {
    watch(1, 4);
    expect(retainedUgoiraWorks, isEmpty);
  });

  test('a load that failed keeps nothing once its playback closes', () {
    final failed = UgoiraPlayback(9);
    expect(retainedUgoiraWorks, contains(9), reason: 'kept while its playback offers a retry');
    failed.dispose();
    expect(retainedUgoiraWorks, isEmpty);
  });

  test('a GIF counts towards what an animation holds', () {
    final playback = UgoiraPlayback(1);
    debugRetainUgoiraFrames(1, _frames(1), gif: Uint8List(3 * 1024));
    playback.dispose();
    expect(retainedUgoiraWorks, isEmpty);
  });

  group('fetching and decoding', () {
    // A one-pixel PNG: a frame that decodes.
    final pixel = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');
    final metadata = UgoiraMetadataContent(
      zipUrls: const ZipUrls(medium: 'https://i.pximg.net/img-zip-ugoira/1.zip'),
      frames: const [
        Frame(file: '0.png', delay: 100),
        Frame(file: '1.png', delay: 100),
      ],
    );
    late List<String> asked;

    /// Sources whose ZIP unpacks to what [unpacked] gives for each download.
    void answer(List<Object> Function(int download) unpacked, {Future<Uint8List> Function(List<Uint8List>, List<int>)? composeGif}) {
      var downloads = 0;
      asked = [];
      ugoiraSources = UgoiraSources(
        metadata: (_) async => metadata,
        zip: (url, onProgress) async {
          asked.add('zip');
          return Uint8List.fromList([downloads++]);
        },
        unzip: (zip) async {
          asked.add('unzip');
          final answer = unpacked(zip.single);
          if (answer case [final Object error] when error is Error) throw error;
          return answer.cast<Uint8List>();
        },
        composeGif: composeGif ?? (frames, delays) async => Uint8List.fromList([71, 73, 70]),
      );
    }

    tearDown(() => ugoiraSources = const UgoiraSources());

    for (final (label, broken) in [
      ('a ZIP that cannot be unpacked', <Object>[StateError('corrupt archive')]),
      ('a ZIP with no frames', <Object>[]),
      (
        'a frame that cannot be decoded',
        <Object>[
          Uint8List.fromList([1, 2, 3]),
          Uint8List.fromList([4, 5]),
        ],
      ),
    ]) {
      test('$label fails, and a retry fetches the animation again and plays', () async {
        answer((download) => download == 0 ? broken : [pixel, pixel]);
        final playback = UgoiraPlayback(1);
        addTearDown(playback.dispose);
        await expectLater(playback.play(), throwsA(anything));
        expect(playback.phase, UgoiraPhase.failed);
        await playback.play();
        expect(playback.phase, UgoiraPhase.ready);
        expect(playback.frames, hasLength(2));
        expect(asked.where((step) => step == 'zip'), hasLength(2), reason: 'the broken download was not kept');
      });
    }

    test('a playback closed while it decodes keeps no frames', () async {
      answer((_) => [for (var index = 0; index < 40; index++) pixel]);
      final playback = UgoiraPlayback(1);
      final playing = playback.play();
      await Future<void>.delayed(Duration.zero);
      playback.dispose();
      await playing;
      expect(playback.frames, isNull);
    });

    test('a GIF made only to be saved composes the fetched frames without decoding them', () async {
      final composed = <List<Uint8List>>[];
      answer(
        (_) => [
          Uint8List.fromList([1]),
          Uint8List.fromList([2]),
        ],
        composeGif: (frames, delays) async {
          composed.add(frames);
          return Uint8List.fromList([71, 73, 70]);
        },
      );
      final gif = await remakeUgoiraGif(1, (_) {});
      expect(gif, [71, 73, 70]);
      expect(composed.single, hasLength(2), reason: 'undecodable frames are not decoded on the way');
    });

    test('a GIF already made is saved again as it is', () async {
      answer((_) => throw StateError('not fetched again'));
      final playback = UgoiraPlayback(1);
      debugRetainUgoiraFrames(1, _frames(1), gif: Uint8List.fromList([71, 73, 70]));
      playback.dispose();
      expect(await remakeUgoiraGif(1, (_) {}), [71, 73, 70]);
      expect(asked, isEmpty);
    });

    test('a GIF that cannot be composed from the fetched frames drops them, and a retry fetches fresh ones', () async {
      final bad = Uint8List.fromList([9]);
      answer(
        (download) => download == 0 ? [bad, bad] : [pixel, pixel],
        composeGif: (frames, delays) async {
          if (identical(frames.first, bad)) throw StateError('not a picture');
          return Uint8List.fromList([71, 73, 70]);
        },
      );
      await expectLater(remakeUgoiraGif(1, (_) {}), throwsStateError);
      expect(await remakeUgoiraGif(1, (_) {}), [71, 73, 70]);
      expect(asked.where((step) => step == 'zip'), hasLength(2), reason: 'the frames the GIF failed on were not kept');
    });

    test('a GIF failing to compose leaves a playback that shows the frames playing, with their delays', () async {
      var composes = 0;
      answer(
        (_) => [pixel, pixel],
        composeGif: (frames, delays) async {
          composes++;
          throw StateError('composer failed');
        },
      );
      final playing = UgoiraPlayback(1);
      addTearDown(playing.dispose);
      await playing.play();
      final images = playing.frames;
      await expectLater(remakeUgoiraGif(1, (_) {}), throwsStateError);
      expect(composes, 1);
      expect(playing.phase, UgoiraPhase.ready);
      expect(playing.frames, same(images), reason: 'its pictures are not disposed or replaced');
      expect(playing.delays, [100, 100], reason: 'and it keeps their timing');
    });
  });
}
