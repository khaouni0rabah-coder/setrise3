import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import '../models/chat_enums.dart';
import '../models/chat_media.dart';

/// Snapshot of the single active audio/video playback session inside chat.
@immutable
class ChatPlaybackState {
  const ChatPlaybackState({
    required this.messageId,
    required this.attachmentId,
    required this.isPlaying,
    required this.position,
    required this.duration,
    this.speed = 1.0,
    this.isMuted = true,
    this.isVideo = false,
  });

  final String messageId;
  final String attachmentId;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final double speed;
  final bool isMuted;
  final bool isVideo;

  double get progress => duration.inMilliseconds <= 0
      ? 0.0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

  bool matches(String targetMessageId, String targetAttachmentId) =>
      messageId == targetMessageId && attachmentId == targetAttachmentId;

  ChatPlaybackState copyWith({
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    double? speed,
    bool? isMuted,
    bool? isVideo,
  }) =>
      ChatPlaybackState(
        messageId: messageId,
        attachmentId: attachmentId,
        isPlaying: isPlaying ?? this.isPlaying,
        position: position ?? this.position,
        duration: duration ?? this.duration,
        speed: speed ?? this.speed,
        isMuted: isMuted ?? this.isMuted,
        isVideo: isVideo ?? this.isVideo,
      );
}

/// Single-active media playback coordinator & chat formatting helper.
///
/// Enforces SetRise media-gallery rule: starting any voice note or inline video
/// pauses every other active session so two audible streams never overlap.
class ChatMediaService {
  ChatMediaService({Random? random}) : _random = random ?? Random();

  final Random _random;
  final ValueNotifier<ChatPlaybackState?> activeSession =
      ValueNotifier<ChatPlaybackState?>(null);

  Timer? _ticker;
  DateTime _lastTickAt = DateTime.now();

  static const List<double> playbackSpeeds = <double>[1.0, 1.5, 2.0];

  ChatPlaybackState? sessionFor(String messageId, String attachmentId) {
    final current = activeSession.value;
    if (current == null || !current.matches(messageId, attachmentId)) return null;
    return current;
  }

  void togglePlay({
    required String messageId,
    required String attachmentId,
    required Duration duration,
    required bool isVideo,
    bool startMuted = true,
  }) {
    final current = activeSession.value;
    if (current != null && current.matches(messageId, attachmentId)) {
      if (current.isPlaying) {
        activeSession.value = current.copyWith(isPlaying: false);
        _stopTicker();
      } else {
        final restart = current.position >= duration;
        activeSession.value = current.copyWith(
          isPlaying: true,
          position: restart ? Duration.zero : current.position,
          duration: duration,
          isVideo: isVideo,
        );
        _startTicker();
      }
      return;
    }

    // Pause any competing session before activating the newly tapped media.
    activeSession.value = ChatPlaybackState(
      messageId: messageId,
      attachmentId: attachmentId,
      isPlaying: true,
      position: Duration.zero,
      duration: duration,
      speed: 1.0,
      isMuted: startMuted,
      isVideo: isVideo,
    );
    _startTicker();
  }

  void seek({
    required String messageId,
    required String attachmentId,
    required Duration target,
  }) {
    final current = activeSession.value;
    if (current == null || !current.matches(messageId, attachmentId)) return;
    final clampedMs = target.inMilliseconds.clamp(0, current.duration.inMilliseconds);
    activeSession.value = current.copyWith(
      position: Duration(milliseconds: clampedMs),
    );
  }

  void seekBy({
    required String messageId,
    required String attachmentId,
    required Duration delta,
  }) {
    final current = activeSession.value;
    if (current == null || !current.matches(messageId, attachmentId)) return;
    seek(
      messageId: messageId,
      attachmentId: attachmentId,
      target: current.position + delta,
    );
  }

  void cycleSpeed(String messageId, String attachmentId) {
    final current = activeSession.value;
    if (current == null || !current.matches(messageId, attachmentId)) return;
    final idx = playbackSpeeds.indexOf(current.speed);
    final next = playbackSpeeds[(idx + 1) % playbackSpeeds.length];
    activeSession.value = current.copyWith(speed: next);
  }

  void toggleMute(String messageId, String attachmentId) {
    final current = activeSession.value;
    if (current == null || !current.matches(messageId, attachmentId)) return;
    activeSession.value = current.copyWith(isMuted: !current.isMuted);
  }

  void pauseAll() {
    _stopTicker();
    final current = activeSession.value;
    if (current != null && current.isPlaying) {
      activeSession.value = current.copyWith(isPlaying: false);
    }
  }

  /// Generates deterministic-looking voice waveform bars normalized to 0.16..1.0.
  List<double> generateWaveform({required Duration duration, int bars = 36}) {
    final seed = Object.hash(duration.inMilliseconds, bars, _random.nextInt(997));
    final rng = Random(seed);
    return List<double>.generate(bars, (int i) {
      final envelope = sin((i / max(bars - 1, 1)) * pi);
      final raw = 0.22 + (envelope * 0.48) + (rng.nextDouble() * 0.34);
      return raw.clamp(0.16, 1.0);
    }, growable: false);
  }

