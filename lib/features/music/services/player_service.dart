import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;

import '../models/track_model.dart';

/// Real device audio playback for Music.
///
/// The bundled catalog currently contains metadata-only demo tracks. When a
/// track has no audioUrl, the UI asks the user to choose a local audio file;
/// it never pretends that a silent/demo track is playing.
class PlayerService extends ChangeNotifier {
  PlayerService._() {
    _player.playerStateStream.listen((_) => _notify());
    _player.durationStream.listen((_) => _notify());
  }

  static final PlayerService instance = PlayerService._();

  final AudioPlayer _player = AudioPlayer();
  final List<TrackModel> _queue = <TrackModel>[];
  TrackModel? _currentTrack;
  int _index = 0;
  final Random _random = Random();
  bool _hasSource = false;
  bool _shuffleEnabled = false;
  LoopMode _loopMode = LoopMode.off;
  String? _lastError;

  TrackModel? get currentTrack => _currentTrack;
  List<TrackModel> get queue => List.unmodifiable(_queue);
  bool get canNavigateQueue => _queue.length > 1;
  bool get hasSource => _hasSource;
  bool get isPlaying => _player.playing;
  bool get isLoading => _player.processingState == ProcessingState.loading ||
      _player.processingState == ProcessingState.buffering;
  bool get shuffleEnabled => _shuffleEnabled;
  LoopMode get loopMode => _loopMode;
  String? get lastError => _lastError;
  Duration get position => _player.position;
  Duration get duration => _player.duration ?? Duration.zero;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  void _notify() => notifyListeners();

  Future<void> playTrack(TrackModel track, {List<TrackModel>? queue}) async {
    final source = track.audioUrl.trim();
    if (source.isEmpty) {
      throw StateError('هذا المسار بيانات تجريبية بلا ملف صوتي. اختر ملفاً صوتياً من جهازك لتشغيله.');
    }

    _lastError = null;
    final uri = Uri.tryParse(source);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      await _player.setUrl(source);
    } else {
      await _player.setFilePath(source);
    }

    final requestedQueue = queue ?? <TrackModel>[track];
    final playableQueue = requestedQueue
        .where((item) => item.audioUrl.trim().isNotEmpty)
        .toList(growable: false);
    _queue
      ..clear()
      ..addAll(playableQueue);
    _index = _queue.indexWhere((item) => item.id == track.id);
    if (_index < 0) {
      _queue.insert(0, track);
      _index = 0;
    }
    _currentTrack = track;
    _hasSource = true;
    await _player.setShuffleModeEnabled(_shuffleEnabled);
    await _player.setLoopMode(_loopMode);
    _notify();
    unawaited(_startPlayback());
  }

  Future<TrackModel?> pickAndPlayLocalAudio() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: false,
      withData: false,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.single;
    final path = file.path;
    if (path == null || path.trim().isEmpty) {
      throw StateError('تعذر الوصول إلى مسار الملف الصوتي على هذا الجهاز.');
    }

    final track = TrackModel(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      title: p.basenameWithoutExtension(file.name),
      artist: 'ملف محلي',
      album: 'مكتبة الجهاز',
      coverEmoji: '🎵',
      duration: Duration.zero,
      audioUrl: path,
      plays: 0,
      genres: const <String>['Local'],
    );
    await playTrack(track, queue: <TrackModel>[track]);
    return track;
  }


  Future<void> _startPlayback() async {
    try {
      await _player.play();
      _lastError = null;
    } catch (error) {
      _lastError = 'تعذّر تشغيل الملف الصوتي: $error';
    } finally {
      _notify();
    }
  }

  Future<void> togglePlayback() async {
    if (!_hasSource) {
      throw StateError('اختر ملفاً صوتياً أولاً لتشغيل الموسيقى.');
    }
    if (_player.playing) {
      await _player.pause();
    } else {
      if (_player.processingState == ProcessingState.completed) {
        await _player.seek(Duration.zero);
      }
      unawaited(_startPlayback());
    }
    _notify();
  }

  Future<void> seek(Duration position) async {
    if (!_hasSource) return;
    final max = duration;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (max > Duration.zero && position > max ? max : position);
    await _player.seek(clamped);
  }

  Future<bool> skipNext() async {
    if (_queue.length < 2) return false;
    final nextIndex = _shuffleEnabled
        ? _randomIndex(excluding: _index)
        : (_index + 1).clamp(0, _queue.length - 1).toInt();
    if (nextIndex == _index) return false;
    await playTrack(_queue[nextIndex], queue: _queue);
    return true;
  }

  Future<bool> skipPrevious() async {
    if (_queue.length < 2) return false;
    final previousIndex = _shuffleEnabled
        ? _randomIndex(excluding: _index)
        : (_index - 1).clamp(0, _queue.length - 1).toInt();
    if (previousIndex == _index) return false;
    await playTrack(_queue[previousIndex], queue: _queue);
    return true;
  }

  Future<void> toggleShuffle() async {
    _shuffleEnabled = !_shuffleEnabled;
    await _player.setShuffleModeEnabled(_shuffleEnabled);
    _notify();
  }

  int _randomIndex({required int excluding}) {
    if (_queue.length < 2) return excluding;
    var value = excluding;
    while (value == excluding) {
      value = _random.nextInt(_queue.length);
    }
    return value;
  }

  Future<void> cycleRepeatMode() async {
    // This player currently holds one actual audio source at a time. Repeat
    // is therefore limited to Off/One; playlist-repeat is not advertised.
    _loopMode = _loopMode == LoopMode.one ? LoopMode.off : LoopMode.one;
    await _player.setLoopMode(_loopMode);
    _notify();
  }

  Future<void> stop() async {
    await _player.stop();
    _hasSource = false;
    _notify();
  }
}
