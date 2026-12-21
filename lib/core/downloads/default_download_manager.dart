// Public dependency-injection parameter names intentionally differ from the
// private backing fields.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:freepiv/core/downloads/download_engine.dart';
import 'package:freepiv/core/downloads/download_file_system.dart';
import 'package:freepiv/core/downloads/download_manager_contract.dart';
import 'package:freepiv/core/downloads/download_manager_configuration.dart';
import 'package:freepiv/core/downloads/download_models.dart';
import 'package:freepiv/core/downloads/download_permission_guard.dart';
import 'package:freepiv/core/downloads/download_store.dart';
import 'package:freepiv/core/downloads/download_validator.dart';
import 'package:freepiv/core/downloads/media_saver.dart';
import 'package:freepiv/core/downloads/platform/desktop_media_saver.dart';
import 'package:freepiv/core/downloads/platform/native_download_engine.dart';
import 'package:freepiv/core/downloads/platform/rust_io_download_engine.dart';

final class DefaultDownloadManager implements DownloadManager {
  DefaultDownloadManager({
    required DownloadManagerConfiguration configuration,
    DownloadStore? store,
    DownloadEngine? engine,
    MediaSaver? mediaSaver,
    DownloadPermissionGuard? permissionGuard,
  }) : _configuration = configuration,
       _store = store,
       _engine = engine,
       _mediaSaver = mediaSaver,
       _permissionGuard = permissionGuard;

  final DownloadManagerConfiguration _configuration;
  DownloadStore? _store;
  DownloadEngine? _engine;
  MediaSaver? _mediaSaver;
  DownloadPermissionGuard? _permissionGuard;
  StreamSubscription<void>? _engineSubscription;
  Future<void>? _initializing;
  bool _initialized = false;
  bool _pumpingQueue = false;
  bool _queuePumpRequested = false;
  bool _ownsStore = false;
  bool _disposed = false;
  final _jobs = <String, DownloadJob>{};

  /// How to make each generated file again, for a retry in this run.
  final _remakes = <String, GenerateDownloadBytes>{};

  /// The attempt making each generated file now. Cancelling or deleting the
  /// task ends it, and a later attempt replaces it; an attempt that is no
  /// longer the current one writes nothing about its task.
  final _attempts = <String, int>{};
  var _lastAttempt = 0;

  /// Generated files being written out now, which can no longer be stopped.
  final _writing = <String, Future<void>>{};

  int _beginAttempt(String jobId) => _attempts[jobId] = ++_lastAttempt;

  bool _isAttempt(String jobId, int attempt) => !_disposed && _attempts[jobId] == attempt;

  void _endAttempt(String jobId, int attempt) {
    if (_attempts[jobId] == attempt) _attempts.remove(jobId);
  }

  final _saves = <String, Future<void>>{};
  // Saves run one at a time, apart from the engine's events.
  Future<void> _saveTail = Future<void>.value();
  final _waiters = <String, Completer<DownloadedFile>>{};

  @override
  Future<void> initialize() {
    if (_disposed) {
      return Future<void>.error(StateError('DownloadManager has been disposed.'));
    }
    if (_initialized) {
      return Future<void>.value();
    }
    return _initializing ??= _initializeWithReset();
  }

  Future<void> _initializeWithReset() async {
    try {
      await _initialize();
    } catch (_) {
      await _engineSubscription?.cancel();
      _engineSubscription = null;
      _initialized = false;
      _initializing = null;
      rethrow;
    }
  }

  Future<void> _initialize() async {
    if (_initialized) {
      return;
    }

    final components = _createPlatformComponents();
    if (_store == null) {
      _store = DriftDownloadStore.open();
      _ownsStore = true;
    }
    if (_engine == null && (Platform.isAndroid || Platform.isIOS)) {
      await _retireNativeDownloads();
    }
    _engine ??= components.engine;
    _mediaSaver ??= components.mediaSaver;
    _permissionGuard ??= components.permissionGuard;
    await _activeEngine.initialize();
    _engineSubscription = _activeEngine.events
        .asyncMap(_handleEngineEvent)
        .listen(
          (_) {},
          onError: (Object error, StackTrace stackTrace) {
            // An event failure must not terminate processing of later native events.
            Zone.current.handleUncaughtError(error, stackTrace);
          },
        );
    // Before anything can start: every temporary file now is from an old run.
    await _removeTemporaryLeftovers();
    _initialized = true;
    await _recoverLastRun();
  }

  /// Keeps the files a save still needs: one to finish and one to retry.
  Future<void> _removeTemporaryLeftovers() async {
    final saving = await _activeStore.listPendingSaveTasks();
    final failed = await _activeStore.listTasks(saveState: SaveState.failed);
    await _activeEngine.removeLeftovers({
      for (final task in [...saving, ...failed])
        if (task.localPath case final path? when path.isNotEmpty) path,
    });
  }

