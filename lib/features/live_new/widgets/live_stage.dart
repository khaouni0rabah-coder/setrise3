import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import 'live_widgets.dart';

class LiveStage extends ConsumerStatefulWidget {
  final void Function(LiveSeat seat) onSeatTap;
  final VoidCallback onEmptyTap;
  const LiveStage({super.key, required this.onSeatTap, required this.onEmptyTap});
  @override
  ConsumerState<LiveStage> createState() => _LiveStageState();
}

class _LiveStageState extends ConsumerState<LiveStage> {
  int _spotlight = -1; // -1 = المضيف

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    if (s.pk.active) return _pkStage(c, s);
    final hostLabel = s.role == LiveRole.host ? 'أنت (المضيف)' : s.displayHostName;
    final tiles = <Widget>[
      _tile(c, name: hostLabel, initial: hostLabel[0],
          muted: !s.hostMicOn, camOff: !s.hostCamOn, isHost: true,
          onTap: () => setState(() => _spotlight = -1)),
      for (final seat in s.seats) _seatTile(c, seat, s),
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
        name: u.name,
        initial: u.name[0],
        muted: seat.status == SeatStatus.muted,
        seatIndex: seat.index,
        onTap: () {
          if (s.layoutIndex == 6) {
            setState(() => _spotlight = s.seats.indexOf(seat));
          } else {
            widget.onSeatTap(seat);
          }
        });
  }

  Widget _emptyTile(BuildContext c, LiveSeat seat) => Semantics(
        button: true,
        label: 'مقعد ${seat.index} فارغ',
        child: InkWell(
          onTap: widget.onEmptyTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: LiveTheme.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: LiveTheme.outline),
            ),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.add, color: LiveTheme.onMediaSub),
                Text('مقعد ${seat.index}',
                    style: LiveTheme.t(c, 10, FontWeight.w600, LiveTheme.onMediaSub)),
              ]),
            ),
          ),
        ),
      );

  Widget _tile(BuildContext c,
      {required String name,
      required String initial,
      bool muted = false,
      bool camOff = false,
      bool isHost = false,
      int? seatIndex,
      VoidCallback? onTap}) {
    return Semantics(
      button: onTap != null,
      label: '$name${isHost ? '، المضيف' : ''}${muted ? '، مكتوم' : ''}'
          '${camOff ? '، الكاميرا مغلقة' : ''}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: LiveTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LiveTheme.outline),
          ),
          child: Stack(children: [
            ExcludeSemantics(
              child: Center(
                child: Text(initial,
                    style: LiveTheme.t(c, 42, FontWeight.w800, LiveTheme.textDisabled)),
              ),
            ),
            Positioned(
              bottom: 6,
              right: 8,
              left: 8,
              child: Row(children: [
                Expanded(
                  child: Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LiveTheme.t(c, 11, FontWeight.w700, LiveTheme.onMedia)),
                ),
                if (muted) const Icon(Icons.mic_off, size: 14, color: LiveTheme.danger),
                if (camOff)
                  const Icon(Icons.videocam_off, size: 14, color: LiveTheme.onMediaSub),
              ]),
            ),
            if (isHost)
              Positioned(
                top: 6,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: LiveTheme.scrim, borderRadius: BorderRadius.circular(6)),
                  child: Text('المضيف',
                      style: LiveTheme.t(c, 9, FontWeight.w700, LiveTheme.onMedia)),
                ),
              ),
            if (seatIndex != null)
              Positioned(
                top: 6,
                left: 8,
                child: Text('$seatIndex',
                    style: LiveTheme.t(c, 10, FontWeight.w700, LiveTheme.onMediaSub)),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _layout(BuildContext c, int idx, List<Widget> tiles, LiveState s) {
    final host = tiles.first;
    final guests = tiles.skip(1).toList();
    switch (idx) {
      case 5: // جنبًا إلى جنب
        return Row(children: [
          Expanded(child: host),
          Expanded(
            child: guests.isEmpty
                ? _emptyTile(c, s.seats.isEmpty ? const LiveSeat(1) : s.seats.first)
                : guests.first,
          ),
        ]);
      case 6: // تسليط الضوء
        final focused = _spotlight < 0
            ? host
            : (_spotlight < guests.length ? guests[_spotlight] : host);
        return Column(children: [
          Expanded(child: focused),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [for (final g in guests) SizedBox(width: 80, child: g)],
            ),
          ),
        ]);
      case 4: // لوحة ثابتة
        return Row(children: [
          Expanded(flex: 2, child: host),
          SizedBox(
            width: 96,
            child: Column(children: [for (final g in guests) Expanded(child: g)]),
          ),
        ]);
      case 7:
      case 8: // صفان على الجانبين
        final half = (guests.length / 2).ceil();
        return Row(children: [
          SizedBox(
            width: 76,
            child: Column(
                children: [for (final g in guests.take(half)) Expanded(child: g)]),
          ),
          Expanded(child: host),
          SizedBox(
            width: 76,
            child: Column(
                children: [for (final g in guests.skip(half)) Expanded(child: g)]),
          ),
        ]);
      case 0: // شاشة كاملة
        return Stack(children: [
          Positioned.fill(child: host),
          if (guests.isNotEmpty)
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              height: 84,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [for (final g in guests) SizedBox(width: 76, child: g)],
              ),
            ),
        ]);
      default: // شبكات مرنة/ثابتة
        if (guests.isEmpty) return host;
        return GridView.count(
          crossAxisCount: tiles.length > 4 ? 3 : 2,
          childAspectRatio: .8,
          children: tiles,
        );
    }
  }

  Widget _pkStage(BuildContext c, LiveState s) {
    final total = (s.pk.myScore + s.pk.opScore).clamp(1, 1 << 31);
    final pct = ((s.pk.myScore / total) * 100).round().clamp(1, 99);
    final myLabel = s.role == LiveRole.host ? 'أنت' : s.displayHostName;
    final opLabel = s.pk.opponent?.name ?? 'خصم';
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(8),
        child: Row(children: [
          Expanded(
            child: Text('${s.pk.myScore}',
                textAlign: TextAlign.center,
                style: LiveTheme.t(c, 18, FontWeight.w800, LiveTheme.onMedia)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: LiveTheme.danger, borderRadius: BorderRadius.circular(8)),
            child: Text(
                '${s.pk.remainSec ~/ 60}:${(s.pk.remainSec % 60).toString().padLeft(2, '0')}',
                style: LiveTheme.t(c, 12, FontWeight.w800, LiveTheme.onMedia)),
          ),
          Expanded(
            child: Text('${s.pk.opScore}',
                textAlign: TextAlign.center,
                style: LiveTheme.t(c, 18, FontWeight.w800, LiveTheme.onMedia)),
          ),
        ]),
      ),
      // الفرق باللمعان + الأرقام أعلاه، ليس باللون وحده.
      Semantics(
        label: 'نتيجة التحدي: $myLabel ${s.pk.myScore}، $opLabel ${s.pk.opScore}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 6,
            child: Row(children: [
              Expanded(flex: pct, child: Container(color: LiveTheme.actionPrimary)),
              Expanded(
                  flex: 100 - pct, child: Container(color: LiveTheme.textTertiary)),
            ]),
          ),
        ),
      ),
      Expanded(
        child: Row(children: [
          Expanded(
              child: _tile(c,
                  name: myLabel, initial: myLabel[0], isHost: true)),
          Expanded(
              child: _tile(c, name: opLabel, initial: opLabel[0])),
        ]),
      ),
    ]);
  }
}

