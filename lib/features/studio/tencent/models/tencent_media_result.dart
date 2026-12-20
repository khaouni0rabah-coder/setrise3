import 'package:flutter/foundation.dart';

/// A video exported by the Tencent editor, handed back to the rest of SetRise.
@immutable
class TencentMediaResult {
  const TencentMediaResult({
    required this.videoPath,
    required this.sizeBytes,
    this.coverPath,
  });

  /// Absolute path of the exported video file (it exists and is not empty).
  final String videoPath;

  /// Cover image chosen in the editor, when the editor returned one.
  final String? coverPath;

  final int sizeBytes;

  @override
  String toString() =>
      'TencentMediaResult(videoPath: $videoPath, coverPath: $coverPath, sizeBytes: $sizeBytes)';
}
