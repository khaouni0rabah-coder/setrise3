import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import 'live_widgets.dart';

class LiveStage extends ConsumerStatefulWidget {
  final void Function(LiveSeat seat) onSeatTap;
  final VoidCallback onEmptyTap;
  final String hostLabel;
  const LiveStage({super.key, required this.onSeatTap, required this.onEmptyTap, this.hostLabel = 'أنت (المضيف)'});
  @override
  ConsumerState<LiveStage> createState() => _LiveStageState();
}

class _LiveStageState extends ConsumerState<LiveStage> {
  int _spotlight = -1; // -1 = المضيف؛ حالة تركيز محلية للعرض فقط

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    if (s.pk.active) return _pkStage(c, s);
    final tiles = <Widget>[
      _tile(c, name: widget.hostLabel, initial: 'م', muted: !s.hostMicOn,
          camOff: !s.hostCamOn, isHost: true, onTap: () => setState(() => _spotlight = -1)),
      for (final seat in s.seats)
        _seatTile(c, seat, s),
    ];
    return _layout(c, s.layoutIndex, tiles, s);
  }

  Widget _seatTile(BuildContext c, LiveSeat seat, LiveState s) {
    final u = seat.user;
    if (u == null) {
      if (!s.settings.showEmptySeats) return const SizedBox.shrink();
      return _emptyTile(c, seat);
    }
    return _tile(c,
        name: u.name, initial: u.name[0],
        muted: seat.status == SeatStatus.muted, seatIndex: seat.index,
        onTap: () { setState(() => _spotlight = s.seats.indexOf(seat)); widget.onSeatTap(seat); });
  }

  Widget _emptyTile(BuildContext c, LiveSeat seat) => InkWell(
        onTap: widget.onEmptyTap,
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.add, color: Colors.white54),
            Text('مقعد ${seat.index}',
                style: LiveTheme.t(c, 10, FontWeight.w600, Colors.white54)),
          ])),
        ),
      );

  Widget _tile(BuildContext c, {required String name, required String initial,
      bool muted = false, bool camOff = false, bool isHost = false,
      int? seatIndex, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: LiveTheme.sheetInk, borderRadius: BorderRadius.circular(12)),
        child: Stack(children: [
          Center(child: Text(initial,
              style: const TextStyle(color: Colors.white24, fontSize: 42, fontWeight: FontWeight.w800))),
          Positioned(bottom: 6, right: 8, left: 8, child: Row(children: [
            Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: LiveTheme.t(c, 11, FontWeight.w700, Colors.white))),
            if (muted) const Icon(Icons.mic_off, size: 14, color: LiveTheme.danger),
            if (camOff) const Icon(Icons.videocam_off, size: 14, color: Colors.white54),
          ])),
          if (isHost)
            Positioned(top: 6, right: 8, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: LiveTheme.scrim, borderRadius: BorderRadius.circular(6)),
              child: Text('المضيف', style: LiveTheme.t(c, 9, FontWeight.w700, Colors.white)))),
          if (seatIndex != null)
            Positioned(top: 6, left: 8, child: Text('$seatIndex',
                style: LiveTheme.t(c, 10, FontWeight.w700, Colors.white54))),
        ]),
      ),
    );
  }

  Widget _layout(BuildContext c, int idx, List<Widget> tiles, LiveState s) {
    final host = tiles.first;
    final guests = tiles.skip(1).toList();
    switch (idx) {
      case 5: // جنبًا إلى جنب
        return Row(children: [Expanded(child: host), Expanded(child: guests.isEmpty ? _emptyTile(c, s.seats.isEmpty ? const LiveSeat(1) : s.seats.first) : guests.first)]);
      case 6: // تسليط الضوء
        final focused = _spotlight < 0 ? host : (_spotlight < guests.length ? guests[_spotlight] : host);
        return Column(children: [
          Expanded(child: focused),
          SizedBox(height: 92, child: ListView(scrollDirection: Axis.horizontal,
              children: [for (var i = 0; i < guests.length; i++) SizedBox(width: 80, child: guests[i])])),
        ]);
      case 4: // لوحة ثابتة
        return Row(children: [
          Expanded(flex: 2, child: host),
          SizedBox(width: 96, child: Column(children: [for (final g in guests) Expanded(child: g)])),
        ]);
      case 7: case 8: // صفان على الجانبين
        final half = (guests.length / 2).ceil();
        return Row(children: [
          SizedBox(width: 76, child: Column(children: [for (final g in guests.take(half)) Expanded(child: g)])),
          Expanded(child: host),
          SizedBox(width: 76, child: Column(children: [for (final g in guests.skip(half)) Expanded(child: g)])),
        ]);
      case 0: // شاشة كاملة
        return Stack(children: [Positioned.fill(child: host),
          if (guests.isNotEmpty) Positioned(bottom: 8, left: 8, right: 8, height: 84,
            child: ListView(scrollDirection: Axis.horizontal, children: [for (final g in guests) SizedBox(width: 76, child: g)]))]);
      default: // شبكات مرنة/ثابتة
        if (guests.isEmpty) return host;
        return GridView.count(crossAxisCount: tiles.length > 4 ? 3 : 2,
            childAspectRatio: .8, children: tiles);
    }
  }

  Widget _pkStage(BuildContext c, LiveState s) {
    final total = (s.pk.myScore + s.pk.opScore).clamp(1, 1 << 31);
    final myFrac = s.pk.myScore / total;
    return Column(children: [
      Padding(padding: const EdgeInsets.all(8), child: Row(children: [
        Expanded(child: Text('${s.pk.myScore}', textAlign: TextAlign.center,
            style: LiveTheme.t(c, 18, FontWeight.w800, Colors.white))),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: LiveTheme.danger, borderRadius: BorderRadius.circular(8)),
          child: Text('${s.pk.remainSec ~/ 60}:${(s.pk.remainSec % 60).toString().padLeft(2, '0')}',
              style: LiveTheme.t(c, 12, FontWeight.w800, Colors.white))),
        Expanded(child: Text('${s.pk.opScore}', textAlign: TextAlign.center,
            style: LiveTheme.t(c, 18, FontWeight.w800, Colors.white))),
      ])),
      ClipRRect(borderRadius: BorderRadius.circular(4), child: SizedBox(height: 6,
        child: Row(children: [
          Expanded(flex: (myFrac * 100).round().clamp(1, 99), child: Container(color: LiveTheme.ctaA)),
          Expanded(flex: 100 - (myFrac * 100).round().clamp(1, 99), child: Container(color: LiveTheme.sheetSub)),
        ]))),
      Expanded(child: Row(children: [
        Expanded(child: _tile(c, name: 'أنت', initial: 'م', isHost: true)),
        Expanded(child: _tile(c, name: s.pk.opponent?.name ?? 'خصم', initial: (s.pk.opponent?.name ?? 'خ')[0])),
      ])),
    ]);
  }
}