class LiveSeatSheet extends ConsumerWidget {
  final LiveSeat? seat;
  final bool readOnly;
  const LiveSeatSheet({super.key, this.seat, this.readOnly = false});

  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    final seat = this.seat;

    if (seat != null && seat.user != null) {
      final muted = seat.status == SeatStatus.muted;
      if (readOnly) {
        return LiveSheet(
          title: 'المقعد ${seat.index}',
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              CircleAvatar(
                backgroundColor: LiveTheme.chip,
                child: Text(seat.user!.name[0],
                    style: LiveTheme.t(c, 14, FontWeight.w700, LiveTheme.sheetInk)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(seat.user!.name,
                    style: LiveTheme.t(c, 15, FontWeight.w700, LiveTheme.sheetInk)),
              ),
              Icon(muted ? Icons.mic_off : Icons.mic,
                  color: muted ? LiveTheme.danger : LiveTheme.sheetSub),
              const SizedBox(width: 6),
              Text(muted ? 'مكتوم' : 'متصل',
                  style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.sheetSub)),
            ]),
          ),
        );
      }
      return LiveSheet(
        title: 'المقعد ${seat.index} — ${seat.user!.name}',
        child: Column(children: [
          SheetRow(muted ? 'إلغاء الكتم' : 'كتم المقعد',
              onTap: () { ctl.toggleSeatMute(seat.index); Navigator.pop(c); }),
          SheetRow('إزالة من المقعد',
              onTap: () { ctl.removeSeat(seat.index); Navigator.pop(c); }),
        ]),
      );
    }

    return LiveSheet(
      title: 'دعوة ضيف إلى مقعد',
      child: Column(children: [
        if (s.viewers.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text('لا يوجد مشاهدون لدعوتهم الآن.',
                style: LiveTheme.t(c, 13, FontWeight.w500, LiveTheme.sheetSub)),
          )
        else
          for (final u in s.viewers)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: LiveTheme.chip,
                  child: Text(u.name[0],
                      style: LiveTheme.t(c, 14, FontWeight.w700, LiveTheme.sheetInk)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(u.name,
                      style: LiveTheme.t(c, 14, FontWeight.w600, LiveTheme.sheetInk)),
                ),
                LiveButton(
                    label: 'دعوة',
                    primary: false,
                    onTap: () { ctl.inviteViewerToSeat(u); Navigator.pop(c); }),
              ]),
            ),
      ]),
    );
  }
}
