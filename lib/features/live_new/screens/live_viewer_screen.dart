import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_chat.dart';
import '../widgets/live_gifts.dart';
import '../widgets/live_moderation_widgets.dart';
import '../widgets/live_stage.dart';
import '../widgets/live_widgets.dart';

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
  String? _reaction;
  Timer? _rt;

  @override
  void dispose() {
    _rt?.cancel();
    // Role-preview switch unmounts this screen while the session must
    // survive; only clean up when leaving in this screen's own role.
    if (ref.read(liveControllerProvider).role == LiveRole.viewer) {
      ref.read(liveControllerProvider.notifier).leaveRoom();
    }
    super.dispose();
  }

  void _sheet(Widget w) => showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.transparent, builder: (_) => w);

  void _react(String e) {
    ref.read(liveControllerProvider.notifier).sendReaction(e);
    setState(() => _reaction = e);
    _rt?.cancel();
    _rt = Timer(const Duration(milliseconds: 1200),
        () { if (mounted) setState(() => _reaction = null); });
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    final hostName = s.hostName.isNotEmpty ? s.hostName : widget.hostName;
    final followed = s.followed.any((f) => f.id == 'host');

    void openReport() {
      _sheet(LiveSheet(title: 'الإبلاغ والحظر', child: Column(children: [
        SheetRow('الإبلاغ عن الغرفة', onTap: () {
          ctl.reportUser(LiveUser('host', hostName, 210)); Navigator.pop(context); }),
        SheetRow('حظر المضيف ومغادرة', onTap: () {
          ctl.reportUser(LiveUser('host', hostName, 210), reason: 'حظر شخصي');
          Navigator.pop(context); Navigator.pop(context); }),
        SheetRow('مغادرة الغرفة', onTap: () {
          Navigator.pop(context); Navigator.pop(context); }),
      ])));
    }

    return Scaffold(
      backgroundColor: LiveTheme.canvas,
      body: Stack(children: [
        Positioned.fill(child: LiveStage(
          onSeatTap: (seat) => _sheet(LiveSeatSheet(seat: seat, readOnly: true)),
          onEmptyTap: ctl.requestJoin)),
        const LiveGiftQueueOverlay(),
        Positioned(top: 0, left: 0, right: 0, child: SafeArea(child: Column(children: [
          const LiveConnectionBanner(),
          Padding(padding: const EdgeInsets.all(12), child: Row(children: [
            CircleAvatar(radius: 18, backgroundColor: LiveTheme.surfaceRaised,
                child: Text(hostName[0],
                    style: LiveTheme.t(c, 14, FontWeight.w700, LiveTheme.onMedia))),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(hostName, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: LiveTheme.t(c, 14, FontWeight.w800, LiveTheme.onMedia)),
              Text('${s.views} مشاهد',
                  style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.onMediaSub)),
            ])),
            LiveButton(label: followed ? 'متابَع' : 'متابعة', primary: !followed,
                onTap: followed ? null : ctl.followHost),
            const SizedBox(width: 8),
            IconButton(tooltip: 'مغادرة', onPressed: () => Navigator.pop(c),
                icon: const Icon(Icons.close, color: LiveTheme.onMedia)),
          ])),
          const PinnedAnnouncementBanner(),
        ]))),
        const Positioned(left: 12, right: 70, bottom: 80, height: 210, child: LiveChatList()),
        if (_reaction != null)
          Positioned(right: 80, bottom: 160,
              child: Text(_reaction!, style: const TextStyle(fontSize: 48))),
        Positioned(left: 0, right: 0, bottom: 0, child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            const Expanded(child: LiveComposer()),
            IconButton(tooltip: 'تفاعل قلب', onPressed: () => _react('❤️'),
                icon: const Icon(Icons.favorite, color: LiveTheme.onMedia)),
            IconButton(tooltip: 'تفاعل حماس', onPressed: () => _react('🔥'),
                icon: const Icon(Icons.local_fire_department, color: LiveTheme.onMedia)),
            IconButton(tooltip: 'الهدايا', onPressed: () => _sheet(const LiveGiftSheet()),
                icon: const Icon(Icons.card_giftcard, color: LiveTheme.onMedia)),
            IconButton(tooltip: 'طلب انضمام', onPressed: ctl.requestJoin,
                icon: const Icon(Icons.pan_tool_outlined, color: LiveTheme.onMedia)),
            IconButton(tooltip: 'خيارات', onPressed: openReport,
                icon: const Icon(Icons.more_horiz, color: LiveTheme.onMedia)),
          ]),
        ))),
      ]),
    );
  }
}
