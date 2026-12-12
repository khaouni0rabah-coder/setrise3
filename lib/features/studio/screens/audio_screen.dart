library;

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../commands/editing_commands.dart';
import '../entities/layer.dart';
import '../entities/media_source.dart';
import '../entities/track.dart';
import '../state/studio_session.dart';
import '../theme/studio_colors.dart';
import '../utils/id_generator.dart';
import '../widgets/studio_button.dart';

/// استوديو الصوت: موسيقى من ملفات الهاتف + تعليق صوتي + مزج المستويات.
/// كل ما يُضاف هنا يصبح طبقة صوت حقيقية في مشروع المحرر.
class AudioScreen extends ConsumerStatefulWidget {
  const AudioScreen({super.key});

  @override
  ConsumerState<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends ConsumerState<AudioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final AudioRecorder _recorder = AudioRecorder();
  late final RecorderController _recorderWaveController;
  late final PlayerController _playerWaveController;
  final AudioPlayer _musicPlayer = AudioPlayer();
  final AudioPlayer _voicePlayer = AudioPlayer();

  bool _isRecording = false;
  bool _isMusicPlaying = false;
  bool _isVoicePlaying = false;
  double _musicVolume = 0.8;
  double _voiceVolume = 1.0;

  String? _musicPath;
  String? _musicName;
  int _musicDurationUs = 0;
  String? _addedMusicLayerId;

