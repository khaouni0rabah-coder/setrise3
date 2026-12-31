import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_widgets.dart';

/// شاشة المشاهد: متابعة + دردشة + هدايا + تفاعلات + طلب انضمام + بلاغ/حظر + مغادرة.
/// لا أدوات بث/إدارة — هذه لصاحب البث فقط.
class LiveViewerScreen extends ConsumerStatefulWidget {
  final String hostName, title;
  final int viewers;
  final LiveMode mode;
  const LiveViewerScreen({super.key, required this.hostName, required this.title,
      required this.viewers, this.mode = LiveMode.camera});
  @override
  ConsumerState<LiveViewerScreen> createState() => _LiveViewerScreenState();
}

class _LiveViewerScreenState extends ConsumerState<LiveViewerScreen> {
  final _chat = TextEditingController();
  final _scroll = ScrollController();
  bool _readingOld = false;
  String? _reaction;
  Timer? _reactionTimer;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final old = _scroll.hasClients && _scroll.offset > 40;
      if (old != _readingOld) setState(() => _readingOld = old);
    });
  }
  @override
  void dispose() { _chat.dispose(); _scroll.dispose(); _reactionTimer?.cancel(); super.dispose(); }

  void _sheet(Widget Function(BuildContext, WidgetRef) b) => showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => Consumer(builder: (ctx, r, __) => b(ctx, r)));

  void _react(String emoji) {
    ref.read(liveControllerProvider.notifier).sendReaction(emoji);
    setState(() => _reaction = emoji);
    _reactionTimer?.cancel();
    _reactionTimer = Timer(const Duration(milliseconds: 1200),
        () { if (mounted) setState(() => _reaction = null); });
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

  void _openReport() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) => LiveSheet(title: 'الإبلاغ والحظر', child: Column(children: [
      SheetRow('الإبلاغ عن الغرفة', onTap: () {
        c.reportUser(const LiveUser('host', 'المضيف', 210)); Navigator.pop(ctx);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل البلاغ (محلي)')));
      }),
      SheetRow('حظر المضيف', onTap: () {
        c.blockUser(const LiveUser('host', 'المضيف', 210)); Navigator.pop(ctx);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الحظر (محلي)')));
      }),
      SheetRow('مغادرة الغرفة', onTap: () { Navigator.pop(ctx); Navigator.pop(context); }),
    ])));
  }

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
    final followed = s.followed.any((f) => f.id == 'host');
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        Positioned.fill(child: Container(
          decoration: BoxDecoration(gradient: widget.mode == LiveMode.audio || widget.mode == LiveMode.multiGuest
              ? LiveTheme.purple : LiveTheme.teal),
          child: Center(child: Text(widget.hostName[0],
              style: const TextStyle(color: Colors.white12, fontSize: 120, fontWeight: FontWeight.w800))))),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Colors.black54, Colors.transparent, Colors.black87]))),
        Positioned(top: 0, left: 0, right: 0, child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            CircleAvatar(radius: 18, backgroundColor: Colors.white24,
                child: Text(widget.hostName[0], style: const TextStyle(color: Colors.white))),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.hostName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              Text('${s.views} مشاهد', style: const TextStyle(color: Colors.white60, fontSize: 11)),
            ])),
            LiveButton(label: followed ? 'متابَع' : 'متابعة', primary: !followed,
                onTap: followed ? null : ctl.followHost),
            const SizedBox(width: 8),
            IconButton(onPressed: () => Navigator.pop(c), icon: const Icon(Icons.close, color: Colors.white)),
          ]),
        ))),
        if (s.pk.active)
          Positioned(top: 70, left: 12, right: 12, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: LiveTheme.danger, borderRadius: BorderRadius.circular(12)),
            child: Text('PK  ${s.pk.myScore} : ${s.pk.opScore}', textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)))),
        Positioned(left: 12, right: 70, bottom: 80, height: 220,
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
        if (_reaction != null)
          Positioned(right: 80, bottom: 160, child: AnimatedScale(
            scale: _reaction == null ? 0 : 1, duration: LiveTheme.micro,
            child: Text(_reaction!, style: const TextStyle(fontSize: 48)))),
        Positioned(left: 0, right: 0, bottom: 0, child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(child: TextField(controller: _chat, onSubmitted: (_) => _send(),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(hintText: 'قل شيئاً...', hintStyle: const TextStyle(color: Colors.white54),
                filled: true, fillColor: Colors.white12,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(999), borderSide: BorderSide.none)))),
            const SizedBox(width: 8),
            IconButton(onPressed: () => _react('❤️'), icon: const Icon(Icons.favorite, color: LiveTheme.danger)),
            IconButton(onPressed: () => _react('🔥'), icon: const Icon(Icons.local_fire_department, color: LiveTheme.gold)),
            IconButton(onPressed: _openGifts, icon: const Icon(Icons.card_giftcard, color: LiveTheme.gold)),
            IconButton(onPressed: ctl.requestJoin, icon: const Icon(Icons.pan_tool, color: Colors.white)),
            IconButton(onPressed: _openReport, icon: const Icon(Icons.more_horiz, color: Colors.white)),
            IconButton(onPressed: _send, icon: const Icon(Icons.send, color: Colors.white)),
          ]),
        ))),
      ]),
    );
  }
}
