import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../theme/live_theme.dart';
import '../widgets/live_widgets.dart';

class LiveEndScreen extends ConsumerWidget {
  const LiveEndScreen({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final s = ref.watch(liveControllerProvider);
    final m = s.elapsed ~/ 60, sec = s.elapsed % 60;
    return Scaffold(
      backgroundColor: LiveTheme.canvas,
      body: SafeArea(child: Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.stop_circle, size: 64, color: LiveTheme.onMediaSub),
          const SizedBox(height: 12),
          Text('انتهى البث', style: LiveTheme.t(c, 22, FontWeight.w800, LiveTheme.onMedia)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _stat(c, '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}', 'المدة'),
            _stat(c, '${s.views}', 'المشاهدات'),
            _stat(c, '${s.giftsRecv}', 'الهدايا'),
            _stat(c, '${s.newFollowers}', 'متابعون جدد'),
          ]),
          const SizedBox(height: 8),
          Text('ملخص من counters المحلية فقط؛ لا تحليلات مختلقة.',
              style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.onMediaSub)),
          const SizedBox(height: 20),
          LiveButton(label: 'عودة', onTap: () => Navigator.pop(c)),
        ]),
      ))),
    );
  }

  Widget _stat(BuildContext c, String v, String l) => Column(children: [
    Text(v, style: LiveTheme.t(c, 20, FontWeight.w800, LiveTheme.onMedia)),
    Text(l, style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.onMediaSub)),
  ]);
}
