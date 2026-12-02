library;

import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';

import 'upload_settings.dart';

class UploadJob {
  final String id;
  final File file;
  final UploadSettings settings;

  const UploadJob({
    required this.id,
    required this.file,
    required this.settings,
  });
}

class UploadProgress {
  final double fraction;
  final int bytesSent;
  final int totalBytes;
  final UploadStatus status;

  const UploadProgress({
    required this.fraction,
    required this.bytesSent,
    required this.totalBytes,
    required this.status,
  });
}

enum UploadStatus { queued, uploading, completed, failed, cancelled, paused }

class UploadResult {
  final String responseJson;
  final int statusCode;

  const UploadResult({required this.responseJson, required this.statusCode});
}

class UploadPipeline {
  UploadPipeline();

  final StreamController<UploadProgress> _progressController =
      StreamController<UploadProgress>.broadcast();
  Stream<UploadProgress> get progress => _progressController.stream;

  bool _isInitialised = false;
  final Map<String, UploadTask> _activeTasks = {};

  Future<void> initialize() async {
    if (_isInitialised) return;
    FileDownloader().updates.listen(_handleUpdate);
    _isInitialised = true;
  }

  Future<String> enqueue(UploadJob job) async {
    await initialize();

    final task = UploadTask(
      taskId: job.id,
      url: job.settings.endpoint,
      filename: job.file.uri.pathSegments.last,
      headers: job.settings.headers,
      fields: job.settings.fields ?? {},
      fileField: job.settings.fileFieldName ?? 'file',
      httpRequestMethod: job.settings.method,
      directory: job.file.parent.path,
      baseDirectory: BaseDirectory.root,
      updates: Updates.statusAndProgress,
      retries: job.settings.maxRetries,
      allowCellular: job.settings.allowCellular,
    );

    _activeTasks[job.id] = task;
    await FileDownloader().enqueue(task);

    _progressController.add(UploadProgress(
      fraction: 0,
      bytesSent: 0,
      totalBytes: await job.file.length(),
      status: UploadStatus.queued,
    ));

    return job.id;
  }

  Future<void> cancel(String jobId) async {
    await FileDownloader().cancelTaskWithId(jobId);
    _activeTasks.remove(jobId);
  }

  /// background_downloader 9.x supports pause for download tasks only;
  /// pausing an upload cancels it.
  Future<void> pause(String jobId) async {
    await cancel(jobId);
  }

  void _handleUpdate(TaskUpdate update) {
    // background_downloader 9.x: TaskUpdate is sealed — status and
    // progress arrive as separate TaskStatusUpdate / TaskProgressUpdate.
    if (update is TaskStatusUpdate) {
      final status = switch (update.status) {
        TaskStatus.running => UploadStatus.uploading,
        TaskStatus.complete => UploadStatus.completed,
        TaskStatus.canceled => UploadStatus.cancelled,
        TaskStatus.failed => UploadStatus.failed,
        TaskStatus.paused => UploadStatus.paused,
        _ => UploadStatus.uploading,
      };
      if (status == UploadStatus.completed ||
          status == UploadStatus.cancelled ||
          status == UploadStatus.failed) {
        _activeTasks.remove(update.task.taskId);
      }
      _progressController.add(UploadProgress(
        fraction: status == UploadStatus.completed ? 1.0 : 0,
        bytesSent: 0,
        totalBytes: 0,
        status: status,
      ));
    } else if (update is TaskProgressUpdate) {
      final progress = update.progress.clamp(0.0, 1.0);
      _progressController.add(UploadProgress(
        fraction: progress,
        bytesSent: (progress * update.expectedFileSize).round(),
        totalBytes: update.expectedFileSize,
        status: UploadStatus.uploading,
      ));
    }
  }

  Future<void> dispose() async {
    await _progressController.close();
  }
}
