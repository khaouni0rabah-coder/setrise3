import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_widgets.dart';

class LiveRoomScreen extends ConsumerStatefulWidget {
  const LiveRoomScreen({super.key});
  @override
  ConsumerState<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends ConsumerState<LiveRoomScreen> {
  final _chat = TextEditingController();
  final _scroll = ScrollController();
  bool _readingOld = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final old = _scroll.hasClients && _scroll.offset > 40;
      if (old != _readingOld) setState(() => _readingOld = old);
    });
  }
  @override
  void dispose() { _chat.dispose(); _scroll.dispose(); super.dispose(); }

  void _sheet(Widget Function(BuildContext, WidgetRef) b) => showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => Consumer(builder: (ctx, r, __) => b(ctx, r)));

  void _openTools() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      final host = s.role != LiveRole.viewer;
      return LiveSheet(title: 'أدوات الغرفه', child: Column(children: [
        Wrap(spacing: 8, children: [
          ToolItem(Icons.share, 'مشاركة', () {}),
          ToolItem(Icons.flip, 'عكس', () => c.setSetting(s.settings.copy(mirror: !s.settings.mirror))),
          ToolItem(Icons.cameraswitch, 'تبديل', () {}),
          ToolItem(Icons.hd, 'HD', () {}),
          ToolItem(Icons.music_note, 'موسيقى', () {}),
          ToolItem(Icons.mic_off, 'تم الحظر', () {}),
        ]),
        const Divider(color: LiveTheme.hair),
        if (host) Wrap(spacing: 8, children: [
          ToolItem(Icons.people, 'المستخدمون', () => _openUsers()),
          ToolItem(Icons.admin_panel_settings, 'إدارة', () => _openUsers()),
          ToolItem(Icons.bar_chart, 'مركز البيانات', () => _openStats()),
          ToolItem(Icons.timer, 'وقت البث', () => _openStats()),
        ]),
      ]));
    });
  }

  void _openUsers() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      final host = s.role == LiveRole.host;
      final mod = s.role != LiveRole.viewer;
      return LiveSheet(title: 'المستخدمون', child: Column(children: [
        for (final u in s.viewers)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(children: [
              CircleAvatar(child: Text(u.name[0])),
              const SizedBox(width: 10),
              Expanded(child: Text(u.name, style: LiveTheme.t(ctx, 14, FontWeight.w600, LiveTheme.sheetInk))),
              if (mod) IconButton(onPressed: () => c.muteUser(u), icon: const Icon(Icons.mic_off, size: 20)),
              if (host) IconButton(onPressed: () => c.assignModerator(u), icon: const Icon(Icons.shield, size: 20)),
              if (mod) IconButton(onPressed: () => c.kickUser(u), icon: const Icon(Icons.logout, size: 20)),
              IconButton(onPressed: () => c.blockUser(u), icon: const Icon(Icons.block, size: 20)),
              IconButton(onPressed: () => c.reportUser(u), icon: const Icon(Icons.flag, size: 20)),
            ])),
      ]));
    });
  }

  void _openGuests() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'إدارة الضيوف', child: Column(children: [
        Padding(padding: const EdgeInsets.all(16),
          child: Text('قائمة الإنتظار (${s.waiting.length})',
              style: LiveTheme.t(ctx, 14, FontWeight.w700, LiveTheme.sheetSub))),
        if (s.waiting.isEmpty)
          Padding(padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Icon(Icons.inbox, size: 48, color: LiveTheme.sheetSub),
              const SizedBox(height: 8),
              Text('لا توجد طلبات — أدعو المشاهدين أو الأصدقاء للانضمام إليك!',
                  textAlign: TextAlign.center, style: LiveTheme.t(ctx, 13, FontWeight.w500, LiveTheme.sheetSub)),
              const SizedBox(height: 12),
              LiveButton(label: 'دعوة', onTap: () {}),
            ]))
        else
          for (final u in s.waiting)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(children: [
                CircleAvatar(child: Text(u.name[0])),
                const SizedBox(width: 10),
                Expanded(child: Text(u.name)),
                LiveButton(label: 'قبول', primary: false, onTap: () => c.acceptWaiting(u)),
                const SizedBox(width: 8),
                LiveButton(label: 'رفض', primary: false, onTap: () => c.rejectWaiting(u)),
              ])),
      ]));
    });
  }

  void _openGifts() {
    final c = ref.read(liveControllerProvider.notifier);
    final repo = ref.read(liveRepoProvider);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'الهدايا — الرصيد ${s.wallet}', child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(spacing: 12, runSpacing: 12, children: repo.gifts().map((g) => InkWell(
          onTap: () {
            final ok = c.sendGift(g);
            if (!ok) {
              ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('الرصيد غير كافٍ')));
            }
          },
          child: Container(width: 84, padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: LiveTheme.chip, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              Icon(g.icon, size: 30, color: LiveTheme.gold),
              const SizedBox(height: 6),
              Text(g.name, style: LiveTheme.t(ctx, 12, FontWeight.w600, LiveTheme.sheetInk)),
              Text('${g.cost}', style: LiveTheme.t(ctx, 11, FontWeight.w500, LiveTheme.sheetSub)),
            ])),
        )).toList()),
      ));
    });
  }

  void _openPk() {
    final c = ref.read(liveControllerProvider.notifier);
    final repo = ref.read(liveRepoProvider);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'تحدي PK', child: Column(children: [
        if (s.pk.active)
          Padding(padding: const EdgeInsets.all(16), child: Column(children: [
            Text('${s.pk.myScore}  مقابل  ${s.pk.opScore}',
                style: LiveTheme.t(ctx, 24, FontWeight.w800, LiveTheme.sheetInk)),
            Text('المتبقي ${s.pk.remainSec ~/ 60}:${(s.pk.remainSec % 60).toString().padLeft(2, '0')}',
                style: LiveTheme.t(ctx, 14, FontWeight.w600, LiveTheme.sheetSub)),
            const SizedBox(height: 12),
            LiveButton(label: 'إنهاء التحدي', primary: false, onTap: c.endPk),
          ]))
        else
          for (final op in repo.suggestedOpponents())
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(children: [
                CircleAvatar(child: Text(op.name[0])),
                const SizedBox(width: 10),
                Expanded(child: Text(op.name)),
                LiveButton(label: 'PK', onTap: () { c.startPk(PkMode.oneVOne, op, 5); Navigator.pop(ctx); }),
              ])),
      ]));
    });
  }

  void _openStats() {
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      final m = s.elapsed ~/ 60, sec = s.elapsed % 60;
      return LiveSheet(title: 'بيانات البث المباشر', child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Text('${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}',
              style: LiveTheme.t(ctx, 32, FontWeight.w800, LiveTheme.sheetInk)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _stat(ctx, '${s.views}', 'المشاهدات'),
            _stat(ctx, '${s.giftsRecv}', 'الهدايا'),
            _stat(ctx, '${s.newFollowers}', 'متابعون جدد'),
          ]),
        ]),
      ));
    });
  }
  Widget _stat(BuildContext c, String v, String l) => Column(children: [
    Text(v, style: LiveTheme.t(c, 22, FontWeight.w800, LiveTheme.sheetInk)),
    Text(l, style: LiveTheme.t(c, 12, FontWeight.w500, LiveTheme.sheetSub)),
  ]);

  void _send() {
    final t = _chat.text.trim();
    if (t.isEmpty) return;
    final ok = ref.read(liveControllerProvider.notifier).sendChat(t);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أنت مكتوم أو محظور')));
    }
    _chat.clear();
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    final host = s.role == LiveRole.host;
    final mod = s.role != LiveRole.viewer;
    if (s.ended) {
      return Scaffold(body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.stop_circle, size: 64, color: LiveTheme.sheetSub),
        const SizedBox(height: 12),
        Text('انتهى البث', style: LiveTheme.t(c, 20, FontWeight.w800, LiveTheme.sheetInk)),
        const SizedBox(height: 16),
        LiveButton(label: 'عودة', onTap: () => Navigator.pop(c)),
      ])));
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        // المسرح
        Positioned.fill(child: Container(
          decoration: BoxDecoration(gradient: s.mode == LiveMode.audio || s.mode == LiveMode.multiGuest
              ? LiveTheme.purple : LiveTheme.teal))),
        // شبكة المقاعد للأوضاع الصوتية/المتعددة
        if (s.mode == LiveMode.audio || s.mode == LiveMode.multiGuest)
          Positioned(top: 120, left: 16, right: 16,
            child: Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center,
              children: [
                const CircleAvatar(radius: 32, backgroundColor: LiveTheme.ctaA,
                    child: Icon(Icons.person, color: Colors.white)),
                for (final seat in s.seats)
                  SeatBubble(seat, showEmpty: s.settings.showEmptySeats,
                      onTap: () { if (mod) _openGuests(); }),
              ])),
        // الشريط العلوي
        Positioned(top: 0, left: 0, right: 0, child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            IconButton(onPressed: () { host ? ctl.endLive() : Navigator.pop(c); },
                icon: const Icon(Icons.close, color: Colors.white)),
            CircleAvatar(radius: 14, backgroundColor: Colors.white24,
                child: Text('${s.views}', style: const TextStyle(color: Colors.white, fontSize: 12))),
            const Spacer(),
            if (s.pk.active)
              Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: LiveTheme.danger, borderRadius: BorderRadius.circular(999)),
                child: Text('PK ${s.pk.myScore}:${s.pk.opScore}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
            const SizedBox(width: 8),
            IconButton(onPressed: _openTools, icon: const Icon(Icons.more_horiz, color: Colors.white)),
          ]),
        ))),
        // الدردشة
        Positioned(left: 12, right: 80, bottom: 70, height: 220,
          child: Stack(children: [
            ListView.builder(controller: _scroll, reverse: true,
              itemCount: s.chat.length,
              itemBuilder: (_, i) {
                final e = s.chat[s.chat.length - 1 - i];
                return Padding(padding: const EdgeInsets.symmetric(vertical: 3),
                  child: RichText(text: TextSpan(children: [
                    TextSpan(text: '${e.name}: ', style: const TextStyle(color: LiveTheme.ctaA, fontWeight: FontWeight.w700, fontSize: 13)),
                    TextSpan(text: e.text, style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ])));
              }),
            if (_readingOld)
              Positioned(top: 0, right: 0, child: InkWell(
                onTap: () => _scroll.jumpTo(0),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: LiveTheme.ctaA, borderRadius: BorderRadius.circular(999)),
                  child: const Text('رسائل جديدة', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)))),
          ])),
        // شريط التحكم السفلي
        Positioned(left: 0, right: 0, bottom: 0, child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(child: TextField(controller: _chat, onSubmitted: (_) => _send(),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(hintText: 'قل شيئاً...', hintStyle: const TextStyle(color: Colors.white54),
                filled: true, fillColor: Colors.white12,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: BorderSide.none)))),
            const SizedBox(width: 8),
            IconButton(onPressed: _openGifts, icon: const Icon(Icons.card_giftcard, color: LiveTheme.gold)),
            if (mod) IconButton(onPressed: _openGuests, icon: const Icon(Icons.people, color: Colors.white)),
            if (host) IconButton(onPressed: _openPk, icon: const Icon(Icons.bolt, color: LiveTheme.ctaA)),
            if (!host) IconButton(onPressed: ctl.followHost, icon: const Icon(Icons.person_add, color: Colors.white)),
            if (!host) IconButton(onPressed: ctl.requestJoin, icon: const Icon(Icons.pan_tool, color: Colors.white)),
            IconButton(onPressed: _send, icon: const Icon(Icons.send, color: Colors.white)),
          ]),
        ))),
      ]),
    );
  }
}