  /// Creates a staged attachment draft ready to enter the composer tray.
  ChatDraftAttachment createDraftMedia({
    required MediaAssetType type,
    String? url,
    String? localPath,
    String? fileName,
    int? fileSizeBytes,
    String? mimeType,
    Duration duration = Duration.zero,
    double width = 1080,
    double height = 1350,
    String caption = '',
  }) {
    final id = 'att_${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(9999)}';
    final seed = _random.nextInt(8) + 1;
    final samples = type == MediaAssetType.audio
        ? generateWaveform(
            duration: duration.inMilliseconds > 0
                ? duration
                : const Duration(seconds: 8),
          )
        : const <double>[];
    return ChatDraftAttachment(
      id: id,
      type: type,
      url: url,
      localPath: localPath,
      width: width,
      height: height,
      duration: duration,
      fileSizeBytes: fileSizeBytes ?? _estimateDraftSize(type, duration),
      fileName: fileName,
      mimeType: mimeType,
      proceduralSeed: seed,
      caption: caption,
      waveformSamples: samples,
    );
  }

  int _estimateDraftSize(MediaAssetType type, Duration duration) => switch (type) {
        MediaAssetType.image => 1480000,
        MediaAssetType.video => max(2400000, duration.inSeconds * 950000),
        MediaAssetType.videoNote => max(420000, duration.inSeconds * 260000),
        MediaAssetType.audio => max(48000, duration.inSeconds * 16000),
        MediaAssetType.document => 620000,
      };

  void _startTicker() {
    _ticker?.cancel();
    _lastTickAt = DateTime.now();
    _ticker = Timer.periodic(const Duration(milliseconds: 120), (_) {
      final current = activeSession.value;
      if (current == null || !current.isPlaying) {
        _stopTicker();
        return;
      }
      final now = DateTime.now();
      final elapsedMs =
          ((now.difference(_lastTickAt).inMilliseconds) * current.speed).round();
      _lastTickAt = now;
      final nextMs = current.position.inMilliseconds + max<int>(elapsedMs, 100);
      if (nextMs >= current.duration.inMilliseconds) {
        activeSession.value = current.copyWith(
          isPlaying: false,
          position: current.duration,
        );
        _stopTicker();
      } else {
        activeSession.value = current.copyWith(
          position: Duration(milliseconds: nextMs),
        );
      }
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void dispose() {
    _stopTicker();
    activeSession.dispose();
  }

  /// Formats `m:ss` or `h:mm:ss` media durations with tabular numerals.
  static String formatDuration(Duration duration) {
    final totalSeconds = max(0, duration.inSeconds);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final secText = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:$secText';
    }
    return '$minutes:$secText';
  }

  static String formatFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '—';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  static String formatCompactCount(int count) {
    if (count < 1000) return '$count';
    if (count < 1000000) {
      final k = count / 1000;
      return k >= 100 ? '${k.round()}K' : '${k.toStringAsFixed(1)}K';
    }
    return '${(count / 1000000).toStringAsFixed(1)}M';
  }

  static String formatTimeOfDay(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatConversationTimestamp(DateTime time, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    if (_isSameDay(time, ref)) return formatTimeOfDay(time);
    final diffDays = DateTime(ref.year, ref.month, ref.day)
        .difference(DateTime(time.year, time.month, time.day))
        .inDays;
    if (diffDays == 1) return 'أمس';
    if (diffDays < 7) {
      const days = <String>[
        'الاثنين',
        'الثلاثاء',
        'الأربعاء',
        'الخميس',
        'الجمعة',
        'السبت',
        'الأحد',
      ];
      return days[(time.weekday - 1).clamp(0, 6)];
    }
    return '${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}';
  }

  static String formatDateSeparator(DateTime time, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    if (_isSameDay(time, ref)) return 'اليوم';
    final diffDays = DateTime(ref.year, ref.month, ref.day)
        .difference(DateTime(time.year, time.month, time.day))
        .inDays;
    if (diffDays == 1) return 'أمس';
    return '${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}/${time.year}';
  }

  static String formatLastSeen(DateTime? lastSeenAt, {DateTime? now}) {
    if (lastSeenAt == null) return 'آخر ظهور مؤخراً';
    final diff = (now ?? DateTime.now()).difference(lastSeenAt);
    if (diff.inMinutes < 1) return 'آخر ظهور الآن';
    if (diff.inMinutes < 60) return 'آخر ظهور منذ ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'آخر ظهور منذ ${diff.inHours} س';
    return 'آخر ظهور ${formatConversationTimestamp(lastSeenAt, now: now)}';
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
