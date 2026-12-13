import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;

import '../controllers/library_controller.dart';
import '../models/track_model.dart';
import '../services/player_service.dart';
import '../theme/app_colors.dart';
import '../widgets/like_button.dart';
import '../widgets/music_progress_bar.dart';
import '../widgets/music_queue_sheet.dart';
import '../widgets/now_playing_swipe.dart';
import '../widgets/share_music_button.dart';
import '../../comment/screens/comments_screen.dart';
import '../../user/screens/user_preview_sheet.dart';
import 'lyrics_screen.dart';

class NowPlayingScreen extends StatefulWidget {
  final TrackModel track;
  const NowPlayingScreen({super.key, required this.track});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  final PlayerService _player = PlayerService.instance;
  final LibraryController _libraryCtrl = LibraryController();

  @override
  void dispose() {
    _libraryCtrl.dispose();
    super.dispose();
  }

  Future<void> _playOrPause() async {
    try {
      if (_player.hasSource && _player.currentTrack?.id == widget.track.id) {
        await _player.togglePlayback();
      } else if (widget.track.audioUrl.trim().isNotEmpty) {
        await _player.playTrack(widget.track);
        _libraryCtrl.addToRecentlyPlayed(widget.track);
      } else {
        final imported = await _player.pickAndPlayLocalAudio();
        if (imported != null) _libraryCtrl.addToRecentlyPlayed(imported);
      }
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    }
  }

  Future<void> _importAudio() async {
    try {
      final imported = await _player.pickAndPlayLocalAudio();
      if (imported != null) {
        _libraryCtrl.addToRecentlyPlayed(imported);
        _showMessage('بدأ تشغيل ${imported.title}');
      }
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    }
  }

  Future<void> _skip(bool next) async {
    try {
      final moved = next ? await _player.skipNext() : await _player.skipPrevious();
      if (!moved) _showMessage('لا توجد مسارات أخرى في قائمة التشغيل.');
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    }
  }

  Future<void> _showQueue() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MusicQueueSheet(queue: _player.queue),
    );
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _player,
      builder: (context, _) {
        final track = _player.currentTrack ?? widget.track;
        final duration = _player.duration > Duration.zero
            ? _player.duration
            : track.duration;
        final isCurrent = _player.hasSource && _player.currentTrack?.id == track.id;

        return Scaffold(
          backgroundColor: MusicColors.bg,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'إغلاق المشغل',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.keyboard_arrow_down,
                            color: MusicColors.text, size: 32),
                      ),
                      const Spacer(),
                      const Text('Now Playing',
                          style: TextStyle(color: MusicColors.text2, fontSize: 13)),
                      const Spacer(),
                      ShareMusicButton(track: track),
                    ],
                  ),
                ),
                const Spacer(),
                NowPlayingSwipe(
                  track: track,
                  onNext: () => _skip(true),
                  onPrevious: () => _skip(false),
                ),
                const SizedBox(height: 22),
                if (!isCurrent)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      track.audioUrl.isEmpty
                          ? 'المكتبة الحالية بيانات تعريفية. اختر ملفاً صوتياً من جهازك للتشغيل.'
                          : 'المسار جاهز للتشغيل.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: MusicColors.text2, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => showUserPreviewSheet(
                    context,
                    userId: track.artist,
                    userName: track.artist,
                    username: '@${track.artist}',
                    accent: MusicColors.accent,
                  ),
                  child: Column(
                    children: [
                      Text(track.title,
                          style: const TextStyle(
                              color: MusicColors.text,
                              fontSize: 24,
                              fontWeight: FontWeight.w800),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 6),
                      Text(track.artist,
                          style: const TextStyle(
                              color: MusicColors.accent, fontSize: 16)),
                      Text(track.album,
                          style: const TextStyle(
                              color: MusicColors.text2, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: MusicProgressBar(
                    duration: duration,
                    positionStream: _player.positionStream,
                    onSeek: _player.seek,
                    enabled: isCurrent,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'خلط القائمة',
                      color: _player.shuffleEnabled
                          ? MusicColors.accent
                          : MusicColors.text2,
                      onPressed: _player.canNavigateQueue
                          ? _player.toggleShuffle
                          : null,
                      icon: const Icon(Icons.shuffle),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'السابق',
                      iconSize: 34,
                      icon: const Icon(Icons.skip_previous,
                          color: MusicColors.text),
                      onPressed: _player.canNavigateQueue
                          ? () => _skip(false)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      button: true,
                      label: _player.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                      child: GestureDetector(
                        onTap: _playOrPause,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 68,
                          height: 68,
                          decoration: const BoxDecoration(
                              color: MusicColors.accent, shape: BoxShape.circle),
                          child: Icon(
                            _player.isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'التالي',
                      iconSize: 34,
                      icon: const Icon(Icons.skip_next, color: MusicColors.text),
                      onPressed: _player.canNavigateQueue
                          ? () => _skip(true)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: _player.loopMode == LoopMode.one
                          ? 'إلغاء تكرار المسار'
                          : 'تكرار المسار',
                      color: _player.loopMode == LoopMode.off
                          ? MusicColors.text2
                          : MusicColors.accent,
                      onPressed: _player.cycleRepeatMode,
                      icon: Icon(_player.loopMode == LoopMode.one
                          ? Icons.repeat_one
                          : Icons.repeat),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    LikeButton(track: track, controller: _libraryCtrl),
                    _actionBtn(Icons.comment_outlined, 'Comments', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CommentsScreen(
                            contextId: track.id,
                            contextName: track.title,
                            accent: MusicColors.accent,
                          ),
                        ),
                      );
                    }),
                    _actionBtn(Icons.file_open_outlined, 'Import', _importAudio),
                    _actionBtn(Icons.lyrics_outlined, 'Lyrics', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => LyricsScreen(trackTitle: track.title)),
                      );
                    }),
                    _actionBtn(Icons.queue_music, 'Queue', _showQueue),
                  ],
                ),
                const Spacer(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
        child: Column(
          children: [
            Icon(icon, color: MusicColors.text2, size: 23),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(color: MusicColors.text2, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
