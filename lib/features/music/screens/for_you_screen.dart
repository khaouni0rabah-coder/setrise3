import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../models/track_model.dart';
import '../controllers/for_you_controller.dart';
import '../controllers/library_controller.dart';
import '../widgets/music_card.dart';
import '../widgets/mini_player.dart';
import 'now_playing_screen.dart';
import 'search_screen.dart';
import 'library_screen.dart';

class ForYouScreen extends StatefulWidget {
  const ForYouScreen({super.key});

  @override
  State<ForYouScreen> createState() => _ForYouScreenState();
}

class _ForYouScreenState extends State<ForYouScreen> {
  final _controller = ForYouController();
  final _library = LibraryController();
  final _pageCtrl = PageController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
    _controller.load();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _library.dispose();
    super.dispose();
  }

  void _openPlayer(TrackModel track) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => NowPlayingScreen(track: track)));
  }

  void _onLike(TrackModel track) {
    _library.toggleLike(track);
    setState(() {});
  }

  Future<void> _onShare(TrackModel track) async {
    final text = '${track.title} — ${track.artist} عبر SetRise';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ معلومات المسار للمشاركة.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MusicColors.bg,
      body: SafeArea(
        child: Stack(
          children: [
            if (_controller.isLoading && _controller.tracks.isEmpty)
              const Center(child: CircularProgressIndicator(color: MusicColors.accent))
            else if (_controller.tracks.isEmpty)
              Center(child: Text(
                  _controller.error == null
                      ? 'لا توجد توصيات متاحة حالياً.'
                      : 'تعذّر تحميل التوصيات: ${_controller.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: MusicColors.text2)))
            else
              PageView.builder(
                controller: _pageCtrl,
                scrollDirection: Axis.vertical,
                itemCount: _controller.tracks.length,
                onPageChanged: (i) => setState(() => _currentIndex = i),
                itemBuilder: (_, i) {
                  final track = _controller.tracks[i];
                  return MusicCard(
                    track: track,
                    onTap: () => _openPlayer(track),
                    onLike: () => _onLike(track),
                    onShare: () => _onShare(track),
                  );
                },
              ),
            Positioned(
              top: 0, left: 0, right: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text('For You', style: TextStyle(color: MusicColors.text, fontSize: 22, fontWeight: FontWeight.w900)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
                      child: const Icon(Icons.search, color: MusicColors.text, size: 26),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen())),
                      child: const Icon(Icons.library_music, color: MusicColors.text, size: 26),
                    ),
                  ],
                ),
              ),
            ),
            if (_controller.isPreviewData && _controller.tracks.isNotEmpty)
              Positioned(
                top: 68, left: 16,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: MusicColors.surface.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: MusicColors.border),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Text('كتالوج معاينة',
                        style: TextStyle(color: MusicColors.text2, fontSize: 10)),
                  ),
                ),
              ),
            if (_controller.tracks.isNotEmpty)
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Builder(builder: (context) {
                  final safeIndex = _currentIndex
                      .clamp(0, _controller.tracks.length - 1)
                      .toInt();
                  final currentTrack = _controller.tracks[safeIndex];
                  return MiniPlayer(
                    track: currentTrack,
                    onTap: () => _openPlayer(currentTrack),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }
}
