import 'package:flutter/material.dart';
import '../models/live_room_model.dart';
import 'live_role_bar.dart';
import 'creator_tier.dart';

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

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(
        color: Colors.white,
        fontSize: 12,
        shadows: [Shadow(color: Colors.black87, blurRadius: 6)]);
    return Column(children: [
      Row(children: [
        Expanded(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: onProfile,
            leading: TierAvatar(userId: room.hostId, avatar: room.hostAvatar),
            title: Text(room.hostName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: white.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(room.title,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: white),
          ),
        ),
        if (role != LiveRole.host)
          liveButton(following ? Icons.check : Icons.add,
              following ? 'إلغاء المتابعة' : 'متابعة', onFollow,
              active: !following),
        TextButton.icon(
          onPressed: onViewers,
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          icon: const Icon(Icons.people_outline, size: 18),
          label: Text('${room.viewerCount}'),
        ),
        liveButton(Icons.close,
            role == LiveRole.host ? 'إنهاء البث' : 'خروج', onClose),
      ]),
    ]);
  }
}
