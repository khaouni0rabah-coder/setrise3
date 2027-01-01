import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_access_controller.dart';
import '../models/live_access_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_access_widgets.dart';
import 'live_private_gate_screen.dart';
import 'live_private_setup_screen.dart';

class LivePrivateDirectoryScreen extends ConsumerWidget {
  const LivePrivateDirectoryScreen({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final rooms = ref.read(liveAccessRepoProvider).rooms();
    return Scaffold(
      backgroundColor: LiveTheme.canvas,
      appBar: AppBar(
        backgroundColor: LiveTheme.canvas, elevation: 0,
        foregroundColor: LiveTheme.onMedia,
        title: Text('البث الخاص', style: LiveTheme.t(c, 17, FontWeight.w800, LiveTheme.onMedia)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: LiveTheme.actionPrimary,
        foregroundColor: LiveTheme.onActionPrimary,
        onPressed: () => Navigator.push(c,
            MaterialPageRoute(builder: (_) => const LivePrivateSetupScreen())),
        icon: const Icon(Icons.lock), label: const Text('ابدأ بثاً خاصاً'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: rooms.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final r = rooms[i];
          return InkWell(
            onTap: () => Navigator.push(c, MaterialPageRoute(
                builder: (_) => LivePrivateGateScreen(room: r))),
            borderRadius: BorderRadius.circular(LiveTheme.rCard),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: LiveTheme.surface,
                borderRadius: BorderRadius.circular(LiveTheme.rCard),
                border: Border.all(color: LiveTheme.outline),
              ),
              child: Row(children: [
                Icon(r.kind == PrivateRoomKind.audio ? Icons.graphic_eq : Icons.videocam,
                    color: LiveTheme.onMedia),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: LiveTheme.t(c, 14, FontWeight.w700, LiveTheme.onMedia)),
                  const SizedBox(height: 4),
                  Text(r.hostName, style: LiveTheme.t(c, 12, FontWeight.w500, LiveTheme.onMediaSub)),
                ])),
                const SizedBox(width: 8),
                AccessBadge(r.mode, price: r.price),
              ]),
            ),
          );
        },
      ),
    );
  }
}
