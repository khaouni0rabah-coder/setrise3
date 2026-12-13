import 'package:flutter/material.dart';

import '../data/mock_tracks.dart';
import '../models/artist_model.dart';
import '../theme/app_colors.dart';
import 'now_playing_screen.dart';

class ArtistScreen extends StatelessWidget {
  final ArtistModel artist;
  const ArtistScreen({super.key, required this.artist});

  @override
  Widget build(BuildContext context) {
    final tracks = mockTracks.where((t) => t.artist == artist.name).toList();

    return Scaffold(
      backgroundColor: MusicColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                IconButton(
                  tooltip: 'رجوع',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: MusicColors.text),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(artist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: MusicColors.text,
                        fontSize: 20, fontWeight: FontWeight.w800))),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(child: CircleAvatar(
                    radius: 60,
                    backgroundColor: MusicColors.accent.withOpacity(0.1),
                    child: Text(artist.avatarEmoji,
                        style: const TextStyle(fontSize: 48)),
                  )),
                  const SizedBox(height: 12),
                  Text('${artist.monthlyListeners ~/ 1000000}M مستمع شهري',
                      style: const TextStyle(color: MusicColors.text2, fontSize: 14),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  if (tracks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('لا توجد مسارات لهذا الفنان في الكتالوج المحلي.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: MusicColors.text2)),
                    )
                  else
                    ...tracks.map((track) => ListTile(
                      leading: Text(track.coverEmoji,
                          style: const TextStyle(fontSize: 28)),
                      title: Text(track.title,
                          style: const TextStyle(color: MusicColors.text)),
                      subtitle: Text(track.audioUrl.isEmpty
                              ? 'ملف صوتي غير متوفر — اختر ملفاً محلياً من المشغل'
                              : track.artist,
                          style: const TextStyle(color: MusicColors.text2)),
                      trailing: const Icon(Icons.play_circle_outline,
                          color: MusicColors.accent),
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => NowPlayingScreen(track: track))),
                    )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