  Future<void> _retireNativeDownloads() async {
    final legacy = NativeDownloadEngine(type: Platform.isAndroid ? DownloadEngineType.androidOkHttpForeground : DownloadEngineType.iosUrlSession);
    await legacy.initialize();
    try {
      final snapshots = await legacy.syncActiveTasks();
      for (final snapshot in snapshots) {
        await _activeStore.applyEngineSnapshot(snapshot);
        if (snapshot.status == DownloadStatus.running || snapshot.status == DownloadStatus.paused) {
          await legacy.cancel(snapshot.jobId);
          await _activeStore.updateStatus(snapshot.jobId, DownloadStatus.failed, error: 'Download transport changed. Retry to continue with Rust.');
        }
      }
      // Preserve any completion that raced with cancellation before discarding
      // the legacy snapshot. Pending saves are recovered by sync().
      bool isPending(DownloadEngineSnapshot snapshot) =>
          snapshot.saveState == SaveState.saving || snapshot.status == DownloadStatus.running || snapshot.status == DownloadStatus.paused;
      var finalSnapshots = await legacy.syncActiveTasks();
      for (var attempt = 0; attempt < 40 && finalSnapshots.any(isPending); attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        finalSnapshots = await legacy.syncActiveTasks();
      }
      if (finalSnapshots.any(isPending)) {
        throw const DownloadException('Previous downloads are still finishing. Try again shortly.');
      }
      for (final snapshot in finalSnapshots) {
        if (snapshot.saveState == SaveState.saved || snapshot.saveState == SaveState.failed) await _activeStore.applyEngineSnapshot(snapshot);
      }
      await legacy.acknowledge({
        for (final snapshot in finalSnapshots)
          if (snapshot.saveState != SaveState.saving) snapshot.jobId,
      });
    } finally {
      await legacy.dispose();
    }
  }

  @override
  Future<void> ensureReadyForDownloads() async {
    await _ensureInitialized();
    await _activePermissionGuard.ensureReadyForDownload();
  }

  @override
  Future<int> enqueue(List<DownloadJob> jobs) async {
    await _ensureInitialized();
    final normalizedJobs = [for (final job in jobs) _normalizeJob(job)];
    if (normalizedJobs.isEmpty) {
      return 0;
    }
    await _activePermissionGuard.ensureReadyForDownload();
    var enqueued = 0;
    for (final job in normalizedJobs) {
      final activeTask = await _activeTaskForJob(job);
      if (activeTask != null) {
        continue;
      }
      _jobs[job.id] = job;
      await _activeStore.upsertJob(job);
      enqueued += 1;
    }

    if (enqueued == 0) {
      throw const DownloadAlreadyQueued();
    }

    await _pumpQueue();
    return enqueued;
  }

  @override
  Future<void> refreshQueue() async {
    await _ensureInitialized();
    await _pumpQueue();
  }

  @override
  Future<DownloadedFile> download({
    required DownloadOrigin origin,
    required DownloadSource source,
    DownloadPart? part,
    required Uri url,
    String? filename,
    DownloadNetworkOptions networkOptions = const DownloadNetworkOptions(),
    DownloadValidationOptions validation = const DownloadValidationOptions(),
    String? title,
    String? thumbnailUrl,
  }) async {
    await _ensureInitialized();
    final job = DownloadJob.create(
      origin: origin,
      source: source,
      part: part,
      url: url,
      filename: filename ?? safeDownloadFilename(origin.defaultFilename(url)),
      networkOptions: networkOptions,
      validation: validation,
      saveTarget: _defaultSaveTarget(),
      title: title,
      thumbnailUrl: thumbnailUrl,
    );
    final waiter = Completer<DownloadedFile>();
    _waiters[job.id] = waiter;
    try {
      await enqueue([job]);
    } catch (_) {
      _waiters.remove(job.id);
      rethrow;
    }
    return waiter.future;
  }

  @override
  Future<DownloadedFile> saveBytes({
    required DownloadOrigin origin,
    required DownloadSource source,
    DownloadPart? part,
    required Uint8List bytes,
    required Uri sourceUrl,
    String? filename,
    DownloadValidationOptions validation = const DownloadValidationOptions(),
    String? title,
    String? thumbnailUrl,
  }) async {
    await _ensureInitialized();
    await _activePermissionGuard.ensureReadyForDownload();
    final job = DownloadJob.create(
      origin: origin,
      source: source,
      part: part,
      url: sourceUrl,
      filename: filename ?? safeDownloadFilename(origin.defaultFilename(sourceUrl)),
      validation: validation,
      saveTarget: _defaultSaveTarget(),
      title: title,
      thumbnailUrl: thumbnailUrl,
    );
    final activeTask = await _activeTaskForJob(job);
    if (activeTask != null) {
      throw const DownloadAlreadyQueued();
    }

    await validateDownloadedBytes(bytes, validation: job.validation);
    _jobs[job.id] = job;
    await _activeStore.upsertJob(job);
    await _activeStore.updateStatus(job.id, DownloadStatus.running);
    await _activeStore.updateProgress(job.id, receivedBytes: bytes.lengthInBytes, totalBytes: bytes.lengthInBytes, progress: 1);
    await _activeStore.updateStatus(job.id, DownloadStatus.downloaded);
    await _activeStore.updateSaveState(job.id, SaveState.saving);
    return _inSaveOrder(() async {
      try {
        final result = await _activeMediaSaver.saveBytes(job: job, bytes: bytes);
        await _activeStore.updateSaveState(job.id, SaveState.saved, localPath: result.path, galleryAssetId: result.galleryAssetId);
        return DownloadedFile(path: result.path, bytesWritten: result.bytesWritten);
      } catch (error, stackTrace) {
        await _activeStore.appendLog(
          job.id,
          'Save bytes failed.\n'
          'sourceUrl=$sourceUrl\n'
          'bytes=${bytes.lengthInBytes}\n'
          'filename=${job.filename}\n'
          'saveTarget=${job.saveTarget.toJson()}\n'
          'error=$error\n'
          'stackTrace=$stackTrace',
        );
        await _activeStore.updateSaveState(job.id, SaveState.failed, error: error.toString());
        throw DownloadException('Failed to save downloaded file', error);
      }
    });
  }

