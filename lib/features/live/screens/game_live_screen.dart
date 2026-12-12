import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/mock_live_rooms.dart';
import 'live_room_screen.dart';

/// تبويب بثوث الألعاب — يعرض البثوث ذات فئة الألعاب.
class GameLiveScreen extends StatelessWidget {
  const GameLiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final gameRooms = mockLiveRooms
        .where((room) => room.isLive && room.category?.contains('ألعاب') == true)
        .toList();

    return Scaffold(
      backgroundColor: colors.background,
      body: gameRooms.isEmpty
          ? Center(
              child: Text(
                'لا توجد بثوث ألعاب الآن',
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: colors.textSecondary),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: gameRooms.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final room = gameRooms[index];
                return Material(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LiveRoomScreen(room: room),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: colors.divider),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.brandViolet.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              room.thumbnailEmoji ?? '🎮',
                              style: const TextStyle(fontSize: 29),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  room.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${room.hostName} · ${room.viewerCount} مشاهد',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: colors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.play_circle_fill_rounded,
                            color: colors.secondary,
                            size: 32,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
