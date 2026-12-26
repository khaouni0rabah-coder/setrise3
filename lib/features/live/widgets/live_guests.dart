import 'package:flutter/material.dart';
import '../data/mock_viewers.dart';

class LiveGuestsStrip extends StatefulWidget {
  const LiveGuestsStrip({super.key});
  @override
  State<LiveGuestsStrip> createState() => _LiveGuestsStripState();
}

class _LiveGuestsStripState extends State<LiveGuestsStrip> {
  static const _max = 8;
  final List<ViewerModel> _guests = [];
  final Set<String> _muted = {};

  Future<void> _invite() async {
    final free = mockViewers.where((v) => !_guests.contains(v)).toList();
    final picked = await showModalBottomSheet<ViewerModel>(
      context: context,
      builder: (c) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          if (free.isEmpty) const ListTile(title: Text('لا يوجد مشاهدون للدعوة')),
          for (final v in free)
            ListTile(
              leading: CircleAvatar(child: Text(v.avatar)),
              title: Text(v.userName),
              trailing: const Icon(Icons.person_add_alt),
              onTap: () => Navigator.pop(c, v),
            ),
        ]),
      ),
    );
    if (picked != null && mounted) setState(() => _guests.add(picked));
  }

  void _manage(ViewerModel v) => showModalBottomSheet<void>(
        context: context,
        builder: (c) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              leading: Icon(_muted.contains(v.id) ? Icons.mic : Icons.mic_off),
              title: Text(_muted.contains(v.id) ? 'إلغاء الكتم' : 'كتم'),
              onTap: () {
                setState(() {
                  if (!_muted.remove(v.id)) _muted.add(v.id);
                });
                Navigator.pop(c);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_remove),
              title: const Text('إخراج من البث'),
              onTap: () {
                setState(() {
                  _guests.remove(v);
                  _muted.remove(v.id);
                });
                Navigator.pop(c);
              },
            ),
          ]),
        ),
      );

  Widget _tile(Widget child, String label, VoidCallback onTap) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 68,
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              child,
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 11)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 80,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final v in _guests)
            TweenAnimationBuilder<double>(
              key: ValueKey(v.id),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              builder: (_, t, child) => Transform.scale(scale: t, child: child),
              child: _tile(
                Text(_muted.contains(v.id) ? '🔇' : v.avatar,
                    style: const TextStyle(fontSize: 26)),
                v.userName,
                () => _manage(v),
              ),
            ),
          if (_guests.length < _max)
            _tile(const Icon(Icons.add, color: Colors.white), 'دعوة', _invite),
        ]),
      );
}