  @override
  Future<DownloadedFile> saveGenerated({
    required DownloadOrigin origin,
    required DownloadSource source,
    required Uri sourceUrl,
    required String filename,
    required GenerateDownloadBytes generate,
    GenerateDownloadBytes? remake,
    String? title,
    String? thumbnailUrl,
  }) async {
    if (!isGeneratedDownload(origin)) {
      throw ArgumentError.value(origin, 'origin', 'A generated file needs a generatedDownloadAddress origin');
    }
    await _ensureInitialized();
    await _activePermissionGuard.ensureReadyForDownload();
    // The task's address is the generated file's own, so nothing can download
    // the source in its place.
    final job = DownloadJob.create(
      origin: origin,
      source: source,
      url: (origin as ContentFile).address,
      filename: filename,
      saveTarget: _defaultSaveTarget(),
      title: title,
      thumbnailUrl: thumbnailUrl,
    );
    // Claimed before anything is awaited, so two saves of one file cannot
    // both find it free; released again if the task cannot be set up.
    if (_attempts.containsKey(job.id)) throw const DownloadAlreadyQueued();
    final attempt = _beginAttempt(job.id);
    try {
      if (await _activeTaskForJob(job) != null) throw const DownloadAlreadyQueued();
      _jobs[job.id] = job;
      if (remake != null) _remakes[job.id] = remake;
      await _activeStore.upsertJob(job);
    } catch (_) {
      _endAttempt(job.id, attempt);
      rethrow;
    }
    // Cancelled or deleted while the task was being recorded: it is not made.
    if (!_isAttempt(job.id, attempt)) {
      if (await _activeStore.getTask(job.id) case final task? when task.status == DownloadStatus.queued) {
        await _activeStore.updateStatus(job.id, DownloadStatus.cancelled);
      }
      throw const DownloadCancelled();
    }
    return _generate(job, generate, sourceUrl: sourceUrl, attempt: attempt);
  }

  @override
  bool canRemake(String jobId) => _remakes.containsKey(jobId);

  /// Makes [job]'s file with [generate] as [attempt] and saves it. The task
  /// can be cancelled or deleted until its file is being written: then
  /// nothing is saved and [DownloadCancelled] is thrown. An attempt that is no
  /// longer current (cancelled, deleted or replaced) changes nothing about
  /// the task.
  Future<DownloadedFile> _generate(DownloadJob job, GenerateDownloadBytes generate, {required Uri sourceUrl, required int attempt}) async {
    bool current() => _isAttempt(job.id, attempt);
    if (current()) await _activeStore.updateStatus(job.id, DownloadStatus.running);
    final Uint8List bytes;
    try {
      bytes = await generate((progress) {
        if (current()) unawaited(_activeStore.updateProgress(job.id, progress: progress.clamp(0, 1).toDouble()));
      });
      await validateDownloadedBytes(bytes, validation: job.validation);
    } catch (error, stackTrace) {
      if (!current()) throw const DownloadCancelled();
      _endAttempt(job.id, attempt);
      await _activeStore.appendLog(
        job.id,
        'Generating the file failed.\n'
        'sourceUrl=$sourceUrl\n'
        'filename=${job.filename}\n'
        'error=$error\n'
        'stackTrace=$stackTrace',
      );
      await _activeStore.updateStatus(job.id, DownloadStatus.failed, error: error.toString());
      rethrow;
    }
    if (!current()) throw const DownloadCancelled();
    // Made and waiting its turn to be written, which it can still be
    // cancelled before.
    await _activeStore.updateProgress(job.id, receivedBytes: bytes.lengthInBytes, totalBytes: bytes.lengthInBytes, progress: 1);
    return _inSaveOrder(() async {
      if (!current() || !await _stillWanted(job.id) || !current()) {
        _endAttempt(job.id, attempt);
        throw const DownloadCancelled();
      }
      // From here the file is being written: nothing stops it, and deleting
      // the task waits for it, so no file is left without its record.
      final written = Completer<void>();
      _writing[job.id] = written.future;
      try {
        await _activeStore.updateStatus(job.id, DownloadStatus.downloaded);
        await _activeStore.updateSaveState(job.id, SaveState.saving);
        final result = await _activeMediaSaver.saveBytes(job: job, bytes: bytes);
        await _activeStore.updateSaveState(job.id, SaveState.saved, localPath: result.path, galleryAssetId: result.galleryAssetId);
        _remakes.remove(job.id);
        return DownloadedFile(path: result.path, bytesWritten: result.bytesWritten);
      } catch (error, stackTrace) {
        await _activeStore.appendLog(
          job.id,
          'Save generated file failed.\n'
          'filename=${job.filename}\n'
          'error=$error\n'
          'stackTrace=$stackTrace',
        );
        await _activeStore.updateSaveState(job.id, SaveState.failed, error: error.toString());
        throw DownloadException('Failed to save generated file', error);
      } finally {
        _endAttempt(job.id, attempt);
        _writing.remove(job.id);
        written.complete();
      }
    });
  }

