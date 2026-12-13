import 'package:flutter/material.dart';
import '../../../core/theme/aurora.dart';
import '../models/live_room_model.dart';
import '../../user/screens/user_preview_sheet.dart';

class LiveRoomCard extends StatelessWidget {
  final LiveRoomModel room;
  final VoidCallback onTap;

  const LiveRoomCard({super.key, required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Semantics(
      button: true,
      label: 'بث مباشر: ${room.title}، المضيف ${room.hostName}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.divider.withOpacity(0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة الغلاف
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 180,
                width: double.infinity,
                color: colors.brandViolet.withOpacity(0.10),
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        room.thumbnailEmoji ?? '🔴',
                        style: const TextStyle(fontSize: 64),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 10,
                      start: 10,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.58),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                          child: Text(
                            'معاينة',
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                    // شارة LIVE
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: colors.error, borderRadius: BorderRadius.circular(8)),
                        child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
                    ),
                    // عدد المشاهدين
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(8)),
                        child: Row(children: [
                          const Icon(Icons.visibility, color: Colors.white, size: 12),
                          const SizedBox(width: 4),
                          Text('${room.viewerCount}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            // معلومات المضيف
            Row(children: [
              GestureDetector(
                onTap: () => showUserPreviewSheet(
                  context, userId: room.hostId, userName: room.hostName,
                  username: '@${room.hostName}', accent: colors.brandViolet,
                ),
                child: CircleAvatar(radius: 18, backgroundColor: colors.secondary.withOpacity(0.1), child: Text(room.hostAvatar, style: const TextStyle(fontSize: 18))),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(room.hostName, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700))),
            ]),
            const SizedBox(height: 8),
            Text(room.title, style: TextStyle(color: colors.textPrimary, fontSize: 14)),
            if (room.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: room.tags.map((tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: colors.brandViolet.withOpacity(0.10), borderRadius: BorderRadius.circular(8)),
                      child: Text(tag, style: TextStyle(color: colors.secondary, fontSize: 10)),
                    )).toList(),
              ),
            ],
          ],
        ),
        ),
      ),
    );
  }
}
