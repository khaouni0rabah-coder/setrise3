import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_chat.dart';
import '../widgets/live_gifts.dart';
import '../widgets/live_moderation_widgets.dart';
import '../widgets/live_stage.dart';
import '../widgets/live_widgets.dart';
import 'live_end_screen.dart';

class LiveHostScreen extends ConsumerStatefulWidget {
  const LiveHostScreen({super.key});
  @override
  ConsumerState<LiveHostScreen> createState() => _LiveHostScreenState();
}

class _LiveHostScreenState extends ConsumerState<LiveHostScreen> {
  void _sheet(Widget w) => showModalBottomSheet(context: context,
      isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => w);

  void _openGuests() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet(Consumer(builder: (ctx, r, __) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'إدارة الضيوف', child: Column(children: [
        Padding(padding: const EdgeInsets.all(16),
          child: Text('قائمة الإنتظار (${s.waiting.length})',
              style: LiveTheme.t(ctx, 14, FontWeight.w700, LiveTheme.sheetSub))),
        if (s.waiting.isEmpty)
          Padding(padding: const EdgeInsets.all(24),
            child: Text('لا توجد طلبات انضمام بعد.',
                style: LiveTheme.t(ctx, 13, FontWeight.w500, LiveTheme.sheetSub)))
        else
          for (final u in s.waiting)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(children: [
                CircleAvatar(child: Text(u.name[0])),
                const SizedBox(width: 10), Expanded(child: Text(u.name)),
                LiveButton(label: 'قبول', primary: false, onTap: () => c.acceptWaiting(u)),
                const SizedBox(width: 6),
                LiveButton(label: 'رفض', primary: false, onTap: () => c.rejectWaiting(u)),
              ])),
      ]));
    }));
  }

  void _openUsers() => _sheet(Consumer(builder: (ctx, r, __) {
    final s = r.watch(liveControllerProvider);
    return LiveSheet(title: 'المستخدمون (${s.viewers.length})', child: Column(children: [
      for (final u in s.viewers)
        ListTile(dense: true,
          leading: CircleAvatar(radius: 16, backgroundColor: LiveTheme.chip,
              child: Text(u.name[0])),
          title: Text(u.name, style: LiveTheme.t(ctx, 14, FontWeight.w600, LiveTheme.sheetInk)),
          subtitle: Text(s.moderators.any((m) => m.id == u.id) ? 'مشرف' : 'مشاهد',
              style: LiveTheme.t(ctx, 11, FontWeight.w500, LiveTheme.sheetSub)),
          onTap: () { Navigator.pop(ctx); _sheet(ModUserSheet(u)); }),
    ]));
  }));

  void _openPk() {
    final c = ref.read(liveControllerProvider.notifier);
    final repo = ref.read(liveRepoProvider);
    _sheet(Consumer(builder: (ctx, r, __) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'تحدي PK', child: Column(children: [
        if (s.pk.active)
          Padding(padding: const EdgeInsets.all(16), child: Column(children: [
            Text('${s.pk.myScore} مقابل ${s.pk.opScore}',
                style: LiveTheme.t(ctx, 24, FontWeight.w800, LiveTheme.sheetInk)),
            const SizedBox(height: 12),
            LiveButton(label: 'إنهاء التحدي', primary: false, onTap: c.endPk),
          ]))
        else
          for (final op in repo.suggestedOpponents())
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(children: [
                CircleAvatar(child: Text(op.name[0])),
                const SizedBox(width: 10), Expanded(child: Text(op.name)),
                LiveButton(label: 'PK',
                    onTap: () { c.startPk(PkMode.oneVOne, op, 5); Navigator.pop(ctx); }),
              ])),
      ]));
    }));
  }

  void _openStats() => _sheet(Consumer(builder: (ctx, r, __) {
    final s = r.watch(liveControllerProvider);
    final m = s.elapsed ~/ 60, sec = s.elapsed % 60;
    return LiveSheet(title: 'بيانات البث', child: Padding(padding: const EdgeInsets.all(20),
      child: Column(children: [
        Text('${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}',
            style: LiveTheme.t(ctx, 32, FontWeight.w800, LiveTheme.sheetInk)),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _stat(ctx, '${s.views}', 'المشاهدات'),
          _stat(ctx, '${s.giftsRecv}', 'الهدايا'),
          _stat(ctx, '${s.newFollowers}', 'متابعون جدد'),
          _stat(ctx, '${s.modLog.length}', 'إجراءات'),
        ]),
      ])));
  }));
  Widget _stat(BuildContext c, String v, String l) => Column(children: [
    Text(v, style: LiveTheme.t(c, 22, FontWeight.w800, LiveTheme.sheetInk)),
    Text(l, style: LiveTheme.t(c, 12, FontWeight.w500, LiveTheme.sheetSub))]);

  void _openLayout() => _sheet(Consumer(builder: (ctx, r, __) {
    final s = r.watch(liveControllerProvider);
    final c = r.read(liveControllerProvider.notifier);
    return LiveSheet(title: 'تخطيط المسرح', child: Padding(padding: const EdgeInsets.all(16),
      child: SizedBox(height: 120, child: ListView.separated(
        scrollDirection: Axis.horizontal, itemCount: kLayouts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => InkWell(onTap: () => c.setLayout(i),
          child: Container(width: 96,
            decoration: BoxDecoration(color: LiveTheme.chip, borderRadius: BorderRadius.circular(12),
              border: Border.all(width: 2,
                  color: s.layoutIndex == i ? LiveTheme.sheetInk : Colors.transparent)),
            child: Center(child: Text(kLayouts[i], textAlign: TextAlign.center,
                style: LiveTheme.t(ctx, 10, FontWeight.w600, LiveTheme.sheetInk))))),
      ))));
  }));

  void _openSettings() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet(Consumer(builder: (ctx, r, __) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'إعدادات البث', child: Column(children: [
        SheetRow('عكس', toggle: s.settings.mirror,
            onToggle: (v) => c.setSetting(s.settings.copy(mirror: v))),
        SheetRow('تبديل الكاميرا', toggle: s.settings.flip, onToggle: (_) => c.flipCamera()),
        SheetRow('ضوء الإضاءة', value: s.settings.fillLight ? 'تشغيل' : 'ايقاف',
            onTap: c.toggleFillLight),
        SheetRow('وضع بطيء للدردشة', toggle: s.settings.slowMode, onToggle: c.setSlowMode),
        SheetRow('عرض الأماكن المتاحة', toggle: s.settings.showEmptySeats,
            onToggle: (v) => c.setSetting(s.settings.copy(showEmptySeats: v))),
        const Divider(color: LiveTheme.hair),
        SheetRow('تخطيط المسرح', onTap: () { Navigator.pop(ctx); _openLayout(); }),
        SheetRow('الكلمات المحظورة (${s.blockedWords.length})',
            onTap: () { Navigator.pop(ctx); _sheet(const BlockedWordsSheet()); }),
        SheetRow('سجل الإجراءات (${s.modLog.length})',
            onTap: () { Navigator.pop(ctx); _sheet(const ModLogSheet()); }),
        const Divider(color: LiveTheme.hair),
        SheetRow('معاينة كمشاهد (محلي)', onTap: () {
          c.switchRolePreview(LiveRole.viewer); Navigator.pop(ctx); }),
        SheetRow('معاينة كمشرف إداري (محلي)', onTap: () {
          c.switchRolePreview(LiveRole.moderator); Navigator.pop(ctx); }),
      ]));
    }));
  }

  Future<void> _share() async {
    await Clipboard.setData(const ClipboardData(text: 'https://setrise.app/live'));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم نسخ رابط البث')));
  }

  void _confirmEnd() => showDialog(context: context, builder: (ctx) => AlertDialog(
    title: const Text('إنهاء البث؟'), content: const Text('سيتم إنهاء البث الحالي.'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
      TextButton(onPressed: () { Navigator.pop(ctx);
        ref.read(liveControllerProvider.notifier).endLive(); }, child: const Text('إنهاء')),
    ]));

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    if (s.ended) return const LiveEndScreen();
    final m = s.elapsed ~/ 60, sec = s.elapsed % 60;
    return Scaffold(backgroundColor: Colors.black, body: Stack(children: [
      Positioned.fill(child: LiveStage(
        onSeatTap: (seat) => _sheet(LiveSeatSheet(seat: seat)),
        onEmptyTap: () => _sheet(const LiveSeatSheet()))),
      const LiveGiftQueueOverlay(),
      Positioned(top: 0, left: 0, right: 0, child: SafeArea(child: Column(children: [
        const LiveConnectionBanner(),
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: LiveTheme.danger, borderRadius: BorderRadius.circular(999)),
            child: const Text('مباشر', style: TextStyle(color: Colors.white,
                fontWeight: FontWeight.w700, fontSize: 12))),
          const SizedBox(width: 8),
          CircleAvatar(radius: 14, backgroundColor: Colors.white24,
              child: Text('${s.views}', style: const TextStyle(color: Colors.white, fontSize: 12))),
          const SizedBox(width: 8),
          Text('${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const Spacer(),
          IconButton(tooltip: 'إعدادات', onPressed: _openSettings,
              icon: const Icon(Icons.settings, color: Colors.white)),
          IconButton(tooltip: 'إنهاء', onPressed: _confirmEnd,
              icon: const Icon(Icons.close, color: Colors.white)),
        ])),
        const PinnedAnnouncementBanner(),
      ]))),
      Positioned(right: 8, top: 160, child: Column(children: [
        _rail(Icons.people, 'الضيوف', _openGuests),
        _rail(Icons.shield, 'المستخدمون', _openUsers),
        _rail(Icons.flag, 'بلاغات ${s.openReports}', () => _sheet(const ReportsSheet())),
        _rail(Icons.bolt, 'PK', _openPk),
        _rail(Icons.bar_chart, 'إحصاءات', _openStats),
        _rail(Icons.push_pin, 'تثبيت', () => _sheet(const PinAnnouncementSheet())),
        _rail(Icons.dashboard, 'تخطيط', _openLayout),
      ])),
      const Positioned(left: 12, right: 76, bottom: 132, height: 180, child: LiveChatList()),
      Positioned(left: 0, right: 0, bottom: 0, child: SafeArea(child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _ctrl(s.hostMicOn ? Icons.mic : Icons.mic_off,
                s.hostMicOn ? 'الميكروفون' : 'مكتوم', ctl.toggleHostMic, active: s.hostMicOn),
            _ctrl(s.hostCamOn ? Icons.videocam : Icons.videocam_off,
                s.hostCamOn ? 'الكاميرا' : 'مغلقة', ctl.toggleHostCam, active: s.hostCamOn),
            _ctrl(Icons.cameraswitch, 'قلب', ctl.flipCamera),
            _ctrl(Icons.share, 'مشاركة', _share),
            _ctrl(Icons.card_giftcard, 'الهدايا', () => _sheet(const LiveGiftSheet())),
          ]),
          const SizedBox(height: 8),
          const LiveComposer(),
        ])))),
    ]));
  }

  Widget _rail(IconData i, String l, VoidCallback f) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(children: [
      IconButton(tooltip: l, onPressed: f, icon: Icon(i, color: Colors.white, size: 25)),
      Text(l, style: const TextStyle(color: Colors.white70, fontSize: 9)),
    ]));
  Widget _ctrl(IconData i, String l, VoidCallback f, {bool active = true}) => Column(children: [
    IconButton(tooltip: l, onPressed: f,
        icon: Icon(i, color: active ? Colors.white : LiveTheme.danger, size: 25)),
    Text(l, style: const TextStyle(color: Colors.white70, fontSize: 10))]);
}
