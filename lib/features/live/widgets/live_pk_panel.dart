import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/mock_live_rooms.dart';
import '../models/live_room_model.dart';
import '../../user/screens/user_preview_sheet.dart';

class LivePkPanel extends StatefulWidget {
  final LiveRoomModel room;
  final bool isHost;
  final VoidCallback onClose;
  const LivePkPanel(
      {super.key,
      required this.room,
      required this.isHost,
      required this.onClose});
  @override
  State<LivePkPanel> createState() => _LivePkPanelState();
}

class _LivePkPanelState extends State<LivePkPanel> {
  static const _punishments = ['غنّي مقطع', '10 تمارين', 'قلّد شخصية'];
  LiveRoomModel? _rival;
  Timer? _timer;
  int _left = 180;
  final List<Map<String, int>> _support = [{}, {}];

  int _score(int side) => _support[side].values.fold(0, (a, b) => a + b);
  bool get _over => _left == 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start(LiveRoomModel rival) {
    _timer?.cancel();
    setState(() {
      _rival = rival;
      _left = 180;
      for (final s in _support) {
        s.clear();
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _left--);
      if (_left == 0) t.cancel();
    });
  }

  void _give(int side) {
    HapticFeedback.lightImpact();
    setState(() => _support[side]['u1'] = (_support[side]['u1'] ?? 0) + 10);
  }

  Widget _half(int side, LiveRoomModel r) {
    final top = _support[side].entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final lost = _over && _score(side) < _score(1 - side);
    return Expanded(
      child: Container(
        height: 150,
        color: side == 0 ? const Color(0xFF2C2C2E) : const Color(0xFF151516),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(r.hostAvatar, style: const TextStyle(fontSize: 36)),
          Text(r.hostName,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12)),
          for (final e in top.take(3))
            GestureDetector(
              onTap: () => showUserPreviewSheet(context,
                  userId: e.key, userName: 'أنت', username: ''),
              child: Text('👑 ${e.value}',
                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ),
          if (lost)
            Text(_punishments[r.id.hashCode.abs() % _punishments.length],
                style: const TextStyle(color: Colors.white, fontSize: 11)),
          if (!widget.isHost && !_over)
            TextButton(
              onPressed: () => _give(side),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('ادعم'),
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white);
    final rival = _rival;
    if (rival == null) {
      final others = mockLiveRooms
          .where((r) => r.isLive && r.id != widget.room.id)
          .toList();
      return Material(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(16),
        child: ListView(shrinkWrap: true, children: [
          ListTile(
            title: const Text('اختر خصم التحدي', style: white),
            trailing: IconButton(
                onPressed: widget.onClose,
                icon: const Icon(Icons.close, color: Colors.white)),
          ),
          for (final r in others)
            ListTile(
              leading: CircleAvatar(child: Text(r.hostAvatar)),
              title: Text(r.hostName, style: white),
              trailing: const Text('دعوة', style: white),
              onTap: () => showDialog<void>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text('بانتظار ${r.hostName}'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c),
                        child: const Text('إلغاء')),
                    FilledButton(
                        onPressed: () {
                          Navigator.pop(c);
                          _start(r);
                        },
                        child: const Text('قبول (معاينة)')),
                  ],
                ),
              ),
            ),
        ]),
      );
    }
    final a = _score(0), b = _score(1);
    final time = '${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}';
    final result = a == b
        ? 'تعادل'
        : 'الفائز ${a > b ? widget.room.hostName : rival.hostName}';
    return SingleChildScrollView(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('$a', style: white),
            Text(_over ? result : time, style: white),
            Text('$b', style: white),
          ]),
          TweenAnimationBuilder<double>(
            tween: Tween(end: a + b == 0 ? 0.5 : a / (a + b)),
            duration: const Duration(milliseconds: 400),
            builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 8,
                color: Colors.white,
                backgroundColor: Colors.white24),
          ),
          Row(children: [_half(0, widget.room), _half(1, rival)]),
          TextButton(
              onPressed: widget.onClose,
              child: const Text('إغلاق التحدي', style: white)),
        ]),
      ),
    );
  }
}
