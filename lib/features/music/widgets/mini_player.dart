import 'package:flutter/material.dart';

import '../models/track_model.dart';
import '../services/player_service.dart';
import '../theme/app_colors.dart';

/// Compact controller for the shared audio engine. The tile opens the full
/// player; transport buttons control the same PlayerService instance.
class MiniPlayer extends StatelessWidget {
  final TrackModel track;
  final VoidCallback onTap;

  const MiniPlayer({super.key, required this.track, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return AnimatedBuilder(
      animation: player,
      builder: (context, _) {
        final isCurrent = player.hasSource && player.currentTrack?.id == track.id;
        final isPlaying = isCurrent && player.isPlaying;
        return Material(
          color: MusicColors.surface,
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: MusicColors.border)),
              ),
              child: Row(
                children: [
                  Text(track.coverEmoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: MusicColors.text,
                                fontWeight: FontWeight.w600)),
                        Text(isCurrent && player.isLoading
                                ? 'جارٍ التحميل…'
                                : track.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: MusicColors.text2, fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                    icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow,
                        color: MusicColors.text),
                    onPressed: () async {
                      try {
                        if (isCurrent) {
                          await player.togglePlayback();
                        } else if (track.audioUrl.trim().isNotEmpty) {
                          await player.playTrack(track);
                        } else {
                          onTap();
                        }
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))),
                        );
                      }
                    },
                  ),
                  IconButton(
                    tooltip: 'التالي',
                    icon: const Icon(Icons.skip_next, color: MusicColors.text2),
                    onPressed: player.canNavigateQueue
                        ? () async {
                            try {
                              final moved = await player.skipNext();
                              if (!moved && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('لا يوجد مسار تالٍ.')),
                                );
                              }
                            } catch (error) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))),
                              );
                            }
                          }
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
