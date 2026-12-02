import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_live_rooms.dart';
import 'live_room_screen.dart';

class MapDiscoveryScreen extends StatelessWidget {
  const MapDiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rooms = mockLiveRooms.where((r) => r.isLive && r.lat != null && r.lng != null).toList();
    return Scaffold(
      backgroundColor: LiveColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: rooms.isEmpty
                  ? const Center(child: Text('لا توجد بثوث قريبة الآن',
                      style: TextStyle(color: LiveColors.text2)))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: rooms.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final r = rooms[i];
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
                              const Icon(Icons.location_on, color: LiveColors.accent, size: 28),
                              const SizedBox(width: 12),
                              Expanded(child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.title, style: const TextStyle(
                                      color: LiveColors.text, fontSize: 15, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text('${r.hostName} · ${r.lat!.toStringAsFixed(4)}, ${r.lng!.toStringAsFixed(4)}',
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
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back, color: LiveColors.text)),
      const SizedBox(width: 12),
      const Text('بثوث قريبة', style: TextStyle(color: LiveColors.text, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
