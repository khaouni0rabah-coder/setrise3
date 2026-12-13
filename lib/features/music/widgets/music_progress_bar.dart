import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MusicProgressBar extends StatelessWidget {
  final Duration duration;
  final Stream<Duration>? positionStream;
  final ValueChanged<Duration>? onSeek;
  final bool enabled;

  const MusicProgressBar({
    super.key,
    required this.duration,
    this.positionStream,
    this.onSeek,
    this.enabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: positionStream,
      initialData: Duration.zero,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final totalMicros = duration.inMicroseconds;
        final rawProgress = totalMicros <= 0
            ? 0.0
            : position.inMicroseconds / totalMicros;
        final progress = rawProgress.clamp(0.0, 1.0).toDouble();

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                activeTrackColor: MusicColors.accent,
                inactiveTrackColor: MusicColors.text2.withOpacity(0.3),
                thumbColor: MusicColors.accent,
              ),
              child: Slider(
                value: progress,
                onChanged: enabled && totalMicros > 0 && onSeek != null
                    ? (value) => onSeek!(Duration(
                        microseconds: (totalMicros * value).round()))
                    : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatTime(position),
                      style: const TextStyle(
                          color: MusicColors.text2, fontSize: 11)),
                  Text(_formatTime(duration),
                      style: const TextStyle(
                          color: MusicColors.text2, fontSize: 11)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatTime(Duration value) {
    final minutes = value.inMinutes.toString().padLeft(2, '0');
    final seconds = (value.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