  String? _voicePath;
  int _voiceDurationUs = 0;
  String? _addedVoiceLayerId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _recorderWaveController = RecorderController()
      ..androidEncoder = AndroidEncoder.aac
      ..sampleRate = 44100
      ..bitRate = 128000;
    _playerWaveController = PlayerController();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _recorderWaveController.dispose();
    _playerWaveController.dispose();
    _recorder.dispose();
    _musicPlayer.dispose();
    _voicePlayer.dispose();
    super.dispose();
  }

  // ── مساعدات ────────────────────────────────────────────────────────────

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _fmt(int us) {
    final total = us ~/ 1000000;
    final m = (total ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _mimeFor(String path) {
    return switch (p.extension(path).toLowerCase()) {
      '.m4a' => 'audio/m4a',
      '.aac' => 'audio/aac',
      '.wav' => 'audio/wav',
      '.ogg' => 'audio/ogg',
      '.flac' => 'audio/flac',
      _ => 'audio/mpeg',
    };
  }

  /// يقرأ مدة الملف الصوتي (ميكروثانية) أو null إن تعذّر.
  Future<int?> _probe(String path) async {
    final probe = AudioPlayer();
    try {
      final d = await probe.setFilePath(path);
      return d?.inMicroseconds;
    } catch (_) {
      return null;
    } finally {
      await probe.dispose();
    }
  }

  // ── إضافة للمشروع ──────────────────────────────────────────────────────

  /// يضيف طبقة صوت للمشروع ويعيد معرّفها.
  String _addToProject({
    required String path,
    required int durationUs,
    required TrackKind kind,
    required double volume,
  }) {
    final notifier = ref.read(studioSessionProvider.notifier);
    final session = ref.read(studioSessionProvider);

    StudioTrack? track;
    for (final t in session.project.tracks) {
      if (t.kind == kind) {
        track = t;
        break;
      }
    }
    if (track == null) {
      final created = StudioTrack.create(
        id: IdGenerator.newTrack(),
        kind: kind,
        name: kind == TrackKind.music ? 'Music' : 'Voice',
      );
      notifier.execute(AddTrackCommand(track: created));
      track = created;
    }

    final source = MediaSource.file(
      id: IdGenerator.newSource(),
      path: path,
      mimeType: _mimeFor(path),
      duration: durationUs,
      width: 0,
      height: 0,
      createdAt: DateTime.now(),
    );

    final layer = AudioLayer(
      id: IdGenerator.newLayer(),
      trackId: track.id,
      source: source,
      start: session.playhead,
      duration: durationUs,
      volume: volume,
    );

    notifier.execute(AddAudioCommand(layer: layer, source: source));
    return layer.id;
  }

  void _setLayerVolume(String? layerId, double v) {
    if (layerId == null) return;
    ref
        .read(studioSessionProvider.notifier)
        .execute(UpdateVolumeCommand(layerId: layerId, newVolume: v));
  }

  // ── الموسيقى ───────────────────────────────────────────────────────────

  Future<void> _pickMusic() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.audio);
    final path = res?.files.single.path;
    if (path == null) return;

    final dur = await _probe(path);
    if (dur == null || dur == 0) {
      _snack('تعذّر قراءة هذا الملف الصوتي');
      return;
    }
    await _musicPlayer.stop();
    try {
      await _playerWaveController.preparePlayer(path: path);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _musicPath = path;
      _musicName = p.basenameWithoutExtension(path);
      _musicDurationUs = dur;
      _addedMusicLayerId = null;
      _isMusicPlaying = false;
    });
  }

  Future<void> _toggleMusicPreview() async {
    final path = _musicPath;
    if (path == null) return;
    if (_isMusicPlaying) {
      await _musicPlayer.pause();
      if (mounted) setState(() => _isMusicPlaying = false);
      return;
    }
    try {
      await _musicPlayer.setFilePath(path);
      await _musicPlayer.setVolume(_musicVolume);
      setState(() => _isMusicPlaying = true);
      await _musicPlayer.play();
    } catch (_) {
      _snack('تعذّر تشغيل المقطع');
    }
    if (mounted) setState(() => _isMusicPlaying = false);
  }

  void _addMusic() {
    final path = _musicPath;
    if (path == null) return;
    final id = _addToProject(
      path: path,
      durationUs: _musicDurationUs,
      kind: TrackKind.music,
      volume: _musicVolume,
    );
    setState(() => _addedMusicLayerId = id);
    _snack('تمت إضافة الموسيقى إلى المشروع');
  }

  // ── التعليق الصوتي ─────────────────────────────────────────────────────

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final path = await _recorderWaveController.stop();
      if (mounted) setState(() => _isRecording = false);
      if (path == null) return;
      final dur = await _probe(path);
      if (dur == null || dur == 0) {
        _snack('لم يُسجَّل أي صوت');
        return;
      }
      if (!mounted) return;
      setState(() {
        _voicePath = path;
        _voiceDurationUs = dur;
        _addedVoiceLayerId = null;
      });
    } else {
      if (!await _recorder.hasPermission()) {
        _snack('نحتاج إذن الميكروفون للتسجيل');
        return;
      }
      final dir = await getTemporaryDirectory();
      final path = p.join(
        dir.path,
        'studio_voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );
      await _recorderWaveController.record(path: path);
      if (mounted) setState(() => _isRecording = true);
    }
  }

  Future<void> _toggleVoicePreview() async {
    final path = _voicePath;
    if (path == null) return;
    if (_isVoicePlaying) {
      await _voicePlayer.pause();
      if (mounted) setState(() => _isVoicePlaying = false);
      return;
    }
    try {
      await _voicePlayer.setFilePath(path);
      await _voicePlayer.setVolume(_voiceVolume);
      setState(() => _isVoicePlaying = true);
      await _voicePlayer.play();
    } catch (_) {
      _snack('تعذّر تشغيل التسجيل');
    }
    if (mounted) setState(() => _isVoicePlaying = false);
  }

  void _addVoice() {
    final path = _voicePath;
    if (path == null) return;
    final id = _addToProject(
      path: path,
      durationUs: _voiceDurationUs,
      kind: TrackKind.voiceover,
      volume: _voiceVolume,
    );
    setState(() => _addedVoiceLayerId = id);
    _snack('تمت إضافة التعليق الصوتي إلى المشروع');
  }

  // ── الواجهة ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StudioColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            TabBar(
              controller: _tabController,
              indicatorColor: StudioColors.accent,
              labelColor: StudioColors.textPrimary,
              unselectedLabelColor: StudioColors.textTertiary,
              tabs: const [
                Tab(icon: Icon(Icons.music_note), text: 'Music'),
                Tab(icon: Icon(Icons.mic), text: 'Voice'),
                Tab(icon: Icon(Icons.equalizer), text: 'Mix'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildMusicTab(),
                  _buildVoiceTab(),
                  _buildMixTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(StudioSpacing.md),
      child: Row(
        children: [
          StudioButton(
            icon: Icons.close,
            label: '',
            variant: StudioButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          const Text('Audio Studio',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: StudioColors.textPrimary)),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildMusicTab() {
    final hasTrack = _musicPath != null;
    return ListView(
      padding: const EdgeInsets.all(StudioSpacing.xl),
      children: [
        Container(
          padding: const EdgeInsets.all(StudioSpacing.lg),
          decoration: BoxDecoration(
            color: StudioColors.surfaceRaised,
            borderRadius: BorderRadius.circular(StudioRadius.lg),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: hasTrack ? _toggleMusicPreview : null,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: StudioColors.accent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(StudioRadius.md),
                      ),
                      child: Icon(
                        hasTrack
                            ? (_isMusicPlaying ? Icons.pause : Icons.play_arrow)
                            : Icons.music_note,
                        color: StudioColors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: StudioSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(hasTrack ? _musicName! : 'No track selected',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: StudioColors.textPrimary,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(
                            hasTrack
                                ? _fmt(_musicDurationUs)
                                : 'Tap below to pick a song',
                            style: const TextStyle(
                                color: StudioColors.textTertiary,
                                fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
              if (hasTrack) ...[
                const SizedBox(height: StudioSpacing.lg),
                AudioFileWaveforms(
                  playerController: _playerWaveController,
                  size: const Size(double.infinity, 70),
                  waveformType: WaveformType.fitWidth,
                  playerWaveStyle: const PlayerWaveStyle(
                    fixedWaveColor: Colors.white30,
                    liveWaveColor: StudioColors.accent,
                    spacing: 6,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: StudioSpacing.xl),
        StudioButton(
          label: 'Pick from library',
          icon: Icons.library_music,
          variant: StudioButtonVariant.secondary,
          fullWidth: true,
          onPressed: _pickMusic,
        ),
        const SizedBox(height: StudioSpacing.md),
        Container(
          padding: const EdgeInsets.all(StudioSpacing.md),
          decoration: BoxDecoration(
            color: StudioColors.surfaceRaised,
            borderRadius: BorderRadius.circular(StudioRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Music Volume',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: StudioColors.textSecondary)),
              Slider(
                value: _musicVolume,
                onChanged: (v) => setState(() {
                  _musicVolume = v;
                  _musicPlayer.setVolume(v);
                  _setLayerVolume(_addedMusicLayerId, v);
                }),
              ),
            ],
          ),
        ),
        if (hasTrack) ...[
          const SizedBox(height: StudioSpacing.lg),
          StudioButton(
            label: _addedMusicLayerId == null
                ? 'Add to project'
                : 'Added ✓ (tap to add again)',
            icon: Icons.add_circle_outline,
            fullWidth: true,
            onPressed: _addMusic,
          ),
        ],
      ],
    );
  }

  Widget _buildVoiceTab() {
    final hasVoice = _voicePath != null && !_isRecording;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(StudioSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Voice Over',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: StudioColors.textSecondary)),
            const SizedBox(height: StudioSpacing.xxl),
            if (_isRecording)
              AudioWaveforms(
                recorderController: _recorderWaveController,
                size: const Size(280, 80),
                waveStyle: const WaveStyle(
                  waveColor: StudioColors.accent,
                  extendWaveform: true,
                  showMiddleLine: false,
                ),
              )
            else
              Container(
                width: 280,
                height: 80,
                decoration: BoxDecoration(
                  color: StudioColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(StudioRadius.md),
                ),
                child: Center(
                  child: Text(
                      hasVoice
                          ? 'Recorded ${_fmt(_voiceDurationUs)}'
                          : 'Press the mic to record',
                      style: const TextStyle(
                          color: StudioColors.textTertiary, fontSize: 13)),
                ),
              ),
            const SizedBox(height: StudioSpacing.xxl),
            GestureDetector(
              onTap: _toggleRecording,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _isRecording
                      ? StudioColors.error
                      : StudioColors.accent,
                  shape: _isRecording ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius:
                      _isRecording ? BorderRadius.circular(20) : null,
                ),
                child: Icon(
                  _isRecording ? Icons.stop : Icons.mic,
                  color: StudioColors.onAccent,
                  size: 32,
                ),
              ),
            ),
            if (hasVoice) ...[
              const SizedBox(height: StudioSpacing.xxl),
              SizedBox(
                width: 280,
                child: Column(
                  children: [
                    StudioButton(
                      label: _isVoicePlaying ? 'Pause' : 'Play recording',
                      icon: _isVoicePlaying ? Icons.pause : Icons.play_arrow,
                      variant: StudioButtonVariant.secondary,
                      fullWidth: true,
                      onPressed: _toggleVoicePreview,
                    ),
                    const SizedBox(height: StudioSpacing.md),
                    StudioButton(
                      label: _addedVoiceLayerId == null
                          ? 'Add to project'
                          : 'Added ✓ (tap to add again)',
                      icon: Icons.add_circle_outline,
                      fullWidth: true,
                      onPressed: _addVoice,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMixTab() {
    return ListView(
      padding: const EdgeInsets.all(StudioSpacing.xl),
      children: [
        const Text('Mix Levels',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: StudioColors.textSecondary)),
        const SizedBox(height: StudioSpacing.xl),
        _volumeSlider(
            label: 'Music',
            icon: Icons.music_note,
            value: _musicVolume,
            color: StudioColors.trackAudio,
            onChanged: (v) => setState(() {
                  _musicVolume = v;
                  _musicPlayer.setVolume(v);
                  _setLayerVolume(_addedMusicLayerId, v);
                })),
        const SizedBox(height: StudioSpacing.md),
        _volumeSlider(
            label: 'Voice Over',
            icon: Icons.mic,
            value: _voiceVolume,
            color: StudioColors.accent,
            onChanged: (v) => setState(() {
                  _voiceVolume = v;
                  _voicePlayer.setVolume(v);
                  _setLayerVolume(_addedVoiceLayerId, v);
                })),
      ],
    );
  }

  Widget _volumeSlider({
    required String label,
    required IconData icon,
    required double value,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: StudioSpacing.lg, vertical: StudioSpacing.md),
      decoration: BoxDecoration(
        color: StudioColors.surfaceRaised,
        borderRadius: BorderRadius.circular(StudioRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: StudioSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: StudioColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
                Slider(value: value, activeColor: color, onChanged: onChanged),
              ],
            ),
          ),
          SizedBox(
            width: 40,
            child: Text('${(value * 100).round()}%',
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w600, fontSize: 11),
                textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}
