import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import 'live_widgets.dart';

class LivePermissionGate extends ConsumerWidget {
  final Widget child;
  const LivePermissionGate({super.key, required this.child});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final perm = ref.watch(liveControllerProvider.select((s) => s.perm));
    final ctl = ref.read(liveControllerProvider.notifier);
    if (perm == PermissionState.granted) return child;
    return Container(
      color: LiveTheme.canvas,
      child: Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.videocam_off, size: 48, color: LiveTheme.onMediaSub),
          const SizedBox(height: 12),
          Text(perm == PermissionState.denied ? 'الأذونات مرفوضة' : 'نحتاج الكاميرا والميكروفون',
              style: LiveTheme.t(c, 18, FontWeight.w800, LiveTheme.onMedia)),
          const SizedBox(height: 8),
          Text(perm == PermissionState.denied
              ? 'فعّل الأذونات من إعدادات النظام ثم أعد المحاولة.'
              : 'اسمح بالوصول للكاميرا والميكروفون لبدء البث.',
              textAlign: TextAlign.center,
              style: LiveTheme.t(c, 13, FontWeight.w500, LiveTheme.onMediaSub)),
          const SizedBox(height: 16),
          LiveButton(
              label: perm == PermissionState.denied ? 'إعادة المحاولة' : 'منح الأذونات',
              onTap: ctl.requestPermissions),
          const SizedBox(height: 8),
          TextButton(onPressed: ctl.simulatePermissionDeny,
              child: Text('محاكاة الرفض (معاينة)',
                  style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.onMediaSub))),
        ]),
      )),
    );
  }
}