  /// Whether the task of [jobId] is still there and not cancelled.
  Future<bool> _stillWanted(String jobId) async {
    final task = await _activeStore.getTask(jobId);
    return task != null && task.status != DownloadStatus.cancelled;
  }

  @override
  Future<void> pause(String jobId) async {
    await _ensureInitialized();
    await _activeEngine.pause(jobId);
  }

  @override
  Future<void> resume(String jobId) async {
    await _ensureInitialized();
    await _activeEngine.resume(jobId);
  }

  @override
  Future<void> cancel(String jobId) async {
    // A generated file being written can no longer be stopped; one being
    // made stops counting at once, before anything else is awaited.
    if (_writing.containsKey(jobId)) return;
    _attempts.remove(jobId);
    await _ensureInitialized();
    final task = await _activeStore.getTask(jobId);
    if (task == null ||
        task.status == DownloadStatus.failed ||
        task.status == DownloadStatus.cancelled ||
        task.status == DownloadStatus.downloaded ||
        task.saveState == SaveState.saving ||
        task.saveState == SaveState.saved) {
      return;
    }
    // A transfer the engine holds reports its own end. A task it does not hold
    // has none to stop, even when its row says running: it is about to start.
    final snapshots = await _activeEngine.syncActiveTasks();
    if (snapshots.any((item) => item.jobId == jobId)) {
      await _activeEngine.cancel(jobId);
      return;
    }
    await _activeStore.updateStatus(jobId, DownloadStatus.cancelled);
    _completeWithError(jobId, const DownloadException('Download cancelled'));
    // A start that read the row just before this write has happened by now.
    await _activeEngine.cancel(jobId);
    await _pumpQueue();
  }

  @override
  Future<void> deleteTask(String jobId) async {
    await _ensureInitialized();
    _attempts.remove(jobId);
    // A generated file being written keeps its record until it is written.
    if (_writing[jobId] case final writing?) await writing;
    final task = await _activeStore.getTask(jobId);
    if (task == null) {
      return;
    }

    _jobs.remove(jobId);
    _remakes.remove(jobId);
    _attempts.remove(jobId);
    _completeWithError(jobId, const DownloadException('Download task deleted'));
    await _activeStore.deleteTask(jobId);
    // After the row is gone, so that a start that just read it is stopped too.
    await _activeEngine.cancel(jobId);
    await _activeEngine.acknowledge({jobId});
    await _pumpQueue();
  }

  @override
  Future<void> retry(String jobId) async {
    await _ensureInitialized();
    final job = await _activeStore.getJob(jobId);
    if (job == null) {
      throw DownloadException('Download task does not exist: $jobId');
    }
    if (isGeneratedDownload(job.origin)) {
      final remake = _remakes[jobId];
      if (remake == null) {
        await _activeStore.appendLog(jobId, 'Retry refused: the app made this file; it is made again from its work.');
        throw const GeneratedDownloadRetryRefused();
      }
      // One attempt at a time: a retry while one runs, or while the folder
      // or permission is checked for another retry, adds nothing.
      if (_attempts.containsKey(jobId) || _writing.containsKey(jobId)) return;
      final attempt = _beginAttempt(jobId);
      try {
        await _activePermissionGuard.ensureReadyForDownload();
      } catch (_) {
        _endAttempt(jobId, attempt);
        rethrow;
      }
      if (!_isAttempt(jobId, attempt)) return;
      await _activeStore.appendLog(jobId, 'Retry requested. Making the file again.');
      await _activeStore.updateSaveState(jobId, SaveState.none);
      await _activeStore.updateProgress(jobId, receivedBytes: 0, totalBytes: 0, progress: 0);
      // The task shows how the new attempt goes; its failure is recorded there.
      unawaited(_generate(job, remake, sourceUrl: job.url, attempt: attempt).then<void>((_) {}, onError: (Object _) {}));
      return;
    }

    final task = await _activeStore.getTask(jobId);
    if (task?.status == DownloadStatus.downloaded && task?.saveState == SaveState.failed) {
      final localPath = task?.localPath;
      if (localPath != null && localPath.isNotEmpty && await File(localPath).exists()) {
        await _activeStore.appendLog(jobId, 'Retry requested for save failure. Local file exists, retrying save only. path=$localPath');
        await retrySave(jobId);
        return;
      }
      await _activeStore.appendLog(jobId, 'Retry requested for save failure, but the local file is missing. Re-downloading. path=${localPath ?? '<null>'}');
    } else {
      await _activeStore.appendLog(jobId, 'Retry requested. Re-queueing download.');
    }

    await _activeStore.updateSaveState(jobId, SaveState.none);
    await enqueue([job]);
  }

