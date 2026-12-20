import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:tavmagic_cut_flutter/processor/tavmagic_kit_edit_processor.dart';
import 'package:tavmagic_cut_flutter/tavmgic_cut_kit_flutter.dart';

import '../models/tencent_export_state.dart';
import '../models/tencent_media_result.dart';
import 'tencent_license_service.dart';

/// Which Tencent screen to open first.
enum TencentEntry { select, record, drafts }

class TencentUgsvException implements Exception {
  const TencentUgsvException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Opens the Tencent editor and turns its "publish" event into an exported
/// video file. All SDK calls go through here; the UI only reads [exportState].
///
/// Flow: open*() -> user edits in Tencent's UI -> PUBLISH event with an edit key
/// -> generateVideoByEditKey -> progress -> completed with the output path.
class TencentUgsvService {
  TencentUgsvService._();

  static final TencentUgsvService instance = TencentUgsvService._();

  /// Time allowed before the export reports its first event. The plugin
  /// registers its progress listener only after the native call returns, so an
  /// event fired earlier is lost; this bounds how long the UI can wait for it.
  static const Duration _firstEventTimeout = Duration(seconds: 90);

  /// Once events flow, the export is treated as stuck after this much silence.
  static const Duration _stallTimeout = Duration(minutes: 3);

  final ValueNotifier<TencentExportState> exportState =
      ValueNotifier<TencentExportState>(const TencentExportState.idle());

  String? _editKey;
  String? _coverPath;
  int? _taskId;
  int _generation = 0; // bumped to ignore late events of cancelled exports
  bool _gotEvent = false;
  Timer? _watchdog;

  bool get isExporting => exportState.value.isExporting;

  /// Opens a Tencent screen. Throws [TencentUgsvException] when the license is
  /// not active or the SDK refuses to open.
  Future<void> open(TencentEntry entry) async {
    if (isExporting) {
      throw const TencentUgsvException('An export is already running.');
    }

    final license = await TencentLicenseService.instance.ensureActivated();
    if (!license.isReady) {
      throw TencentUgsvException(
        license.message ?? 'The Tencent license is not active.',
      );
    }

    if (exportState.value.phase != TencentExportPhase.idle) reset();

    try {
      final kit = tavMagicKit();
      final FTAVKitEditProcessor processor = switch (entry) {
        TencentEntry.select =>
          await kit.openSelectEdit(selectOptions: FTAVKitSelectorOption()),
        TencentEntry.record => await kit.openRecordEdit(),
        TencentEntry.drafts => await kit.openDraftListForEdit(),
      };
      processor.setEditEventListener(_onEditEvent);
    } catch (e) {
      throw TencentUgsvException('Could not open the Tencent editor: $e');
    }
  }

  void _onEditEvent(FTAVEditResultEventCode code, Map<String, Object?> params) {
    if (code != FTAVEditResultEventCode.PUBLISH) return;
    if (isExporting) return;

    final editKey = params[FTAVEditResultParamKey.EDITOR_KEY]?.toString();
    if (editKey == null || editKey.isEmpty) {
      _setFailed('The editor did not return an edit key.');
      return;
    }

    final previous = _editKey;
    if (previous != null && previous != editKey) {
      _release(previous);
    }
    _editKey = editKey;

    final cover = params[FTAVEditResultParamKey.COVER_PATH]?.toString();
    _coverPath = (cover == null || cover.isEmpty) ? null : cover;

    unawaited(_startExport());
  }

  Future<void> _startExport() async {
    final editKey = _editKey;
    if (editKey == null) return;

    final generation = ++_generation;
    _taskId = null;
    _gotEvent = false;
    // Show progress at once. The plugin registers the progress listener only
    // after the native call returns, so onGenerateStarted may never arrive.
    exportState.value = const TencentExportState.exporting();
    _armWatchdog();

    try {
      final taskId = await tavMagicKit().generateVideoByEditKey(
        editKey,
        listener: FTAVGenerateListener(
          onGenerateStarted: () {
            if (generation != _generation) return;
            _gotEvent = true;
            _armWatchdog();
          },
          onGenerateProgress: (double progress) {
            if (generation != _generation) return;
            _onProgress(progress);
          },
          onGenerateCompleted: (int code, String msg, String outputPath) {
            if (generation != _generation) return;
            unawaited(_onCompleted(generation, code, msg, outputPath));
          },
        ),
      );
      if (generation != _generation) {
        // Cancelled while the native call was still starting.
        unawaited(_cancelTask(taskId));
        return;
      }
      _taskId = taskId;
    } catch (e) {
      if (generation != _generation) return;
      _setFailed('Could not start the export: $e');
    }
  }

