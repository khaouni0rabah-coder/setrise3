import 'package:flutter/foundation.dart';

import 'tencent_media_result.dart';

enum TencentExportPhase { idle, exporting, done, failed }

/// State of the "publish from the editor" export, as seen by the UI.
@immutable
class TencentExportState {
  const TencentExportState._({
    required this.phase,
    this.progress = 0,
    this.result,
    this.errorMessage,
  });

  const TencentExportState.idle() : this._(phase: TencentExportPhase.idle);

  /// [progress] is 0..1. Zero means "no progress reported yet".
  const TencentExportState.exporting([double progress = 0])
      : this._(phase: TencentExportPhase.exporting, progress: progress);

  const TencentExportState.done(TencentMediaResult result)
      : this._(phase: TencentExportPhase.done, progress: 1, result: result);

  const TencentExportState.failed(String message)
      : this._(phase: TencentExportPhase.failed, errorMessage: message);

  final TencentExportPhase phase;
  final double progress;
  final TencentMediaResult? result;
  final String? errorMessage;

  bool get isExporting => phase == TencentExportPhase.exporting;
}