  @override
  Future<void> retrySave(String jobId) async {
    await _ensureInitialized();
    final snapshot = await _activeStore.getTask(jobId);
    final job = await _activeStore.getJob(jobId);
    final localPath = snapshot?.localPath;
    if (snapshot == null || job == null || localPath == null || localPath.isEmpty) {
      throw DownloadException('Download task has no local file to save: $jobId');
    }
    if (!await File(localPath).exists()) {
      await _activeStore.appendLog(jobId, 'Save retry could not use local file because it no longer exists. path=$localPath');
      throw DownloadException('Downloaded local file does not exist: $localPath');
    }

    await _activePermissionGuard.ensureReadyForDownload();
    await _activeStore.appendLog(jobId, 'Retrying save only. path=$localPath target=${job.saveTarget.toJson()}');
    await _saveCompletedFile(job, DownloadedFile(path: localPath, bytesWritten: snapshot.receivedBytes));
  }

  @override
  Future<List<DownloadTaskSnapshot>> listTasks({int? illustId, DownloadStatus? status, SaveState? saveState}) async {
    await _ensureInitialized();
    return _activeStore.listTasks(illustId: illustId, status: status, saveState: saveState);
  }

  @override
  Stream<List<DownloadTaskSnapshot>> watchTasks({int? illustId}) {
    return _activeStore.watchTasks(illustId: illustId);
  }

  @override
  Stream<DownloadTaskSnapshot?> watchTask(String jobId) {
    return _activeStore.watchTask(jobId);
  }

  @override
  Stream<DownloadSummary> watchSummary({int? illustId}) {
    return _activeStore.watchSummary(illustId: illustId);
  }

  @override
  Future<void> sync() async {
    await _ensureInitialized();
    // Events keep the rows of this process current; a snapshot could only
    // write an older state over them.
    await _pumpQueue();
  }

  /// For launch only. A running row with no transfer, or a save with no one
  /// working on it, is left over from the old process then. Later, the same
  /// rows are work this process is still doing.
  Future<void> _recoverLastRun() async {
    final snapshots = await _activeEngine.syncActiveTasks();
    final activeIds = <String>{};
    final nativeSavingIds = <String>{};
    final terminalSnapshotIds = <String>{};
    for (final snapshot in snapshots) {
      if (snapshot.jobId.isEmpty) {
        continue;
      }
      if (snapshot.status == DownloadStatus.running || snapshot.status == DownloadStatus.paused || snapshot.saveState == SaveState.saving) {
        activeIds.add(snapshot.jobId);
      }
      if (snapshot.saveState == SaveState.saving) {
        nativeSavingIds.add(snapshot.jobId);
      }
      if (snapshot.status == DownloadStatus.failed ||
          snapshot.status == DownloadStatus.cancelled ||
          snapshot.saveState == SaveState.saved ||
          snapshot.saveState == SaveState.failed) {
        terminalSnapshotIds.add(snapshot.jobId);
      }
      await _activeStore.applyEngineSnapshot(snapshot);
    }
    await _activeEngine.acknowledge(terminalSnapshotIds);

    final recoverableTasks = await _activeStore.listRecoverableTasks();
    for (final task in recoverableTasks) {
      if (task.status == DownloadStatus.running && !activeIds.contains(task.id)) {
        await _activeStore.updateStatus(task.id, DownloadStatus.failed, error: 'Download was interrupted.');
      } else if (task.status == DownloadStatus.queued && isGeneratedDownload(task.origin)) {
        // A file the old process was to make, which no one makes now and
        // nothing can download in its place.
        await _activeStore.appendLog(task.id, 'Queued task failed: the app makes this file, it is not downloaded.');
        await _activeStore.updateStatus(task.id, DownloadStatus.failed, error: const GeneratedDownloadRetryRefused().message);
      }
    }

    await _resumePendingSaves(skipJobIds: nativeSavingIds);
    await _pumpQueue();
  }