  void _onProgress(double raw) {
    if (!isExporting) return;
    _gotEvent = true;
    _armWatchdog();
    // The scale is not documented (0..1 or 0..100), so accept both.
    final value = raw > 1.0 ? raw / 100.0 : raw;
    exportState.value =
        TencentExportState.exporting(value.clamp(0.0, 1.0).toDouble());
  }

  Future<void> _onCompleted(
    int generation,
    int code,
    String msg,
    String outputPath,
  ) async {
    _watchdog?.cancel();

    if (code != FTAVGenerateResultCode.GENERATE_RESULT_SUCCEED) {
      _setFailed(_describeFailure(code, msg));
      return;
    }
    if (outputPath.isEmpty) {
      _setFailed('The export finished but returned no file path.');
      return;
    }

    try {
      final file = File(outputPath);
      final exists = await file.exists();
      if (generation != _generation) return;
      if (!exists) {
        _setFailed('The exported video file was not found.');
        return;
      }
      final size = await file.length();
      if (generation != _generation) return;
      if (size <= 0) {
        _setFailed('The exported video file is empty.');
        return;
      }

      final cover = _coverPath;
      final result = TencentMediaResult(
        videoPath: outputPath,
        sizeBytes: size,
        coverPath: (cover != null && File(cover).existsSync()) ? cover : null,
      );

      final editKey = _editKey;
      _editKey = null;
      _coverPath = null;
      _taskId = null;
      if (editKey != null) _release(editKey);

      exportState.value = TencentExportState.done(result);
    } catch (e) {
      if (generation != _generation) return;
      _setFailed('Could not read the exported video: $e');
    }
  }

  static String _describeFailure(int code, String msg) {
    final lower = msg.toLowerCase();
    // Tencent defines no dedicated code for a full disk, so look at the text.
    if (lower.contains('space') ||
        lower.contains('storage') ||
        lower.contains('enospc')) {
      return 'Not enough free storage to export the video. Free some space and '
          'try again. ($code: $msg)';
    }
    switch (code) {
      case FTAVGenerateResultCode.GENERATE_RESULT_FAILED:
        return 'The video export failed. ($code: $msg)';
      case FTAVGenerateResultCode.GENERATE_RESULT_ERROR_INTERCEPTOR_FAILED:
        return 'The export was stopped by an SDK interceptor. ($code: $msg)';
      case FTAVGenerateResultCode.ERROR_MIN_EXCEED_MAX:
        return 'The minimum edit duration is larger than the maximum. ($code: $msg)';
      case FTAVGenerateResultCode.ERROR_DURATION_TOO_SHORT:
        return 'The video is shorter than the minimum duration. ($code: $msg)';
      default:
        return 'The video export failed. ($code: $msg)';
    }
  }

  void _armWatchdog() {
    _watchdog?.cancel();
    _watchdog = Timer(_gotEvent ? _stallTimeout : _firstEventTimeout, () {
      if (!isExporting) return;
      final taskId = _taskId;
      _generation++; // ignore anything the stuck export reports later
      if (taskId != null) unawaited(_cancelTask(taskId));
      _setFailed('The export stopped responding. Please try again.');
    });
  }

  void _setFailed(String message) {
    _watchdog?.cancel();
    _taskId = null; // the task is over; only the edit key is kept for a retry
    // The edit key is kept so the user can retry the export.
    exportState.value = TencentExportState.failed(message);
  }

  /// Runs the export again for the editor session that failed.
  Future<void> retryExport() async {
    if (_editKey == null || isExporting) return;
    await _startExport();
  }

  /// Cancels the running export and drops the editor session.
  Future<void> cancelExport() async {
    final taskId = _taskId;
    _generation++;
    _watchdog?.cancel();
    final editKey = _editKey;
    _editKey = null;
    _coverPath = null;
    _taskId = null;
    exportState.value = const TencentExportState.idle();
    if (taskId != null) await _cancelTask(taskId);
    if (editKey != null) _release(editKey);
  }

  /// Clears a finished or failed state and releases the editor session.
  void reset() {
    _generation++; // ignore anything a running export reports later
    _watchdog?.cancel();
    final taskId = _taskId;
    final editKey = _editKey;
    _editKey = null;
    _coverPath = null;
    _taskId = null;
    if (exportState.value.phase != TencentExportPhase.idle) {
      exportState.value = const TencentExportState.idle();
    }
    if (taskId != null) unawaited(_cancelTask(taskId));
    if (editKey != null) _release(editKey);
  }

  Future<void> _cancelTask(int taskId) async {
    try {
      await tavMagicKit().cancelGenerateByTaskId(taskId);
    } catch (e) {
      debugPrint('Tencent cancelGenerateByTaskId failed: $e');
    }
  }

  void _release(String editKey) {
    unawaited(() async {
      try {
        await tavMagicKit().releaseEditorByEditKey(editKey);
      } catch (e) {
        debugPrint('Tencent releaseEditorByEditKey failed: $e');
      }
    }());
  }
}
