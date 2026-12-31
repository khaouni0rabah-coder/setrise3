import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_chat.dart';
import '../widgets/live_gifts.dart';
import '../widgets/live_widgets.dart';

class LiveViewerScreen extends ConsumerStatefulWidget {
  final String hostName, title; final int viewers; final LiveMode mode;
  const LiveViewerScreen({super.key, required this.hostName, required this.title, required this.viewers, this.mode = LiveMode.camera});
  @override ConsumerState<LiveViewerScreen> createState() => _LiveViewerScreenState();
}
class _LiveViewerScreenState extends ConsumerState<LiveViewerScreen> {
  String? _reaction; Timer? _rt;
  @override void dispose() { _rt?.cancel(); super.dispose(); }
  void _sheet(Widget Function(BuildContext, WidgetRef) b) => showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => Consumer(builder: (ctx, r, __) => b(ctx, r)));
  void _react(String e) { ref.read(liveControllerProvider.notifier).sendReaction(e);
    setState(() => _reaction = e); _rt?.cancel();
    _rt = Timer(const Duration(milliseconds: 1200), () { if (mounted) setState(() => _reaction = null); }); }
  void _openReport() { final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) => LiveSheet(title: 'الإبلاغ والحظر', child: Column(children: [
      SheetRow('الإبلاغ عن الغرفة', onTap: () { c.reportUser(const LiveUser('host', 'المضيف', 210)); Navigator.pop(ctx); }),
      SheetRow('حظر المضيف', onTap: () { c.blockUser(const LiveUser('host', 'المضيف', 210)); Navigator.pop(ctx); }),
      SheetRow('مغادرة الغرفة', onTap: () { Navigator.pop(ctx); Navigator.pop(context); }),
    ]))); }
  @override Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider); final ctl = ref.read(liveControllerProvider.notifier);
    final followed = s.followed.any((f) => f.id == 'host');
    return Scaffold(backgroundColor: Colors.black, body: Stack(children: [
      Positioned.fill(child: Container(decoration: BoxDecoration(gradient: widget.mode == LiveMode.audio || widget.mode == LiveMode.multiGuest ? LiveTheme.purple : LiveTheme.teal),
        child: Center(child: Text(widget.hostName[0], style: const TextStyle(color: Colors.white12, fontSize: 120, fontWeight: FontWeight.w800))))),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black54, Colors.transparent, Colors.black87]))),
      const LiveGiftQueueOverlay(),
      Positioned(top: 0, left: 0, right: 0, child: SafeArea(child: Column(children: [
        const LiveConnectionBanner(),
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [
          CircleAvatar(radius: 18, backgroundColor: Colors.white24, child: Text(widget.hostName[0], style: const TextStyle(color: Colors.white))),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.hostName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            Text('${s.views} مشاهد', style: const TextStyle(color: Colors.white60, fontSize: 11))])),
          LiveButton(label: followed ? 'متابَع' : 'متابعة', primary: !followed, onTap: followed ? null : ctl.followHost),
          const SizedBox(width: 8),
          IconButton(onPressed: () => Navigator.pop(c), icon: const Icon(Icons.close, color: Colors.white))])),
      ]))),
      if (s.pk.active) Positioned(top: 90, left: 12, right: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: LiveTheme.danger, borderRadius: BorderRadius.circular(12)),
        child: Text('PK  ${s.pk.myScore} : ${s.pk.opScore}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)))),
      const Positioned(left: 12, right: 70, bottom: 80, height: 220, child: LiveChatList()),
      if (_reaction != null) Positioned(right: 80, bottom: 160, child: Text(_reaction!, style: const TextStyle(fontSize: 48))),
      Positioned(left: 0, right: 0, bottom: 0, child: SafeArea(child: Padding(padding: const EdgeInsets.all(12),
        child: Row(children: [
          const Expanded(child: LiveComposer()),
          IconButton(onPressed: () => _react('❤️'), icon: const Icon(Icons.favorite, color: LiveTheme.danger)),
          IconButton(onPressed: () => _react('🔥'), icon: const Icon(Icons.local_fire_department, color: LiveTheme.gold)),
          IconButton(onPressed: () => _sheet((_, __) => const LiveGiftSheet()), icon: const Icon(Icons.card_giftcard, color: LiveTheme.gold)),
          IconButton(onPressed: ctl.requestJoin, icon: const Icon(Icons.pan_tool, color: Colors.white)),
          IconButton(onPressed: _openReport, icon: const Icon(Icons.more_horiz, color: Colors.white))])))),
    ]));
  }
}
