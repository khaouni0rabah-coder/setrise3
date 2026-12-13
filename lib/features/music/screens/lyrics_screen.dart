import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class LyricsScreen extends StatelessWidget {
  final String trackTitle;
  const LyricsScreen({super.key, required this.trackTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MusicColors.bg,
      appBar: AppBar(
        backgroundColor: MusicColors.bg,
        foregroundColor: MusicColors.text,
        title: Text(trackTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lyrics_outlined,
                  size: 54, color: MusicColors.accent),
              const SizedBox(height: 16),
              const Text('الكلمات غير متاحة حالياً',
                  style: TextStyle(color: MusicColors.text,
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text(
                'لم يتم ربط مزود كلمات الأغاني بعد. لن نعرض نصاً تجريبياً على أنه كلمات حقيقية.',
                textAlign: TextAlign.center,
                style: TextStyle(color: MusicColors.text2, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
