import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freepiv/core/downloads/default_download_manager.dart';
import 'package:freepiv/core/downloads/download_engine.dart';
import 'package:freepiv/core/downloads/download_manager_contract.dart';
import 'package:freepiv/core/downloads/download_manager_configuration.dart';
import 'package:freepiv/core/downloads/download_models.dart';
import 'package:freepiv/core/downloads/download_permission_guard.dart';
import 'package:freepiv/core/downloads/download_store.dart';
import 'package:freepiv/core/downloads/media_saver.dart';

/// Records what the manager writes about each task.
class _RecordingStore implements DownloadStore {
  final events = <String>[];
  final jobs = <String, DownloadJob>{};
  final statuses = <String, DownloadStatus>{};
  final saveStates = <String, SaveState>{};
  final progresses = <String, double>{};
  final deletedIds = <String>{};

  /// The job written last.
  DownloadJob? get job => _last;
  DownloadJob? _last;

  DownloadStatus get status => statuses[_last?.id] ?? DownloadStatus.queued;
  SaveState get saveState => saveStates[_last?.id] ?? SaveState.none;

  /// While set, recording a job waits for it.
  Completer<void>? upsertGate;

  /// While set, recording a job fails with it.
  Object? upsertFailure;

  @override
  Future<void> upsertJob(DownloadJob job) async {
    if (upsertGate case final gate?) await gate.future;
    if (upsertFailure case final failure?) throw failure;
    jobs[job.id] = job;
    _last = job;
    deletedIds.remove(job.id);
    statuses.putIfAbsent(job.id, () => DownloadStatus.queued);
    events.add('job ${job.id} ${job.filename}');
  }

  @override
  Future<void> updateStatus(String jobId, DownloadStatus status, {String? error}) async {
    statuses[jobId] = status;
    events.add('status ${status.name}');
  }

  /// The task of [jobId] (the job written last by default) as the manager
  /// left it; null once deleted.
  DownloadTaskSnapshot? snapshot([String? jobId]) {
    final job = jobs[jobId ?? _last?.id];
    if (job == null || deletedIds.contains(job.id)) return null;
    return _snapshot(
      job.id,
      origin: job.origin,
      status: statuses[job.id] ?? DownloadStatus.queued,
      saveState: saveStates[job.id] ?? SaveState.none,
      progress: progresses[job.id] ?? 0,
    );
  }

  @override
  Future<void> deleteTask(String jobId) async {
    deletedIds.add(jobId);
    statuses.remove(jobId);
    saveStates.remove(jobId);
  }

  @override
  Future<void> updateProgress(String jobId, {int? receivedBytes, int? totalBytes, double? progress}) async {
    if (progress != null) progresses[jobId] = progress;
    events.add('progress $progress');
  }

  @override
  Future<void> updateSaveState(String jobId, SaveState state, {String? localPath, String? galleryAssetId, String? error}) async {
    saveStates[jobId] = state;
    events.add('save ${state.name}');
  }

  @override
  Future<void> appendLog(String jobId, String message) async => events.add('log');

  @override
  Future<List<DownloadTaskSnapshot>> listTasks({int? illustId, DownloadStatus? status, SaveState? saveState}) async => [
    ...failed,
    for (final id in jobs.keys) ?snapshot(id),
  ].where((task) => (status == null || task.status == status) && (saveState == null || task.saveState == saveState)).toList();

  @override
  Future<List<DownloadTaskSnapshot>> listRecoverableTasks() async =>
      [for (final id in jobs.keys) ?snapshot(id)].where((task) => task.status == DownloadStatus.running || task.status == DownloadStatus.queued).toList();

  @override
  Future<List<DownloadTaskSnapshot>> listPendingSaveTasks() async => [];

  @override
  Future<DownloadTaskSnapshot?> getTask(String jobId) async => snapshot(jobId);

  @override
  Future<DownloadJob?> getJob(String jobId) async => deletedIds.contains(jobId) ? null : jobs[jobId];

