import 'package:flutter/material.dart';
import '../models/track_model.dart';

class NowPlayingSwipe extends StatelessWidget {
  final TrackModel track;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const NowPlayingSwipe(
      {super.key,
      required this.track,
      required this.onNext,
      required this.onPrevious});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity < 0) onNext();
          if (velocity > 0) onPrevious();
        },
        child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
                color: const Color(0xFF131922),
                borderRadius: BorderRadius.circular(24)),
            child: Center(
                child: Text(track.coverEmoji,
                    style: const TextStyle(fontSize: 112)))),
      );
}
