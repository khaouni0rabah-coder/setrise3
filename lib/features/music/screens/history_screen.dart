import 'package:flutter/material.dart';

import '../controllers/library_controller.dart';
import '../models/track_model.dart';
import '../theme/app_colors.dart';
import '../widgets/track_tile.dart';
import 'now_playing_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final LibraryController _library = LibraryController();

  @override
  void dispose() {
    _library.dispose();
    super.dispose();
  }

  Future<void> _openTrack(TrackModel track) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NowPlayingScreen(track: track)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tracks = _library.recentlyPlayed;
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
                const Text('سجل الاستماع',
                    style: TextStyle(color: MusicColors.text, fontSize: 22,
                        fontWeight: FontWeight.w900)),
              ]),
            ),
            Expanded(
              child: tracks.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Text(
                          'لا يوجد سجل بعد. ستظهر هنا الملفات التي شغّلتها فعلياً خلال الجلسة الحالية.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: MusicColors.text2, height: 1.5),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: tracks.length,
                      itemBuilder: (_, index) => TrackTile(
                        track: tracks[index],
                        onTap: () => _openTrack(tracks[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
