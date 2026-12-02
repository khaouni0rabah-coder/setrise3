import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_live_rooms.dart';
import 'live_room_screen.dart';

/// تبويب بثوث الألعاب — يعرض البثوث ذات فئة الألعاب.
class GameLiveScreen extends StatelessWidget {
  const GameLiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameRooms = mockLiveRooms
        .where((r) => r.isLive && r.category?.contains('ألعاب') == true)
        .toList();
    return Scaffold(
      backgroundColor: LiveColors.bg,
      body: SafeArea(
        child: gameRooms.isEmpty
            ? const Center(child: Text('لا توجد بثوث ألعاب الآن',
                style: TextStyle(color: LiveColors.text2)))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: gameRooms.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final r = gameRooms[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => LiveRoomScreen(room: r))),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: LiveColors.surface, borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: LiveColors.border),
                      ),
                      child: Row(children: [
                        Text(r.thumbnailEmoji ?? '🎮', style: const TextStyle(fontSize: 32)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.title, style: const TextStyle(
                                color: LiveColors.text, fontSize: 15, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${r.hostName} · ${r.viewerCount} مشاهد',
                                style: const TextStyle(color: LiveColors.text2, fontSize: 12)),
                          ],
                        )),
                        const Icon(Icons.play_circle_fill, color: LiveColors.accent, size: 32),
                      ]),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
