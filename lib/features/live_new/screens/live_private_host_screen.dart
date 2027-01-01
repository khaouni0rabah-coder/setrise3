import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_access_controller.dart';
import '../controllers/live_controller.dart';
import '../models/live_access_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_chat.dart';
import '../widgets/live_widgets.dart';
import 'live_end_screen.dart';

class LivePrivateHostScreen extends ConsumerWidget {
  const LivePrivateHostScreen({super.key});

  static final ThemeData _light = ThemeData(brightness: Brightness.light, useMaterial3: true);

  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final a = ref.watch(liveAccessProvider);
    final live = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveAccessProvider.notifier);
    if (live.ended) return const LiveEndScreen();
    final pending = a.requests.where((r) => r.status == AccessRequestStatus.pending).toList();

    return Scaffold(backgroundColor: LiveTheme.canvas, body: SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: Row(children: [
        const Icon(Icons.lock, size: 16, color: LiveTheme.onMedia),
        const SizedBox(width: 6),
        Expanded(child: Text(a.title.isEmpty ? 'بث خاص' : a.title,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: LiveTheme.t(c, 16, FontWeight.w800, LiveTheme.onMedia))),
        Text('${a.grants.length}/${a.capacity}',
            style: LiveTheme.t(c, 13, FontWeight.w700, LiveTheme.onMedia)),
        IconButton(tooltip: 'إنهاء',
            onPressed: () => ref.read(liveControllerProvider.notifier).endLive(),
            icon: const Icon(Icons.close, color: LiveTheme.onMedia)),
      ])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [
        _chip(c, accessModeLabel(a.mode)),
        const SizedBox(width: 8),
        if (a.mode == LiveAccessMode.ticket) _chip(c, 'إيراد ${a.revenue}'),
        const SizedBox(width: 8),
        _chip(c, 'طلبات ${pending.length}'),
      ])),
      const SizedBox(height: 8),
      const Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: LiveChatList())),
      if (pending.isNotEmpty)
        Theme(data: _light, child: Container(
          constraints: const BoxConstraints(maxHeight: 190),
          color: LiveTheme.sheet,
          child: ListView(children: [
            Padding(padding: const EdgeInsets.all(12),
              child: Text('غرفة الانتظار', style: LiveTheme.t(c, 13, FontWeight.w800, LiveTheme.sheetInk))),
            for (final r in pending)
              Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(children: [
                  Expanded(child: Text(r.user.name,
                      style: LiveTheme.t(c, 14, FontWeight.w600, LiveTheme.sheetInk))),
                  LiveButton(label: 'قبول', primary: false,
                      onTap: a.isFull ? null : () => ctl.approve(r.id)),
                  const SizedBox(width: 6),
                  LiveButton(label: 'رفض', primary: false, onTap: () => ctl.deny(r.id)),
                ])),
          ]))),
      Theme(data: _light, child: Container(color: LiveTheme.sheet,
        child: ExpansionTile(
          iconColor: LiveTheme.sheetInk, collapsedIconColor: LiveTheme.sheetInk,
          title: Text('الوصول (${a.grants.length})',
              style: LiveTheme.t(c, 14, FontWeight.w700, LiveTheme.sheetInk)),
          children: [
            for (final g in a.grants)
              ListTile(dense: true,
                title: Text(g.name, style: LiveTheme.t(c, 14, FontWeight.w600, LiveTheme.sheetInk)),
                subtitle: Text(switch (g.source) {
                  GrantSource.ticket => 'تذكرة ${g.paid}',
                  GrantSource.invite => 'دعوة',
                  GrantSource.approval => 'موافقة',
                }, style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.sheetSub)),
                trailing: IconButton(tooltip: 'إلغاء الوصول',
                    onPressed: () => ctl.revoke(g.userId),
                    icon: const Icon(Icons.person_remove, color: LiveTheme.danger))),
          ]))),
      const Padding(padding: EdgeInsets.all(12), child: LiveComposer()),
    ])));
  }

  Widget _chip(BuildContext c, String t) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: LiveTheme.surfaceRaised,
      borderRadius: BorderRadius.circular(8), border: Border.all(color: LiveTheme.outline)),
    child: Text(t, style: LiveTheme.t(c, 11, FontWeight.w700, LiveTheme.onMedia)));
}