  /// Failed tasks [listTasks] reports besides the store's own.
  final failed = <DownloadTaskSnapshot>[];

  @override
  Future<void> close() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _IdleEngine implements DownloadEngine {
  /// The jobs sent to the network, by id.
  final started = <String>[];

  @override
  DownloadEngineType get type => DownloadEngineType.desktopRust;

  @override
  Stream<DownloadEngineEvent> get events => const Stream.empty();

  @override
  Future<void> initialize() async {}

  @override
  Future<List<DownloadEngineSnapshot>> syncActiveTasks() async => [];

  @override
  Future<void> start(List<DownloadJob> jobs) async => started.addAll([for (final job in jobs) job.id]);

  @override
  Future<void> acknowledge(Set<String> jobIds) async {}

  @override
  Future<void> cancel(String jobId) async {}

  @override
  Future<void> removeLeftovers(Set<String> keepPaths) async {}

  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Saver implements MediaSaver {
  final saved = <String>[];

  /// While set, writing the file of that name waits for it.
  final gates = <String, Completer<void>>{};

  @override
  Future<SaveResult> saveBytes({required DownloadJob job, required Uint8List bytes}) async {
    if (gates[job.filename] case final gate?) await gate.future;
    saved.add(job.filename);
    return SaveResult(path: 'out/${job.filename}', bytesWritten: bytes.length);
  }

  @override
  Future<SaveResult> saveDownloadedFile({required DownloadJob job, required DownloadedFile file}) => throw UnimplementedError();
}

int _one() => 1;

DownloadTaskSnapshot _snapshot(
  String id, {
  required DownloadOrigin origin,
  DownloadStatus status = DownloadStatus.failed,
  SaveState saveState = SaveState.none,
  double progress = 0,
}) => DownloadTaskSnapshot(
  id: id,
  origin: origin,
  source: const ArtworkSource(illustId: 2, title: 'Animation'),
  title: '2.gif',
  filename: '2.gif',
  status: status,
  saveState: saveState,
  receivedBytes: 0,
  totalBytes: 0,
  progress: progress,
  localPath: null,
  error: null,
  log: null,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

/// A failed GIF that no retry in this run can make again.
DownloadTaskSnapshot _failedGif(String id) => _snapshot(id, origin: ContentFile(generatedDownloadAddress('ugoira', id.split('/').last)));

void main() {
  late _RecordingStore store;
  late _Saver saver;
  late DefaultDownloadManager manager;
  late _IdleEngine engine;
  late _Ready guard;
  final zip = Uri.parse('https://i.pximg.net/img-zip-ugoira/img/1/2_ugoira600x600.zip');

  setUp(() async {
    store = _RecordingStore();
    saver = _Saver();
    engine = _IdleEngine();
    guard = _Ready();
    manager = DefaultDownloadManager(
      configuration: const DownloadManagerConfiguration(maxConcurrentDownloads: _one),
      store: store,
      engine: engine,
      mediaSaver: saver,
      permissionGuard: guard,
    );
    await manager.initialize();
  });
  tearDown(() => manager.dispose());

  test('a GIF is a download task from the start, with its progress, then saved', () async {
    final file = await manager.saveGenerated(
      origin: ContentFile(generatedDownloadAddress('ugoira', '2.gif')),
      source: const ArtworkSource(illustId: 2, title: 'Animation'),
      sourceUrl: zip,
      filename: '2.gif',
      generate: (onProgress) async {
        // The task exists and runs before the frames are composed.
        expect(store.events, ['job ${store.job!.id} 2.gif', 'status running']);
        onProgress(.5);
        await Future<void>.delayed(Duration.zero);
        return Uint8List.fromList([71, 73, 70]);
      },
    );
    expect(file.path, 'out/2.gif');
    expect(saver.saved, ['2.gif']);
    expect(store.events, containsAllInOrder(['status running', 'progress 0.5', 'progress 1.0', 'status downloaded', 'save saving', 'save saved']));
    expect(store.job!.source, isA<ArtworkSource>(), reason: 'it stays a task of the work');
    expect(store.job!.id, isNot('illust_2_page_0'), reason: 'it is not the work\'s first page');
  });

  test('a GIF that cannot be composed is a failed task with a log', () async {
    await expectLater(
      manager.saveGenerated(
        origin: ContentFile(generatedDownloadAddress('ugoira', '2.gif')),
        source: const ArtworkSource(illustId: 2, title: 'Animation'),
        sourceUrl: zip,
        filename: '2.gif',
        generate: (_) async => throw StateError('frames unavailable'),
      ),
      throwsStateError,
    );
    expect(store.events, containsAllInOrder(['status running', 'log', 'status failed']));
    expect(saver.saved, isEmpty);
  });

  test('a failed GIF is not retried by downloading its source as the GIF', () async {
    await expectLater(
      manager.saveGenerated(
        origin: ContentFile(generatedDownloadAddress('ugoira', '2.gif')),
        source: const ArtworkSource(illustId: 2, title: 'Animation'),
        sourceUrl: zip,
        filename: '2.gif',
        generate: (_) async => throw StateError('frames unavailable'),
      ),
      throwsStateError,
    );
    final job = store.job!;
    expect(job.url.scheme, generatedDownloadScheme, reason: 'the task names the GIF, not the ZIP');
    expect(job.url.toString(), isNot(contains('.zip')));
    store.events.clear();
    await expectLater(manager.retry(job.id), throwsA(isA<GeneratedDownloadRetryRefused>()));
    expect(store.events.where((event) => event.startsWith('status')), isEmpty, reason: 'nothing was queued');
    expect(saver.saved, isEmpty);
  });

  test('retrying all failed leaves generated files out', () async {
    store.failed.add(
      DownloadTaskSnapshot(
        id: 'image_ugoira/2.gif',
        origin: ContentFile(generatedDownloadAddress('ugoira', '2.gif')),
        source: const ArtworkSource(illustId: 2, title: 'Animation'),
        title: '2.gif',
        filename: '2.gif',
        status: DownloadStatus.failed,
        saveState: SaveState.none,
        receivedBytes: 0,
        totalBytes: 0,
        progress: 0,
        localPath: null,
        error: 'frames unavailable',
        log: null,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );
    await manager.retryFailed();
    expect(store.events, isEmpty);
  });
  group('cancelling and making again', () {
    final address = ContentFile(generatedDownloadAddress('ugoira', '2.gif'));
    const source = ArtworkSource(illustId: 2, title: 'Animation');
    final gif = Uint8List.fromList([71, 73, 70]);

    test('a GIF cancelled while it is made saves nothing and does not succeed or fail', () async {
      final composed = Completer<Uint8List>();
      final saving = manager.saveGenerated(origin: address, source: source, sourceUrl: zip, filename: '2.gif', generate: (_) => composed.future);
      await pumpEventQueue();
      await manager.cancel(store.job!.id);
      expect(store.status, DownloadStatus.cancelled);
      composed.complete(gif);
      await expectLater(saving, throwsA(isA<DownloadCancelled>()));
      expect(saver.saved, isEmpty);
      expect(store.status, DownloadStatus.cancelled, reason: 'not marked downloaded or failed');
      expect(store.events, isNot(contains('save saving')));
    });

    test('a GIF that fails after it was cancelled stays cancelled, not failed', () async {
      final composed = Completer<Uint8List>();
      final saving = manager.saveGenerated(origin: address, source: source, sourceUrl: zip, filename: '2.gif', generate: (_) => composed.future);
      await pumpEventQueue();
      await manager.cancel(store.job!.id);
      composed.completeError(StateError('stopped'));
      await expectLater(saving, throwsA(isA<DownloadCancelled>()));
      expect(store.status, DownloadStatus.cancelled);
    });

    test('a GIF deleted while it is made saves nothing', () async {
      final composed = Completer<Uint8List>();
      final saving = manager.saveGenerated(origin: address, source: source, sourceUrl: zip, filename: '2.gif', generate: (_) => composed.future);
      await pumpEventQueue();
      await manager.deleteTask(store.job!.id);
      composed.complete(gif);
      await expectLater(saving, throwsA(isA<DownloadCancelled>()));
      expect(saver.saved, isEmpty);
    });

    for (final cancelled in [false, true]) {
      test('a ${cancelled ? 'cancelled' : 'failed'} GIF with a way to make it again is made again by a retry', () async {
        final composed = Completer<Uint8List>();
        var remade = 0;
        final saving = manager.saveGenerated(
          origin: address,
          source: source,
          sourceUrl: zip,
          filename: '2.gif',
          generate: (_) => composed.future,
          remake: (onProgress) async {
            remade++;
            onProgress(.5);
            return gif;
          },
        );
        await pumpEventQueue();
        final id = store.job!.id;
        if (cancelled) {
          await manager.cancel(id);
          composed.complete(gif);
        } else {
          composed.completeError(StateError('frames unavailable'));
        }
        await expectLater(saving, throwsA(anything));
        expect(manager.canRemake(id), isTrue);
        expect(manager.canRetry(store.snapshot()!), isTrue);
        await manager.retry(id);
        await pumpEventQueue();
        expect(remade, 1);
        expect(saver.saved, ['2.gif']);
        expect(store.saveState, SaveState.saved);
        expect(manager.canRemake(id), isFalse, reason: 'a saved file is not made again');
      });
    }

    test('a GIF without a way to make it again is refused and points to its work', () async {
      final saving = manager.saveGenerated(
        origin: address,
        source: source,
        sourceUrl: zip,
        filename: '2.gif',
        generate: (_) async => throw StateError('no frames'),
      );
      await expectLater(saving, throwsStateError);
      expect(manager.canRetry(store.snapshot()!), isFalse);
      await expectLater(manager.retry(store.job!.id), throwsA(isA<GeneratedDownloadRetryRefused>()));
    });

    test('retrying all failed makes again the GIFs it can and leaves the others', () async {
      var remade = 0;
      await expectLater(
        manager.saveGenerated(
          origin: address,
          source: source,
          sourceUrl: zip,
          filename: '2.gif',
          generate: (_) async => throw StateError('no frames'),
          remake: (_) async {
            remade++;
            return gif;
          },
        ),
        throwsStateError,
      );
      store.failed
        ..add(store.snapshot()!)
        ..add(_failedGif('image_ugoira/3.gif'));
      await manager.retryFailed();
      await pumpEventQueue();
      expect(remade, 1);
      expect(saver.saved, ['2.gif']);
    });

    test('a deleted GIF is not made again', () async {
      await expectLater(
        manager.saveGenerated(
          origin: address,
          source: source,
          sourceUrl: zip,
          filename: '2.gif',
          generate: (_) async => throw StateError('no frames'),
          remake: (_) async => gif,
        ),
        throwsStateError,
      );
      final id = store.job!.id;
      await manager.deleteTask(id);
      expect(manager.canRemake(id), isFalse);
    });
  });
  group('one attempt at a time', () {
    final address = ContentFile(generatedDownloadAddress('ugoira', '2.gif'));
    const source = ArtworkSource(illustId: 2, title: 'Animation');
    final gif = Uint8List.fromList([71, 73, 70]);

    Future<DownloadedFile> start(Future<Uint8List> Function(void Function(double) onProgress) generate, {GenerateDownloadBytes? remake}) =>
        manager.saveGenerated(origin: address, source: source, sourceUrl: zip, filename: '2.gif', generate: generate, remake: remake);

    test('a retry right after a cancel makes B, and A finishing late changes nothing', () async {
      final a = Completer<Uint8List>(), b = Completer<Uint8List>();
      late void Function(double) aProgress;
      final first = start((onProgress) {
        aProgress = onProgress;
        return a.future;
      }, remake: (_) => b.future);
      await pumpEventQueue();
      final id = store.job!.id;
      await manager.cancel(id);
      await manager.retry(id);
      await pumpEventQueue();
      expect(store.status, DownloadStatus.running, reason: 'B is being made');
      aProgress(.9);
      a.complete(gif);
      await expectLater(first, throwsA(isA<DownloadCancelled>()));
      await pumpEventQueue();
      expect(saver.saved, isEmpty, reason: 'A saved nothing');
      expect(store.status, DownloadStatus.running);
      expect(store.progresses[id], 0, reason: 'A\'s progress does not show on B');
      b.complete(gif);
      await pumpEventQueue();
      expect(saver.saved, ['2.gif']);
      expect(store.saveState, SaveState.saved);
    });

    test('A failing after a retry replaced it leaves B running', () async {
      final a = Completer<Uint8List>(), b = Completer<Uint8List>();
      final first = start((_) => a.future, remake: (_) => b.future);
      await pumpEventQueue();
      final id = store.job!.id;
      await manager.cancel(id);
      await manager.retry(id);
      a.completeError(StateError('late failure'));
      await expectLater(first, throwsA(isA<DownloadCancelled>()));
      await pumpEventQueue();
      expect(store.status, DownloadStatus.running);
      b.complete(gif);
      await pumpEventQueue();
      expect(saver.saved, ['2.gif']);
    });

    test('a GIF deleted and asked for again saves only the new one', () async {
      final a = Completer<Uint8List>(), b = Completer<Uint8List>();
      final first = start((_) => a.future);
      await pumpEventQueue();
      await manager.deleteTask(store.job!.id);
      final second = start((_) => b.future);
      await pumpEventQueue();
      a.complete(gif);
      await expectLater(first, throwsA(isA<DownloadCancelled>()));
      expect(saver.saved, isEmpty);
      expect(store.status, DownloadStatus.running);
      b.complete(gif);
      await second;
      expect(saver.saved, ['2.gif']);
    });

    test('two first saves of one GIF at once make and save it once; the second is told it is already there', () async {
      var made = 0;
      Future<Uint8List> make(void Function(double) _) async {
        made++;
        return gif;
      }

      final results = await Future.wait([
        start(make).then<Object>((file) => file, onError: (Object error) => error),
        start(make).then<Object>((file) => file, onError: (Object error) => error),
      ]);
      expect(results.whereType<DownloadedFile>(), hasLength(1));
      expect(results.whereType<DownloadAlreadyQueued>(), hasLength(1));
      expect(made, 1);
      expect(saver.saved, ['2.gif']);
    });

    test('a GIF cancelled while its task is being recorded is never made', () async {
      final recorded = store.upsertGate = Completer<void>();
      var made = false;
      final saving = start((_) async {
        made = true;
        return gif;
      });
      await pumpEventQueue();
      await manager.cancel(DownloadJob.create(origin: address, source: source, url: address.address, saveTarget: const SaveTarget.downloadsFolder()).id);
      recorded.complete();
      await expectLater(saving, throwsA(isA<DownloadCancelled>()));
      expect(made, isFalse);
      expect(store.status, DownloadStatus.cancelled);
      expect(saver.saved, isEmpty);
    });

    test('a first save whose task cannot be recorded lets the next one through', () async {
      store.upsertFailure = StateError('disk full');
      await expectLater(start((_) async => gif), throwsStateError);
      store.upsertFailure = null;
      await start((_) async => gif);
      expect(saver.saved, ['2.gif']);
    });

    test('two retries while the folder is checked make the file once', () async {
      var remade = 0;
      await expectLater(
        start(
          (_) async => throw StateError('no frames'),
          remake: (_) async {
            remade++;
            return gif;
          },
        ),
        throwsStateError,
      );
      final id = store.job!.id;
      final check = guard.gate = Completer<void>();
      final retries = [manager.retry(id), manager.retry(id)];
      await pumpEventQueue();
      check.complete();
      await Future.wait(retries);
      await pumpEventQueue();
      expect(remade, 1);
      expect(saver.saved, ['2.gif']);
    });

    test('a retry cancelled while the folder is checked makes nothing', () async {
      var remade = 0;
      await expectLater(
        start(
          (_) async => throw StateError('no frames'),
          remake: (_) async {
            remade++;
            return gif;
          },
        ),
        throwsStateError,
      );
      final id = store.job!.id;
      final check = guard.gate = Completer<void>();
      final retry = manager.retry(id);
      await pumpEventQueue();
      await manager.cancel(id);
      check.complete();
      await retry;
      await pumpEventQueue();
      expect(remade, 0);
      expect(saver.saved, isEmpty);
    });
  });

  group('waiting its turn to be written', () {
    final address = ContentFile(generatedDownloadAddress('ugoira', '2.gif'));
    const source = ArtworkSource(illustId: 2, title: 'Animation');
    final gif = Uint8List.fromList([71, 73, 70]);

    /// Holds the save queue with another file being written.
    Future<DownloadedFile> holdQueue(Completer<void> gate) {
      saver.gates['other.png'] = gate;
      return manager.saveBytes(
        origin: ContentFile(Uri.parse('https://example.com/other.png')),
        source: const StandaloneSource(taskId: 'other', title: 'Other'),
        bytes: Uint8List.fromList([137, 80, 78, 71]),
        sourceUrl: Uri.parse('https://example.com/other.png'),
        filename: 'other.png',
      );
    }

    for (final deleted in [false, true]) {
      test('a GIF ${deleted ? 'deleted' : 'cancelled'} while another file is written is never written or reported saved', () async {
        final queue = Completer<void>();
        final other = holdQueue(queue);
        await pumpEventQueue();
        final saving = manager.saveGenerated(origin: address, source: source, sourceUrl: zip, filename: '2.gif', generate: (_) async => gif);
        await pumpEventQueue();
        final id = store.jobs.keys.firstWhere((id) => store.jobs[id]!.filename == '2.gif');
        expect(store.snapshot(id)!.status, DownloadStatus.running, reason: 'made, waiting, still cancellable');
        if (deleted) {
          await manager.deleteTask(id);
        } else {
          await manager.cancel(id);
        }
        queue.complete();
        await other;
        await expectLater(saving, throwsA(isA<DownloadCancelled>()));
        expect(saver.saved, ['other.png']);
        if (!deleted) expect(store.snapshot(id)!.status, DownloadStatus.cancelled);
      });
    }

    test('a GIF being written cannot be cancelled, and deleting it waits until it is written', () async {
      final writing = saver.gates['2.gif'] = Completer<void>();
      final saving = manager.saveGenerated(origin: address, source: source, sourceUrl: zip, filename: '2.gif', generate: (_) async => gif);
      await pumpEventQueue();
      final id = store.job!.id;
      expect(store.saveState, SaveState.saving);
      await manager.cancel(id);
      expect(store.status, DownloadStatus.downloaded, reason: 'nothing left to stop');
      var deleted = false;
      final deleting = manager.deleteTask(id).then((_) => deleted = true);
      await pumpEventQueue();
      expect(deleted, isFalse, reason: 'the record stays while its file is written');
      writing.complete();
      await saving;
      await deleting;
      expect(saver.saved, ['2.gif']);
      expect(store.snapshot(id), isNull);
    });
  });

  group('apart from transfers', () {
    final gif = Uint8List.fromList([71, 73, 70]);

    DownloadJob page(int index) => DownloadJob.create(
      origin: ArtworkPage(illustId: 9, pageIndex: index),
      source: const ArtworkSource(illustId: 9, title: 'Work'),
      url: Uri.parse('https://i.pximg.net/img-original/img/9_p$index.png'),
      saveTarget: const SaveTarget.downloadsFolder(),
    );

    for (final fails in [false, true]) {
      test('a GIF being made takes no transfer slot at one at a time, and ${fails ? 'failing' : 'finishing'} leaves the transfer going', () async {
        final made = Completer<Uint8List>();
        final saving = manager.saveGenerated(
          origin: ContentFile(generatedDownloadAddress('ugoira', '2.gif')),
          source: const ArtworkSource(illustId: 2, title: 'Animation'),
          sourceUrl: zip,
          filename: '2.gif',
          generate: (_) => made.future,
        );
        await pumpEventQueue();
        await manager.enqueue([page(0)]);
        expect(engine.started, [page(0).id]);
        if (fails) {
          made.completeError(StateError('no frames'));
          await expectLater(saving, throwsStateError);
        } else {
          made.complete(gif);
          await saving;
        }
        expect(engine.started, [page(0).id]);
        expect(store.snapshot(page(0).id)!.status, DownloadStatus.running);
      });
    }

    test('a GIF left running by the last run is failed, not sent to the network', () async {
      final last = _RecordingStore();
      final job = DownloadJob.create(
        origin: ContentFile(generatedDownloadAddress('ugoira', '4.gif')),
        source: const ArtworkSource(illustId: 4, title: 'Animation'),
        url: generatedDownloadAddress('ugoira', '4.gif'),
        filename: '4.gif',
        saveTarget: const SaveTarget.downloadsFolder(),
      );
      await last.upsertJob(job);
      await last.updateStatus(job.id, DownloadStatus.running);
      final relaunched = _IdleEngine();
      final next = DefaultDownloadManager(
        configuration: const DownloadManagerConfiguration(maxConcurrentDownloads: _one),
        store: last,
        engine: relaunched,
        mediaSaver: _Saver(),
        permissionGuard: _Ready(),
      );
      addTearDown(next.dispose);
      await next.initialize();
      expect(relaunched.started, isEmpty);
      expect(last.snapshot(job.id)!.status, DownloadStatus.failed);
    });

    test('a GIF queued in this run is left to the save that makes it, never failed or sent to the network', () async {
      final job = DownloadJob.create(
        origin: ContentFile(generatedDownloadAddress('ugoira', '3.gif')),
        source: const ArtworkSource(illustId: 3, title: 'Animation'),
        url: generatedDownloadAddress('ugoira', '3.gif'),
        filename: '3.gif',
        saveTarget: const SaveTarget.downloadsFolder(),
      );
      await store.upsertJob(job);
      await manager.refreshQueue();
      await manager.enqueue([page(0)]);
      expect(engine.started, [page(0).id], reason: 'the transfer starts');
      expect(store.snapshot(job.id)!.status, DownloadStatus.queued, reason: 'the GIF is left as it is');
    });

    test('a GIF queued by the last run is failed at launch, not sent to the network', () async {
      final last = _RecordingStore();
      final job = DownloadJob.create(
        origin: ContentFile(generatedDownloadAddress('ugoira', '5.gif')),
        source: const ArtworkSource(illustId: 5, title: 'Animation'),
        url: generatedDownloadAddress('ugoira', '5.gif'),
        filename: '5.gif',
        saveTarget: const SaveTarget.downloadsFolder(),
      );
      await last.upsertJob(job);
      final relaunched = _IdleEngine();
      final next = DefaultDownloadManager(
        configuration: const DownloadManagerConfiguration(maxConcurrentDownloads: _one),
        store: last,
        engine: relaunched,
        mediaSaver: _Saver(),
        permissionGuard: _Ready(),
      );
      addTearDown(next.dispose);
      await next.initialize();
      expect(relaunched.started, isEmpty);
      expect(last.snapshot(job.id)!.status, DownloadStatus.failed);
    });
  });
}

class _Ready implements DownloadPermissionGuard {
  /// While set, the check waits for it.
  Completer<void>? gate;

  @override
  Future<void> ensureReadyForDownload() async {
    if (gate case final gate?) await gate.future;
  }
}
