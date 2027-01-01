import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_access_controller.dart';
import '../controllers/live_controller.dart';
import '../models/live_access_models.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_access_widgets.dart';
import '../widgets/live_widgets.dart';
import 'live_viewer_screen.dart';

class LivePrivateGateScreen extends ConsumerStatefulWidget {
  final PrivateRoom room;
  const LivePrivateGateScreen({super.key, required this.room});
  @override
  ConsumerState<LivePrivateGateScreen> createState() => _State();
}

class _State extends ConsumerState<LivePrivateGateScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(liveAccessProvider.notifier).openRoom(widget.room);
    });
  }

  void _enter() {
    final mode = widget.room.kind == PrivateRoomKind.audio ? LiveMode.audio : LiveMode.camera;
    ref.read(liveControllerProvider.notifier).joinAsViewer(
        hostName: widget.room.hostName, title: widget.room.title,
        viewers: ref.read(liveAccessProvider).grants.length, mode: mode);
    Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => LiveViewerScreen(hostName: widget.room.hostName,
            title: widget.room.title,
            viewers: ref.read(liveAccessProvider).grants.length, mode: mode)));
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveAccessProvider);
    final ctl = ref.read(liveAccessProvider.notifier);
    final r = widget.room;
    final last = s.purchases.values.isEmpty ? null : s.purchases.values.last;

    return Scaffold(
      backgroundColor: LiveTheme.ink,
      body: Stack(children: [
        Positioned.fill(child: LockedStage(title: r.title, hostName: r.hostName, kind: r.kind)),
        Positioned(top: 0, left: 0, right: 0, child: SafeArea(child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            IconButton(tooltip: 'رجوع', onPressed: () => Navigator.maybePop(c),
                icon: const Icon(Icons.close, color: LiveTheme.paper)),
            const Spacer(),
            AccessBadge(r.mode, price: r.price),
          ]),
        ))),
        Positioned(left: 0, right: 0, bottom: 0, child: Container(
          decoration: const BoxDecoration(color: LiveTheme.sheet,
              borderRadius: BorderRadius.vertical(top: Radius.circular(LiveTheme.rSheet))),
          child: SafeArea(top: false, child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(r.title, style: LiveTheme.t(c, 17, FontWeight.w800, LiveTheme.sheetInk)),
              const SizedBox(height: 4),
              Text('${r.hostName} • ${s.grants.length}/${s.capacity} داخل الغرفة',
                  style: LiveTheme.t(c, 12, FontWeight.w500, LiveTheme.sheetSub)),
              const SizedBox(height: 16),
              if (s.meHasAccess)
                LiveButton(label: 'دخول الغرفة', onLight: true, onTap: _enter)
              else if (r.mode == LiveAccessMode.ticket) ...[
                Row(children: [
                  const Icon(Icons.account_balance_wallet_outlined,
                      size: 16, color: LiveTheme.sheetSub),
                  const SizedBox(width: 6),
                  Text('رصيدك ${s.wallet}',
                      style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.sheetSub)),
                ]),
                const SizedBox(height: 10),
                PurchaseButton(purchase: last, price: s.price, wallet: s.wallet,
                    isFull: s.isFull, onBuy: ctl.buyTicket, onReconcile: ctl.reconcile),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.simulateLostResponse,
                  activeThumbColor: LiveTheme.sheetInk,
                  onChanged: ctl.setSimulateLost,
                  title: Text('محاكاة انقطاع الرد (معاينة)',
                      style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.sheetSub)),
                ),
              ] else ...[
                if (s.myRequest != null) ...[
                  Container(padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: LiveTheme.chip,
                        borderRadius: BorderRadius.circular(12)),
                    child: Text('طلبك قيد المراجعة من المضيف.',
                        style: LiveTheme.t(c, 13, FontWeight.w600, LiveTheme.sheetInk))),
                  const SizedBox(height: 8),
                  LiveButton(label: 'إلغاء الطلب', primary: false, onTap: ctl.cancelMyRequest),
                ] else
                  LiveButton(label: 'طلب الوصول', onLight: true, onTap: ctl.requestAccess),
              ],
            ]),
          )),
        )),
      ]),
    );
  }
}
