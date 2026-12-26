import 'package:flutter/material.dart';
import '../data/mock_viewers.dart';
import '../models/live_room_model.dart';
import 'live_role_bar.dart';

class LiveTopBar extends StatelessWidget {
  final LiveRoomModel room;
  final LiveRole role;
  final bool following;
  final VoidCallback onProfile, onFollow, onViewers, onClose;

  const LiveTopBar({
    super.key,
    required this.room,
    required this.role,
    required this.following,
    required this.onProfile,
    required this.onFollow,
    required this.onViewers,
    required this.onClose,
  });

  Widget _pill(Widget child) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: Colors.black54, borderRadius: BorderRadius.circular(999)),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white, fontSize: 12);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _pill(Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                child: GestureDetector(
                  onTap: onProfile,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    CircleAvatar(radius: 17, child: Text(room.hostAvatar)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(room.hostName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: white.copyWith(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                  ]),
                ),
              ),
              if (role != LiveRole.host)
                IconButton.filled(
                  tooltip: following ? 'إلغاء المتابعة' : 'متابعة',
                  onPressed: onFollow,
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                      backgroundColor:
                          following ? Colors.white24 : Colors.white,
                      foregroundColor:
                          following ? Colors.white : Colors.black),
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (c, a) =>
                        ScaleTransition(scale: a, child: c),
                    child: Icon(following ? Icons.check : Icons.add,
                        key: ValueKey(following), size: 18),
                  ),
                ),
            ])),
          ),
        ),
        GestureDetector(
          onTap: onViewers,
          child: _pill(Row(children: [
            for (final v in mockViewers.take(2))
              CircleAvatar(radius: 14, child: Text(v.avatar)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('${room.viewerCount}', style: white),
            ),
          ])),
        ),
        IconButton(
          tooltip: role == LiveRole.host ? 'إنهاء البث' : 'خروج',
          onPressed: onClose,
          icon: const Icon(Icons.close, color: Colors.white),
        ),
      ]),
      const SizedBox(height: 6),
      _pill(Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          role == LiveRole.viewer ? room.title : '${role.label} · ${room.title}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: white,
        ),
      )),
    ]);
  }
}
