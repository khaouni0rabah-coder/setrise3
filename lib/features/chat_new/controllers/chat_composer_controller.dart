import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/chat_enums.dart';
import '../models/chat_media.dart';
import '../models/chat_message.dart';
import '../services/chat_media_service.dart';

/// Isolated local controller for the chat composer bar so typing, staged
/// attachment trays, and live voice recording never trigger full-screen rebuilds.
class ChatComposerController extends ChangeNotifier {
  ChatComposerController({
    required ChatMediaService mediaService,
    String initialDraft = '',
    this.maxStagedAttachments = 10,
    this.maxRecordingDuration = const Duration(minutes: 5),
    Random? random,
  })  : _mediaService = mediaService,
        _random = random ?? Random() {
    if (initialDraft.isNotEmpty) _text = initialDraft;
  }

  final ChatMediaService _mediaService;
  final Random _random;
  final int maxStagedAttachments;
  final Duration maxRecordingDuration;

  String _text = '';
  ChatReplyPreview? _replyTarget;
  ChatMessage? _editingMessage;
  final List<ChatDraftAttachment> _stagedAttachments = <ChatDraftAttachment>[];
  VoiceRecordingPhase _recordingPhase = VoiceRecordingPhase.idle;
  Duration _recordingDuration = Duration.zero;
  List<double> _liveWaveform = const <double>[];
  bool _isSubmitting = false;
  bool _disposed = false;
  Timer? _recordingTimer;

  String get text => _text;
  ChatReplyPreview? get replyTarget => _replyTarget;
  ChatMessage? get editingMessage => _editingMessage;
  List<ChatDraftAttachment> get stagedAttachments =>
      List<ChatDraftAttachment>.unmodifiable(_stagedAttachments);
  VoiceRecordingPhase get recordingPhase => _recordingPhase;
  Duration get recordingDuration => _recordingDuration;
  List<double> get liveWaveform => List<double>.unmodifiable(_liveWaveform);
  bool get isSubmitting => _isSubmitting;
  bool get isRecording =>
      _recordingPhase == VoiceRecordingPhase.recordingHold ||
      _recordingPhase == VoiceRecordingPhase.recordingLocked;
  bool get isEditing => _editingMessage != null;
  bool get hasContext => _replyTarget != null || _editingMessage != null;
  bool get hasStagedAttachments => _stagedAttachments.isNotEmpty;
  bool get canAddMoreAttachments => _stagedAttachments.length < maxStagedAttachments;

  bool get canSend {
    if (_isSubmitting || isRecording) return false;
    return _text.trim().isNotEmpty || _stagedAttachments.isNotEmpty;
  }

  void updateText(String value) {
    if (_text == value) return;
    _text = value;
    _safeNotify();
  }

  void setReplyTarget(ChatReplyPreview? preview) {
    _replyTarget = preview;
    if (preview != null) _editingMessage = null;
    _safeNotify();
  }

  void beginEdit(ChatMessage message) {
    _editingMessage = message;
    _replyTarget = null;
    _text = message.text;
    _safeNotify();
  }

  void clearContext() {
    if (!hasContext) return;
    _replyTarget = null;
    _editingMessage = null;
    _safeNotify();
  }

  void stageAttachment(ChatDraftAttachment attachment) {
    if (!canAddMoreAttachments) return;
    _stagedAttachments.add(attachment);
    _safeNotify();
  }

  void stageAttachments(Iterable<ChatDraftAttachment> attachments) {
    final remaining = maxStagedAttachments - _stagedAttachments.length;
    if (remaining <= 0) return;
    _stagedAttachments.addAll(attachments.take(remaining));
    _safeNotify();
  }

  void removeStagedAttachment(String attachmentId) {
    final before = _stagedAttachments.length;
    _stagedAttachments.removeWhere((a) => a.id == attachmentId);
    if (_stagedAttachments.length != before) _safeNotify();
  }

  void clearStagedAttachments() {
    if (_stagedAttachments.isEmpty) return;
    _stagedAttachments.clear();
    _safeNotify();
  }

  void setSubmitting(bool submitting) {
    if (_isSubmitting == submitting) return;
    _isSubmitting = submitting;
    _safeNotify();
  }

  void startVoiceRecording({bool handsFree = false}) {
    if (isRecording) {
      if (handsFree && _recordingPhase == VoiceRecordingPhase.recordingHold) {
        _recordingPhase = VoiceRecordingPhase.recordingLocked;
        _safeNotify();
      }
      return;
    }
    _mediaService.pauseAll();
    _recordingPhase = handsFree
        ? VoiceRecordingPhase.recordingLocked
        : VoiceRecordingPhase.recordingHold;
    _recordingDuration = Duration.zero;
    _liveWaveform = <double>[0.22, 0.30];
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(milliseconds: 140), (_) {
      if (_disposed || !isRecording) return;
      _recordingDuration += const Duration(milliseconds: 140);
      if (_recordingDuration >= maxRecordingDuration) {
        stopVoiceRecording();
        return;
      }
      final nextSample = (0.18 + _random.nextDouble() * 0.78).clamp(0.15, 0.96);
      final nextWave = List<double>.from(_liveWaveform);
      if (nextWave.length >= 42) nextWave.removeAt(0);
      nextWave.add(nextSample);
      _liveWaveform = nextWave;
      _safeNotify();
    });
    _safeNotify();
  }

  void lockVoiceRecording() {
    if (_recordingPhase == VoiceRecordingPhase.recordingHold) {
      _recordingPhase = VoiceRecordingPhase.recordingLocked;
      _safeNotify();
    }
  }

  /// Stops recording and returns a ready-to-send audio attachment, or null if idle.
  ChatDraftAttachment? stopVoiceRecording() {
    if (!isRecording) return null;
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingPhase = VoiceRecordingPhase.idle;
    final capturedDuration = _recordingDuration < const Duration(seconds: 1)
        ? const Duration(seconds: 1)
        : _recordingDuration;
    final samples = _liveWaveform.length >= 12
        ? List<double>.from(_liveWaveform)
        : _mediaService.generateWaveform(duration: capturedDuration);
    _recordingDuration = Duration.zero;
    _liveWaveform = const <double>[];
    _safeNotify();
    final draft = _mediaService.createDraftMedia(
      type: MediaAssetType.audio,
      duration: capturedDuration,
    );
    return ChatDraftAttachment(
      id: draft.id,
      type: draft.type,
      url: draft.url,
      localPath: draft.localPath,
      width: draft.width,
      height: draft.height,
      duration: draft.duration,
      fileSizeBytes: draft.fileSizeBytes,
      fileName: draft.fileName,
      mimeType: draft.mimeType,
      proceduralSeed: draft.proceduralSeed,
      caption: draft.caption,
      waveformSamples: samples,
    );
  }

  void cancelVoiceRecording() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    if (_recordingPhase == VoiceRecordingPhase.idle) return;
    _recordingPhase = VoiceRecordingPhase.idle;
    _recordingDuration = Duration.zero;
    _liveWaveform = const <double>[];
    _safeNotify();
  }

  void resetAfterSend() {
    _text = '';
    _replyTarget = null;
    _editingMessage = null;
    _stagedAttachments.clear();
    _recordingTimer?.cancel();
    _recordingTimer = null;
    _recordingPhase = VoiceRecordingPhase.idle;
    _recordingDuration = Duration.zero;
    _liveWaveform = const <double>[];
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _recordingTimer?.cancel();
    _recordingTimer = null;
    super.dispose();
  }
}
