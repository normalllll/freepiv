import 'dart:typed_data';

import 'download_models.dart';

/// Makes a file's bytes, reporting how far it has got.
typedef GenerateDownloadBytes = Future<Uint8List> Function(void Function(double progress) onProgress);

abstract interface class DownloadManager {
  Future<void> initialize();

  Future<void> ensureReadyForDownloads();

  Future<int> enqueue(List<DownloadJob> jobs);

  Future<void> refreshQueue();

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
  });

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
  });

  /// Records a task for a file the app makes itself (a GIF composed from an
  /// animation's frames) and saves it like a download: the task shows as
  /// running with the progress [generate] reports, then saved, or failed with
  /// the error in its log. A task cancelled or deleted before the file is
  /// saved saves nothing and ends in [DownloadCancelled]. [origin] is a
  /// [generatedDownloadAddress]; such a task is never retried by downloading.
  /// A retry in this run makes the file again with [remake], which should
  /// hold no more than it needs to; without one a retry is refused
  /// ([GeneratedDownloadRetryRefused]).
  Future<DownloadedFile> saveGenerated({
    required DownloadOrigin origin,
    required DownloadSource source,
    required Uri sourceUrl,
    required String filename,
    required GenerateDownloadBytes generate,
    GenerateDownloadBytes? remake,
    String? title,
    String? thumbnailUrl,
  });

  /// Whether the generated file of [jobId] can be made again by [retry].
  bool canRemake(String jobId);

  Future<void> pause(String jobId);

  Future<void> resume(String jobId);

  Future<void> cancel(String jobId);

  Future<void> deleteTask(String jobId);

  Future<void> retry(String jobId);

  Future<void> retrySave(String jobId);

  Future<List<DownloadTaskSnapshot>> listTasks({int? illustId, DownloadStatus? status, SaveState? saveState});

  Stream<List<DownloadTaskSnapshot>> watchTasks({int? illustId});

  Stream<DownloadTaskSnapshot?> watchTask(String jobId);

  Stream<DownloadSummary> watchSummary({int? illustId});

  Future<void> sync();

  Future<void> dispose();
}

extension DownloadManagerBatchActions on DownloadManager {
  /// Whether [retry] can bring [task] back: a failed or cancelled download,
  /// or a file the app made that it can make again in this run.
  bool canRetry(DownloadTaskSnapshot task) =>
      (task.needsRetry || task.status == DownloadStatus.cancelled) && (!isGeneratedDownload(task.origin) || canRemake(task.id));

  /// Whether [cancel] can still stop [task]: a download waiting, running,
  /// paused or being saved; a file the app makes only until it is written,
  /// which a cancel no longer stops.
  bool canCancel(DownloadTaskSnapshot task) => isGeneratedDownload(task.origin)
      ? (task.status == DownloadStatus.queued || task.status == DownloadStatus.running) && task.saveState != SaveState.saving
      : task.status == DownloadStatus.queued ||
            task.status == DownloadStatus.running ||
            task.status == DownloadStatus.paused ||
            task.saveState == SaveState.pending ||
            task.saveState == SaveState.saving;

  /// Whether [retryFailed] has anything in [tasks] to retry.
  bool hasRetryableFailures(Iterable<DownloadTaskSnapshot> tasks) => tasks.any((task) => task.needsRetry && canRetry(task));

  /// Files the app made that it cannot make again are left out: only their
  /// work can make them again.
  Future<void> retryFailed() => _applyToTasks((task) => task.needsRetry && canRetry(task), retry);

  Future<void> clearCompleted() => _applyToTasks((task) => task.isCompleted, deleteTask);

  Future<void> _applyToTasks(bool Function(DownloadTaskSnapshot) matches, Future<void> Function(String) action) async {
    Object? firstError;
    StackTrace? firstStack;
    for (final task in (await listTasks()).where(matches)) {
      try {
        await action(task.id);
      } catch (error, stack) {
        firstError ??= error;
        firstStack ??= stack;
      }
    }
    if (firstError != null) Error.throwWithStackTrace(firstError, firstStack!);
  }
}
