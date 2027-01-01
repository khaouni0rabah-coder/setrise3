import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Local-only preview of a "published" video: full-screen, looping,
/// tap to pause. Nothing is uploaded anywhere.
class LocalPostViewerScreen extends StatefulWidget {
  final String mediaPath;
  final bool isVideo;
  final String caption;
  final String? musicTrack;

  const LocalPostViewerScreen({
    super.key,
    required this.mediaPath,
    required this.isVideo,
    this.caption = '',
    this.musicTrack,
  });

  @override
  State<LocalPostViewerScreen> createState() => _LocalPostViewerScreenState();
}

class _LocalPostViewerScreenState extends State<LocalPostViewerScreen> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.isVideo) _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      final c = VideoPlayerController.file(File(widget.mediaPath));
      await c.initialize();
      await c.setLooping(true);
      await c.play();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _controller = c);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    final c = _controller;
    if (c == null) return;
    setState(() => c.value.isPlaying ? c.pause() : c.play());
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (!widget.isVideo)
            Image.file(File(widget.mediaPath), fit: BoxFit.contain)
          else if (_failed)
            const Center(
              child: Text('تعذر تشغيل الفيديو',
                  style: TextStyle(color: Colors.white)),
            )
          else if (c == null)
            const Center(child: CircularProgressIndicator())
          else
            GestureDetector(
              onTap: _togglePlay,
              child: Center(
                child: AspectRatio(
                  aspectRatio: c.value.aspectRatio,
                  child: VideoPlayer(c),
                ),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 32,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('You',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                  if (widget.caption.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(widget.caption,
                        style: const TextStyle(color: Colors.white)),
                  ],
                  if (widget.musicTrack != null) ...[
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.music_note,
                          color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(widget.musicTrack!,
                          style: const TextStyle(color: Colors.white)),
                    ]),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.of(context)
                    .popUntil((route) => route.isFirst),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
