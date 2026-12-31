import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_widgets.dart';

/// شاشة صاحب البث: تحكم بالبث + إدارة الضيوف/المشرفين + PK + إحصاءات.
class LiveHostScreen extends ConsumerStatefulWidget {
  const LiveHostScreen({super.key});
  @override
  ConsumerState<LiveHostScreen> createState() => _LiveHostScreenState();
}

class _LiveHostScreenState extends ConsumerState<LiveHostScreen> {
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
            child: Text('لا توجد طلبات انضمام بعد.',
                style: LiveTheme.t(ctx, 13, FontWeight.w500, LiveTheme.sheetSub)))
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
        const Divider(color: LiveTheme.hair),
        Padding(padding: const EdgeInsets.all(16),
          child: Text('المقاعد', style: LiveTheme.t(ctx, 14, FontWeight.w700, LiveTheme.sheetSub))),
        for (final seat in s.seats)
          if (seat.user != null)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(children: [
                CircleAvatar(child: Text(seat.user!.name[0])),
                const SizedBox(width: 10),
                Expanded(child: Text('${seat.user!.name} — مقعد ${seat.index}')),
                IconButton(onPressed: () => c.toggleSeatMute(seat.index),
                    icon: Icon(seat.status == SeatStatus.muted ? Icons.mic_off : Icons.mic, size: 20)),
                IconButton(onPressed: () => c.removeSeat(seat.index),
                    icon: const Icon(Icons.person_remove, size: 20)),
              ])),
      ]));
    });
  }

  void _openUsers() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'المستخدمون والإشراف', child: Column(children: [
        for (final u in s.viewers)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(children: [
              CircleAvatar(child: Text(u.name[0])),
              const SizedBox(width: 10),
              Expanded(child: Text(u.name,
                  style: LiveTheme.t(ctx, 14, FontWeight.w600, LiveTheme.sheetInk))),
              IconButton(tooltip: 'كتم', onPressed: () => c.muteUser(u),
                  icon: const Icon(Icons.mic_off, size: 20)),
              IconButton(tooltip: 'مشرف', onPressed: () => c.assignModerator(u),
                  icon: const Icon(Icons.shield, size: 20)),
              IconButton(tooltip: 'طرد', onPressed: () => c.kickUser(u),
                  icon: const Icon(Icons.logout, size: 20)),
              IconButton(tooltip: 'حظر', onPressed: () => c.blockUser(u),
                  icon: const Icon(Icons.block, size: 20)),
            ])),
      ]));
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
                LiveButton(label: 'PK',
                    onTap: () { c.startPk(PkMode.oneVOne, op, 5); Navigator.pop(ctx); }),
              ])),
      ]));
    });
  }

  void _openStats() {
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      final m = s.elapsed ~/ 60, sec = s.elapsed % 60;
      return LiveSheet(title: 'بيانات البث', child: Padding(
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

  void _openSettings() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'إعدادات البث', child: Column(children: [
        SheetRow('عكس', toggle: s.settings.mirror,
            onToggle: (v) => c.setSetting(s.settings.copy(mirror: v))),
        SheetRow('تبديل الكاميرا', toggle: s.settings.flip,
            onToggle: (v) => c.setSetting(s.settings.copy(flip: v))),
        SheetRow('ضوء الإضاءة', value: s.settings.fillLight ? 'تشغيل' : 'ايقاف',
            onTap: () => c.setSetting(s.settings.copy(fillLight: !s.settings.fillLight))),
        SheetRow('وضع بطيء للدردشة', toggle: s.settings.slowMode,
            onToggle: (v) => c.setSetting(s.settings.copy(slowMode: v))),
        const Divider(color: LiveTheme.hair),
        SheetRow('معاينة كمشاهد (محلي)', onTap: () {
          c.switchRolePreview(LiveRole.viewer); Navigator.pop(ctx);
        }),
      ]));
    });
  }

  void _confirmEnd() {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('إنهاء البث؟'),
      content: const Text('سيتم إنهاء البث الحالي.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
        TextButton(onPressed: () {
          Navigator.pop(ctx);
          ref.read(liveControllerProvider.notifier).endLive();
        }, child: const Text('إنهاء')),
      ],
    ));
  }

  void _send() {
    final t = _chat.text.trim();
    if (t.isEmpty) return;
    ref.read(liveControllerProvider.notifier).sendChat(t);
    _chat.clear();
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    if (s.ended) {
      return Scaffold(body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.stop_circle, size: 64, color: LiveTheme.sheetSub),
        const SizedBox(height: 12),
        Text('انتهى البث', style: LiveTheme.t(c, 20, FontWeight.w800, LiveTheme.sheetInk)),
        const SizedBox(height: 16),
        LiveButton(label: 'عودة', onTap: () => Navigator.pop(c)),
      ])));
    }
    final m = s.elapsed ~/ 60, sec = s.elapsed % 60;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(child: Container(
          decoration: BoxDecoration(gradient: s.mode == LiveMode.audio || s.mode == LiveMode.multiGuest
              ? LiveTheme.purple : LiveTheme.teal))),
        if (s.mode == LiveMode.audio || s.mode == LiveMode.multiGuest)
          Positioned(top: 120, left: 16, right: 16,
            child: Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
              const CircleAvatar(radius: 32, backgroundColor: LiveTheme.ctaA,
                  child: Icon(Icons.person, color: Colors.white)),
              for (final seat in s.seats)
                SeatBubble(seat, showEmpty: s.settings.showEmptySeats, onTap: _openGuests),
            ])),
        Positioned(top: 0, left: 0, right: 0, child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: LiveTheme.danger, borderRadius: BorderRadius.circular(999)),
              child: const Text('مباشر', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12))),
            const SizedBox(width: 8),
            CircleAvatar(radius: 14, backgroundColor: Colors.white24,
                child: Text('${s.views}', style: const TextStyle(color: Colors.white, fontSize: 12))),
            const SizedBox(width: 8),
            Text('${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}',
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const Spacer(),
            if (s.pk.active)
              Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: LiveTheme.danger, borderRadius: BorderRadius.circular(999)),
                child: Text('PK ${s.pk.myScore}:${s.pk.opScore}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
            IconButton(onPressed: _openSettings, icon: const Icon(Icons.settings, color: Colors.white)),
            IconButton(onPressed: _confirmEnd, icon: const Icon(Icons.close, color: Colors.white)),
          ]),
        ))),
        Positioned(right: 8, top: 120, child: Column(children: [
          _rail(Icons.people, 'الضيوف', _openGuests),
          _rail(Icons.shield, 'المشرفون', _openUsers),
          _rail(Icons.bolt, 'PK', _openPk),
          _rail(Icons.bar_chart, 'إحصاءات', _openStats),
        ])),
        Positioned(left: 12, right: 70, bottom: 130, height: 200,
          child: Stack(children: [
            ListView.builder(controller: _scroll, reverse: true, itemCount: s.chat.length,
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
        Positioned(left: 0, right: 0, bottom: 0, child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _ctrl(s.hostMicOn ? Icons.mic : Icons.mic_off, s.hostMicOn ? 'الميكروفون' : 'مكتوم', ctl.toggleHostMic, active: s.hostMicOn),
              _ctrl(s.hostCamOn ? Icons.videocam : Icons.videocam_off, s.hostCamOn ? 'الكاميرا' : 'مغلقة', ctl.toggleHostCam, active: s.hostCamOn),
              _ctrl(Icons.cameraswitch, 'قلب', () {}),
              _ctrl(Icons.card_giftcard, 'الهدايا', _openGifts),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: _chat, onSubmitted: (_) => _send(),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(hintText: 'قل شيئاً للمشاهدين...', hintStyle: const TextStyle(color: Colors.white54),
                  filled: true, fillColor: Colors.white12,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: BorderSide.none)))),
              const SizedBox(width: 8),
              IconButton(onPressed: _send, icon: const Icon(Icons.send, color: Colors.white)),
            ]),
          ]),
        ))),
      ]),
    );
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
            if (!c.sendGift(g)) {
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

  Widget _rail(IconData i, String label, VoidCallback f) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(children: [
      IconButton(onPressed: f, icon: Icon(i, color: Colors.white, size: 26)),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
    ]));
  Widget _ctrl(IconData i, String label, VoidCallback f, {bool active = true}) => Column(children: [
    IconButton(onPressed: f,
      icon: Icon(i, color: active ? Colors.white : LiveTheme.danger, size: 26)),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
  ]);
}
