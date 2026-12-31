import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import 'live_host_screen.dart';
import 'live_viewer_screen.dart';

/// موزّع الدخول: يوجّه إلى شاشة صاحب البث أو المشاهد حسب الدور الحالي.
class LiveRoomScreen extends ConsumerWidget {
  const LiveRoomScreen({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final role = ref.watch(liveControllerProvider.select((s) => s.role));
    return role == LiveRole.viewer ? const LiveViewerScreen(hostName: 'المضيف', title: '', viewers: 0)
        : const LiveHostScreen();
  }
}