  Future<void> _handleEngineEvent(DownloadEngineEvent event) async {
    await _ensureInitialized();
    switch (event) {
      case EngineProgressEvent():
        final task = await _activeStore.getTask(event.jobId);
        if (task == null || task.status != DownloadStatus.running || event.progress < task.progress) {
          return;
        }
        await _activeStore.updateProgress(event.jobId, receivedBytes: event.receivedBytes, totalBytes: event.totalBytes, progress: event.progress);
      case EngineCompletedEvent():
        final task = await _activeStore.getTask(event.jobId);
        if (task == null || task.status == DownloadStatus.failed || task.status == DownloadStatus.cancelled || task.saveState == SaveState.saved) {
          await _activeEngine.acknowledge({event.jobId});
          return;
        }
        await _activeStore.updateProgress(event.jobId, receivedBytes: event.bytesWritten, progress: 1);
        await _activeStore.updateStatus(event.jobId, DownloadStatus.downloaded);
        await _activeStore.updateSaveState(
          event.jobId,
          _activeEngine.capabilities.handlesSaving ? SaveState.saving : SaveState.pending,
          localPath: event.localPath,
        );
        if (!_activeEngine.capabilities.handlesSaving) {
          final job = await _jobFor(event.jobId);
          if (job != null) {
            _saveInBackground(job, DownloadedFile(path: event.localPath, bytesWritten: event.bytesWritten));
          }
        }
        await _pumpQueue();
      case EngineFailedEvent():
        final task = await _activeStore.getTask(event.jobId);
        if (task == null || task.status == DownloadStatus.cancelled || task.status == DownloadStatus.downloaded || task.saveState == SaveState.saved) {
          await _activeEngine.acknowledge({event.jobId});
          return;
        }
        await _activeStore.appendLog(event.jobId, 'Download engine failed.\nerror=${event.error}');
        await _activeStore.updateStatus(event.jobId, DownloadStatus.failed, error: event.error);
        _completeWithError(event.jobId, DownloadException(event.error));
        await _activeEngine.acknowledge({event.jobId});
        await _pumpQueue();
      case EnginePausedEvent():
        final task = await _activeStore.getTask(event.jobId);
        if (task?.status != DownloadStatus.running) {
          return;
        }
        await _activeStore.updateStatus(event.jobId, DownloadStatus.paused);
        await _pumpQueue();
      case EngineCancelledEvent():
        final task = await _activeStore.getTask(event.jobId);
        if (task == null || task.status == DownloadStatus.downloaded || task.saveState == SaveState.saved || task.saveState == SaveState.saving) {
          await _activeEngine.acknowledge({event.jobId});
          return;
        }
        await _activeStore.updateStatus(event.jobId, DownloadStatus.cancelled);
        _completeWithError(event.jobId, const DownloadException('Download cancelled'));
        await _activeEngine.acknowledge({event.jobId});
        await _pumpQueue();
      case EngineSaveCompletedEvent():
        final task = await _activeStore.getTask(event.jobId);
        if (task == null || task.status == DownloadStatus.cancelled || task.status == DownloadStatus.failed) {
          await _activeEngine.acknowledge({event.jobId});
          return;
        }
        await _activeStore.updateSaveState(event.jobId, SaveState.saved, localPath: event.path, galleryAssetId: event.galleryAssetId);
        await _completeWithSnapshot(event.jobId);
        await _activeEngine.acknowledge({event.jobId});
      case EngineSaveFailedEvent():
        final task = await _activeStore.getTask(event.jobId);
        if (task == null || task.status == DownloadStatus.cancelled || task.saveState == SaveState.saved) {
          await _activeEngine.acknowledge({event.jobId});
          return;
        }
        await _activeStore.appendLog(event.jobId, 'Native save failed.\nlocalPath=${event.localPath ?? '<null>'}\nerror=${event.error}');
        await _activeStore.updateSaveState(event.jobId, SaveState.failed, localPath: event.localPath, error: event.error);
        _completeWithError(event.jobId, DownloadException(event.error));
        await _activeEngine.acknowledge({event.jobId});
    }
  }