/// لوحة إدارة مقعد / دعوة ضيف.
class LiveSeatSheet extends ConsumerWidget {
  final LiveSeat? seat;
  const LiveSeatSheet({super.key, this.seat});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    final seat = this.seat;
    if (seat != null && seat.user != null) {
      return LiveSheet(title: 'المقعد ${seat.index} — ${seat.user!.name}', child: Column(children: [
        SheetRow(seat.status == SeatStatus.muted ? 'إلغاء الكتم' : 'كتم المقعد',
            onTap: () { ctl.toggleSeatMute(seat.index); Navigator.pop(c); }),
        SheetRow('إزالة من المقعد',
            onTap: () { ctl.removeSeat(seat.index); Navigator.pop(c); }),
      ]));
    }
    return LiveSheet(title: 'دعوة ضيف إلى مقعد', child: Column(children: [
      if (s.viewers.isEmpty)
        Padding(padding: const EdgeInsets.all(24),
            child: Text('لا يوجد مشاهدون لدعوتهم الآن.',
                style: LiveTheme.t(c, 13, FontWeight.w500, LiveTheme.sheetSub)))
      else
        for (final u in s.viewers)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(children: [
              CircleAvatar(child: Text(u.name[0])),
              const SizedBox(width: 10),
              Expanded(child: Text(u.name)),
              LiveButton(label: 'دعوة', primary: false,
                  onTap: () { ctl.inviteViewerToSeat(u); Navigator.pop(c); }),
            ])),
    ]));
  }
}
