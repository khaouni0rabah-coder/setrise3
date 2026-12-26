import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/live_room_model.dart';

/// نافذة بث مصغرة عائمة (PiP داخل التطبيق).
/// تبقى فوق الشاشة الرئيسية بعد الخروج من البث، وتُغلق بـ X.
class LiveMiniPlayer extends StatefulWidget {
  final LiveRoomModel room;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  const LiveMiniPlayer({
    super.key,
    required this.room,
    required this.onOpen,
    required this.onClose,
  });

  @override
  State<LiveMiniPlayer> createState() => _LiveMiniPlayerState();
}

class _LiveMiniPlayerState extends State<LiveMiniPlayer>
    with SingleTickerProviderStateMixin {
  Offset _offset = const Offset(0, 0);
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _pulse.stop();
    } else {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    return PositionedDirectional(
      end: 12,
      bottom: 92,
      child: Transform.translate(
        offset: _offset,
        child: GestureDetector(
          onPanUpdate: (d) => setState(() => _offset += d.delta),
          onTap: widget.onOpen,
          child: Material(
            color: const Color(0xFF171719),
            elevation: 14,
            shadowColor: Colors.black,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: 148,
              height: 196,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: Text(
                      room.thumbnailEmoji ?? '🔴',
                      style: const TextStyle(fontSize: 58),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black54,
                          Colors.transparent,
                          Colors.black87,
                        ],
                        stops: [0, 0.45, 1],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, __) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white
                              .withValues(alpha: 0.75 + 0.25 * _pulse.value),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 2,
                    end: 2,
                    child: IconButton(
                      tooltip: 'إغلاق النافذة المصغرة',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close,
                          color: Colors.white, size: 19),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        widget.onClose();
                      },
                    ),
                  ),
                  PositionedDirectional(
                    start: 10,
                    end: 10,
                    bottom: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          room.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.white24,
                              child: Text(room.hostAvatar,
                                  style: const TextStyle(fontSize: 11)),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                room.hostName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            const Icon(Icons.open_in_full,
                                color: Colors.white54, size: 14),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