  /// Runs [save] after the saves before it, whatever becomes of them.
  Future<T> _inSaveOrder<T>(Future<T> Function() save) {
    final result = _saveTail.then((_) => save());
    _saveTail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<void> _saveCompletedFile(DownloadJob job, DownloadedFile file) => _saves.putIfAbsent(job.id, () {
    // A block: returning the removed future would make the save wait for itself.
    return _inSaveOrder(() => _saveFileOnce(job, file)).whenComplete(() {
      _saves.remove(job.id);
    });
  });

  /// For callers a long save must not hold up: other tasks' events and the
  /// queue. The save records its own failures; this surfaces any it cannot.
  void _saveInBackground(DownloadJob job, DownloadedFile file) {
    unawaited(
      _saveCompletedFile(job, file).catchError((Object error, StackTrace stackTrace) {
        _completeWithError(job.id, DownloadException('Failed to save downloaded file', error));
        Zone.current.handleUncaughtError(error, stackTrace);
      }),
    );
  }

  Future<void> _saveFileOnce(DownloadJob job, DownloadedFile file) async {
    // A save that waited its turn: the next launch finishes it after a dispose,
    // and a task deleted or saved meanwhile has nothing left to do.
    if (_disposed) return;
    final current = await _activeStore.getTask(job.id);
    if (current == null || current.saveState == SaveState.saved) return;
    await _activeStore.updateSaveState(job.id, SaveState.saving, localPath: file.path);
    try {
      final result = await _activeMediaSaver.saveDownloadedFile(job: job, file: file);
      await _activeStore.updateSaveState(job.id, SaveState.saved, localPath: result.path, galleryAssetId: result.galleryAssetId);
      _complete(job.id, DownloadedFile(path: result.path, bytesWritten: result.bytesWritten));
    } catch (error, stackTrace) {
      await _activeStore.appendLog(
        job.id,
        'Save downloaded file failed.\n'
        'sourcePath=${file.path}\n'
        'sourceExists=${await File(file.path).exists()}\n'
        'bytesWritten=${file.bytesWritten}\n'
        'filename=${job.filename}\n'
        'saveTarget=${job.saveTarget.toJson()}\n'
        'error=$error\n'
        'stackTrace=$stackTrace',
      );
      await _activeStore.updateSaveState(job.id, SaveState.failed, localPath: file.path, error: error.toString());
      _completeWithError(job.id, DownloadException('Failed to save downloaded file', error));
      return;
    }
    await _activeEngine.acknowledge({job.id});
  }

  Future<void> _resumePendingSaves({Set<String> skipJobIds = const <String>{}}) async {
    final pendingTasks = await _activeStore.listPendingSaveTasks();
    for (final task in pendingTasks) {
      if (skipJobIds.contains(task.id)) {
        continue;
      }
      final job = await _jobFor(task.id);
      final localPath = task.localPath;
      if (job == null || localPath == null || localPath.isEmpty) {
        await _activeStore.appendLog(
          task.id,
          'Pending save cannot resume because job or local file path is missing. jobExists=${job != null} path=${localPath ?? '<null>'}',
        );
        await _activeStore.updateSaveState(task.id, SaveState.failed, error: 'Download task has no local file to save.');
        continue;
      }
      if (!await File(localPath).exists()) {
        await _activeStore.appendLog(task.id, 'Pending save cannot resume because local file is missing. path=$localPath');
        await _activeStore.updateSaveState(task.id, SaveState.failed, error: 'Downloaded local file does not exist: $localPath');
        continue;
      }
      _saveInBackground(job, DownloadedFile(path: localPath, bytesWritten: task.receivedBytes));
    }
  }

  Future<void> _pumpQueue() async {
    if (_pumpingQueue) {
      _queuePumpRequested = true;
      return;
    }

    _pumpingQueue = true;
    try {
      do {
        _queuePumpRequested = false;
        await _pumpQueueOnce();
      } while (_queuePumpRequested);
    } finally {
      _pumpingQueue = false;
    }
  }

  Future<void> _pumpQueueOnce() async {
    // Files the app makes take no transfer slot.
    final runningTasks = [
      for (final task in await _activeStore.listTasks(status: DownloadStatus.running))
        if (!isGeneratedDownload(task.origin)) task,
    ];
    var availableSlots = _configuration.maxConcurrentDownloads().clamp(1, 64).toInt() - runningTasks.length;
    if (availableSlots <= 0) {
      return;
    }

    final queuedTasks = await _activeStore.listTasks(status: DownloadStatus.queued);
    queuedTasks.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final task in queuedTasks) {
      if (availableSlots <= 0) {
        return;
      }
      // A file the app makes is made by its own attempt, never downloaded;
      // one queued now is being set up by it.
      if (isGeneratedDownload(task.origin)) continue;

      final job = await _jobFor(task.id);
      if (job == null) {
        await _activeStore.appendLog(task.id, 'Queued task failed because job data is missing.');
        await _activeStore.updateStatus(task.id, DownloadStatus.failed, error: 'Download task has no job data.');
        continue;
      }
      await _activeStore.updateStatus(job.id, DownloadStatus.running);
      try {
        final sending = await _withSessionHeaders(job);
        // The session can take a while to answer, and the task can end meanwhile.
        if ((await _activeStore.getTask(job.id))?.status != DownloadStatus.running) continue;
        await _activeEngine.start([sending]);
        availableSlots -= 1;
      } catch (error, stackTrace) {
        // A task cancelled or deleted while it was starting stays that way.
        if ((await _activeStore.getTask(job.id))?.status != DownloadStatus.running) continue;
        await _activeStore.appendLog(
          job.id,
          'Failed to start download.\n'
          'url=${job.url}\n'
          'filename=${job.filename}\n'
          'networkOptions=${job.networkOptions.toJson()}\n'
          'validation=${job.validation.toJson()}\n'
          'saveTarget=${job.saveTarget.toJson()}\n'
          'error=$error\n'
          'stackTrace=$stackTrace',
        );
        await _activeStore.updateStatus(job.id, DownloadStatus.failed, error: error.toString());
        _completeWithError(job.id, DownloadException('Failed to start download', error));
      }
    }
  }

  /// [job] as it is sent: with its session's headers, which stay out of the
  /// store and the logs.
  Future<DownloadJob> _withSessionHeaders(DownloadJob job) async {
    final headers = await _configuration.sessionHeaders(job);
    if (headers.isEmpty) return job;
    return job.copyWith(networkOptions: job.networkOptions.copyWith(headers: {...job.networkOptions.headers, ...headers}).normalizedFor(job.url));
  }

  Future<void> _completeWithSnapshot(String jobId) async {
    final waiter = _waiters.remove(jobId);
    if (waiter == null || waiter.isCompleted) {
      return;
    }
    final snapshot = await _activeStore.getTask(jobId);
    final path = snapshot?.localPath ?? snapshot?.galleryAssetId;
    if (snapshot == null || path == null || path.isEmpty) {
      waiter.completeError(DownloadException('Download completed without a saved path: $jobId'));
      return;
    }
    waiter.complete(DownloadedFile(path: path, bytesWritten: snapshot.receivedBytes));
  }

