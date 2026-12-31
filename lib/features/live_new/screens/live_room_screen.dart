import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import 'live_admin_screen.dart';
import 'live_host_screen.dart';
import 'live_viewer_screen.dart';

class LiveRoomScreen extends ConsumerWidget {
  const LiveRoomScreen({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final s = ref.watch(liveControllerProvider);
    return switch (s.role) {
      LiveRole.host => const LiveHostScreen(),
      LiveRole.moderator => const LiveAdminScreen(),
      LiveRole.viewer => LiveViewerScreen(
          hostName: s.title.isEmpty ? 'المضيف' : s.title,
          title: s.title, viewers: s.views, mode: s.mode),
    };
  }
}
