import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_chat.dart';
import '../widgets/live_moderation_widgets.dart';
import '../widgets/live_stage.dart';
import '../widgets/live_widgets.dart';

/// شاشة المشرف: إشراف فقط — لا إنهاء بث، لا PK، لا إعدادات المضيف، لا إدارة مقاعد.
class LiveAdminScreen extends ConsumerStatefulWidget {
  const LiveAdminScreen({super.key});
  @override
  ConsumerState<LiveAdminScreen> createState() => _LiveAdminScreenState();
}

class _LiveAdminScreenState extends ConsumerState<LiveAdminScreen> {
  @override
  void dispose() {
    // Role-preview switch unmounts this screen while the session must
    // survive; only clean up when leaving in this screen's own role.
    if (ref.read(liveControllerProvider).role == LiveRole.moderator) {
      ref.read(liveControllerProvider.notifier).leaveRoom();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    void sheet(Widget w) => showModalBottomSheet(context: c,
        isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => w);
    return Scaffold(backgroundColor: LiveTheme.canvas, body: Stack(children: [
      // المشرف لا يدير المقاعد: مقعد فارغ غير تفاعلي (null) بدل معالج ميت.
      Positioned.fill(child: LiveStage(
        onSeatTap: (seat) => sheet(LiveSeatSheet(seat: seat, readOnly: true)),
        onEmptyTap: null)),
      Positioned(top: 0, left: 0, right: 0, child: SafeArea(child: Column(children: [
        const LiveConnectionBanner(),
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [
          const RoleBadge(LiveRole.moderator),
          const SizedBox(width: 8),
          CircleAvatar(radius: 14, backgroundColor: LiveTheme.surfaceRaised,
              child: Text('${s.views}', style: LiveTheme.t(c, 12, FontWeight.w700, LiveTheme.onMedia))),
          const Spacer(),
          IconButton(tooltip: 'مغادرة', onPressed: () => Navigator.maybePop(c),
              icon: const Icon(Icons.close, color: LiveTheme.onMedia)),
        ])),
        const PinnedAnnouncementBanner(),
      ]))),
      Positioned(right: 8, top: 150, child: Column(children: [
        _rail(c, Icons.flag, 'بلاغات ${s.openReports}', () => sheet(const ReportsSheet())),
        _rail(c, Icons.people, 'المستخدمون', () => sheet(const _AdminUsersSheet())),
        _rail(c, Icons.filter_alt, 'كلمات', () => sheet(const BlockedWordsSheet())),
        _rail(c, Icons.push_pin, 'تثبيت', () => sheet(const PinAnnouncementSheet())),
        _rail(c, Icons.history, 'السجل', () => sheet(const ModLogSheet())),
      ])),
      const Positioned(left: 12, right: 76, bottom: 132, height: 190, child: LiveChatList()),
      Positioned(left: 0, right: 0, bottom: 0, child: SafeArea(child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: Text('صلاحيات المشرف لا تشمل إنهاء البث أو بدء التحديات.',
                style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.onMediaSub))),
            Switch(value: s.settings.slowMode, activeThumbColor: LiveTheme.onMedia,
                onChanged: (v) => ctl.setSlowMode(v)),
            Text('بطيء', style: LiveTheme.t(c, 11, FontWeight.w600, LiveTheme.onMedia)),
          ]),
          const LiveComposer(),
        ])))),
    ]));
  }

  Widget _rail(BuildContext c, IconData i, String l, VoidCallback f) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(children: [
      IconButton(tooltip: l, onPressed: f, icon: Icon(i, color: LiveTheme.onMedia, size: 26)),
      Text(l, style: LiveTheme.t(c, 9, FontWeight.w600, LiveTheme.onMedia)),
    ]));
}

class _AdminUsersSheet extends ConsumerWidget {
  const _AdminUsersSheet();
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final s = ref.watch(liveControllerProvider);
    return LiveSheet(title: 'المستخدمون (${s.viewers.length})', child: Column(children: [
      for (final u in s.viewers)
        ListTile(dense: true,
          leading: CircleAvatar(radius: 16, backgroundColor: LiveTheme.chip,
              child: Text(u.name[0],
                  style: LiveTheme.t(c, 12, FontWeight.w700, LiveTheme.sheetInk))),
          title: Text(u.name, style: LiveTheme.t(c, 14, FontWeight.w600, LiveTheme.sheetInk)),
          subtitle: Text(
            s.muted.any((m) => m.id == u.id) ? 'مكتوم'
              : s.blocked.any((b) => b.id == u.id) ? 'محظور'
              : s.moderators.any((m) => m.id == u.id) ? 'مشرف' : 'مشاهد',
            style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.sheetSub)),
          trailing: const Icon(Icons.chevron_left, color: LiveTheme.sheetSub),
          onTap: () { Navigator.pop(c);
            showModalBottomSheet(context: c, isScrollControlled: true,
                backgroundColor: Colors.transparent, builder: (_) => ModUserSheet(u)); }),
    ]));
  }
}