  void _complete(String jobId, DownloadedFile file) {
    final waiter = _waiters.remove(jobId);
    if (waiter == null || waiter.isCompleted) {
      return;
    }
    waiter.complete(file);
  }

  void _completeWithError(String jobId, Object error) {
    final waiter = _waiters.remove(jobId);
    if (waiter == null || waiter.isCompleted) {
      return;
    }
    waiter.completeError(error);
  }

  Future<DownloadJob?> _jobFor(String jobId) async {
    return _jobs[jobId] ?? await _activeStore.getJob(jobId);
  }

  DownloadJob _normalizeJob(DownloadJob job) {
    return job.copyWith(
      saveTarget: _defaultSaveTarget(job.saveTarget),
      networkOptions: _configuration.resolveNetworkOptions(job.url, job.networkOptions).normalizedFor(job.url),
      validation: job.validation.normalized(),
    );
  }

  bool _isActiveDownloadTask(DownloadTaskSnapshot task) {
    return task.status == DownloadStatus.queued ||
        task.status == DownloadStatus.running ||
        task.status == DownloadStatus.paused ||
        task.saveState == SaveState.pending ||
        task.saveState == SaveState.saving;
  }

  Future<DownloadTaskSnapshot?> _activeTaskForJob(DownloadJob job) async {
    final task = await _activeStore.getTask(job.id);
    if (task != null && _isActiveDownloadTask(task)) {
      return task;
    }

    // A work page may already be saving under another quality's task; a
    // content image is only ever its own task.
    if (job.origin case ArtworkPage(:final illustId)) {
      for (final illustTask in await _activeStore.listTasks(illustId: illustId)) {
        if (illustTask.origin == job.origin && _isActiveDownloadTask(illustTask)) {
          return illustTask;
        }
      }
    }
    return null;
  }

  SaveTarget _defaultSaveTarget([SaveTarget? requested]) {
    if (requested != null && requested.type != SaveTargetType.downloadsFolder) {
      return requested;
    }
    if (Platform.isAndroid) {
      return const SaveTarget.mediaStore();
    }
    if (Platform.isIOS) {
      return const SaveTarget.photos();
    }
    return requested ?? const SaveTarget.downloadsFolder();
  }

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await initialize();
    }
  }

  DownloadStore get _activeStore {
    final store = _store;
    if (store == null) {
      throw StateError('DownloadManager.initialize() has not completed.');
    }
    return store;
  }

  DownloadEngine get _activeEngine {
    final engine = _engine;
    if (engine == null) {
      throw StateError('DownloadManager.initialize() has not completed.');
    }
    return engine;
  }

  MediaSaver get _activeMediaSaver {
    final mediaSaver = _mediaSaver;
    if (mediaSaver == null) {
      throw StateError('DownloadManager.initialize() has not completed.');
    }
    return mediaSaver;
  }

  DownloadPermissionGuard get _activePermissionGuard {
    final permissionGuard = _permissionGuard;
    if (permissionGuard == null) {
      throw StateError('DownloadManager.initialize() has not completed.');
    }
    return permissionGuard;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await _engineSubscription?.cancel();
    _engineSubscription = null;
    final engine = _engine;
    if (engine != null) {
      await engine.dispose();
    }
    // The save under way still writes its result to the store.
    await _saveTail;
    final store = _store;
    if (_ownsStore && store != null) {
      await store.close();
    }
    for (final waiter in _waiters.values) {
      if (!waiter.isCompleted) {
        waiter.completeError(const DownloadException('Download manager disposed'));
      }
    }
    _waiters.clear();
    _initialized = false;
    _initializing = null;
  }
}

_DownloadComponents _createPlatformComponents() {
  if (Platform.isAndroid) {
    return _DownloadComponents(
      engine: RustIoDownloadEngine(type: DownloadEngineType.mobileRust),
      mediaSaver: NativeMediaSaver(),
      permissionGuard: const NativeDownloadPermissionGuard(),
    );
  }
  if (Platform.isIOS) {
    return _DownloadComponents(
      engine: RustIoDownloadEngine(type: DownloadEngineType.mobileRust),
      mediaSaver: NativeMediaSaver(),
      permissionGuard: const NativeDownloadPermissionGuard(),
    );
  }
  if (Platform.isLinux || Platform.isMacOS || Platform.isWindows) {
    return _DownloadComponents(
      engine: RustIoDownloadEngine(type: DownloadEngineType.desktopRust),
      mediaSaver: const DesktopMediaSaver(),
      permissionGuard: const DesktopDownloadPermissionGuard(),
    );
  }
  return _DownloadComponents(
    engine: RustIoDownloadEngine(type: DownloadEngineType.unsupported),
    mediaSaver: const UnsupportedMediaSaver(),
    permissionGuard: const UnsupportedDownloadPermissionGuard(),
  );
}

class _DownloadComponents {
  const _DownloadComponents({required this.engine, required this.mediaSaver, required this.permissionGuard});

  final DownloadEngine engine;
  final MediaSaver mediaSaver;
  final DownloadPermissionGuard permissionGuard;
}
