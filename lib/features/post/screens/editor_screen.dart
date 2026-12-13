import 'dart:io';
import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import 'package:go_router/go_router.dart';
import '../../studio/navigation/studio_import.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';
import '../widgets/music_picker_sheet.dart';
import '../theme/app_colors.dart';
import '../data/filters_data.dart';
import 'publish_screen.dart';

class EditorScreen extends StatefulWidget {
  final String mediaPath;
  final bool isVideo;
  final String? initialMusic;
  const EditorScreen({super.key, required this.mediaPath, required this.isVideo, this.initialMusic});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  int _selectedFilterIndex = 0;
  double _filterIntensity = 1.0;
  String? _selectedMusicTrack;
  String? _taggedProduct;
  String? _selectedLocation;
  String? _mentionedUser;
  double _playbackSpeed = 1.0;
  bool _isFlipped = false;

  VideoPlayerController? _video;
  final AudioPlayer _audio = AudioPlayer();

  // مقاطع تجريبية مجانية (SoundHelix) لتشغيل الموسيقى فعلياً
  static const Map<String, String> _sampleUrls = {
    'Epic Beat': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    'Chill Vibes': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    'Trap Energy': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    'Acoustic Mood': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
    'Original Sound': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
  };

  @override
  void initState() {
    super.initState();
    if (widget.isVideo) {
      final c = VideoPlayerController.file(File(widget.mediaPath));
      _video = c;
      c.initialize().then((_) {
        c.setLooping(true);
        c.play();
        if (mounted) setState(() {});
      }).catchError((_) {});
    }
    if (widget.initialMusic != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _applyMusic(widget.initialMusic!));
    }
  }

  @override
  void dispose() {
    _video?.dispose();
    _audio.dispose();
    super.dispose();
  }

  Future<void> _applyMusic(String name) async {
    setState(() => _selectedMusicTrack = name);
    final url = _sampleUrls[name];
    if (url == null) return;
    try {
      await _video?.setVolume(0);
      await _audio.setUrl(url);
      await _audio.setLoopMode(LoopMode.one);
      await _audio.play();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر تشغيل الموسيقى (تحقق من الإنترنت)')),
        );
      }
    }
  }

  void _openAdvanced() {
    final v = _video;
    final ready = widget.isVideo && v != null && v.value.isInitialized;
    _video?.pause();
    _audio.pause();
    GoRouter.of(context).push(
      '/editor',
      extra: StudioImport(
        path: widget.mediaPath,
        isVideo: widget.isVideo,
        durationUs: ready ? v!.value.duration.inMicroseconds : 5000000,
        width: ready ? v!.value.size.width.toInt() : 1080,
        height: ready ? v!.value.size.height.toInt() : 1920,
      ),
    );
  }

  void _pickMusic() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MusicPickerSheet(onTrackSelected: _applyMusic),
    );
  }

  Future<void> _toggleSpeed() async {
    if (!widget.isVideo || _video == null || !_video!.value.isInitialized) {
      FeatureNotice.unavailable(context, 'سرعة تشغيل الفيديو');
      return;
    }
    const speeds = <double>[1.0, 1.25, 1.5, 2.0];
    final currentIndex = speeds.indexOf(_playbackSpeed);
    final next = speeds[(currentIndex + 1) % speeds.length];
    try {
      await _video!.setPlaybackSpeed(next);
      if (mounted) setState(() => _playbackSpeed = next);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذّر تغيير السرعة: $error')));
    }
  }

  void _toggleFlip() => setState(() => _isFlipped = !_isFlipped);

  void _pickProduct() => FeatureNotice.unavailable(context, 'ربط المنتج بالمنشور');
  void _pickLocation() => FeatureNotice.unavailable(context, 'إضافة موقع للمنشور');
  void _pickMention() => FeatureNotice.unavailable(context, 'الإشارة إلى مستخدم');

  @override
  Widget build(BuildContext context) {
    final filter = availableFilters[_selectedFilterIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // معاينة حقيقية للصورة / الفيديو
          Positioned.fill(
            child: widget.isVideo
                ? (_video != null && _video!.value.isInitialized
                    ? GestureDetector(
                        onTap: () => setState(() {
                          _video!.value.isPlaying ? _video!.pause() : _video!.play();
                        }),
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.diagonal3Values(_isFlipped ? -1.0 : 1.0, 1.0, 1.0),
                          child: FittedBox(
                          fit: BoxFit.cover,
                          clipBehavior: Clip.hardEdge,
                          child: SizedBox(
                            width: _video!.value.size.width,
                            height: _video!.value.size.height,
                            child: VideoPlayer(_video!),
                          ),
                        ),
                        ),
                      )
                    : const Center(child: CircularProgressIndicator(color: Colors.white54)))
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.diagonal3Values(_isFlipped ? -1.0 : 1.0, 1.0, 1.0),
                    child: Image.file(
                    File(widget.mediaPath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Text('تعذّر عرض الصورة', style: TextStyle(color: Colors.white54)),
                    ),
                  ),
                  ),
          ),

          // شارة الموسيقى المختارة
          if (_selectedMusicTrack != null)
            Positioned(
              top: 70,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                  child: Text('🎵 $_selectedMusicTrack', style: const TextStyle(color: Colors.white, fontSize: 13)),
                ),
              ),
            ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: Colors.white, size: 28),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      // Navigate to publish screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PublishScreen(
                            mediaPath: widget.mediaPath,
                            isVideo: widget.isVideo,
                            filter: filter,
                            filterIntensity: _filterIntensity,
                            musicTrack: _selectedMusicTrack,
                            product: _taggedProduct,
                            location: _selectedLocation,
                            mentionedUser: _mentionedUser,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: PostColors.accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('Next', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom tools
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Filters bar
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: availableFilters.length,
                    itemBuilder: (context, index) {
                      final f = availableFilters[index];
                      final isSelected = index == _selectedFilterIndex;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFilterIndex = index;
                            _filterIntensity = 1.0;
                          });
                        },
                        child: Container(
                          width: 70,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: isSelected ? PostColors.accent : Colors.white10,
                            borderRadius: BorderRadius.circular(14),
                            border: isSelected ? Border.all(color: PostColors.accent, width: 2) : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(f.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(f.name, style: TextStyle(color: isSelected ? PostColors.accent : Colors.white70, fontSize: 10)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),

                // Tools row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ToolBtn(icon: Icons.auto_fix_high, label: 'Pro', onTap: _openAdvanced),
                      _ToolBtn(icon: Icons.tune, label: 'Trim', onTap: _openAdvanced),
                      _ToolBtn(icon: Icons.speed, label: '${_playbackSpeed}x', onTap: _toggleSpeed),
                      _ToolBtn(icon: Icons.flip, label: _isFlipped ? 'Flipped' : 'Flip', onTap: _toggleFlip),
                      _ToolBtn(icon: Icons.music_note, label: 'Music', onTap: _pickMusic),
                      _ToolBtn(icon: Icons.shopping_bag, label: 'Product', onTap: _pickProduct),
                      _ToolBtn(icon: Icons.location_on, label: 'Location', onTap: _pickLocation),
                      _ToolBtn(icon: Icons.person_add, label: 'Mention', onTap: _pickMention),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ToolBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ],
      ),
    );
  }
}
