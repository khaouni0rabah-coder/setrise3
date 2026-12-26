import 'package:flutter/material.dart';
import '../data/mock_viewers.dart';

class LiveGuestsGrid extends StatefulWidget {
  final bool isHost;
  final List<ViewerModel?> seats;
  const LiveGuestsGrid(
      {super.key, required this.isHost, required this.seats});
  @override
  State<LiveGuestsGrid> createState() => _LiveGuestsGridState();
}

class _LiveGuestsGridState extends State<LiveGuestsGrid> {
  List<ViewerModel?> get _seats => widget.seats;
  final Set<String> _muted = {}, _camOff = {};
  int _size = 4;
  int? _requested;

  void _toggle(Set<String> set, String id) => setState(() {
        if (!set.remove(id)) set.add(id);
      });

  Future<T?> _sheet<T>(List<Widget> Function(BuildContext) items) =>
      showModalBottomSheet<T>(
        context: context,
        builder: (c) => SafeArea(
            child: ListView(shrinkWrap: true, children: items(c))),
      );

  Widget _item(BuildContext c, IconData icon, String text, VoidCallback run) =>
      ListTile(
        leading: Icon(icon),
        title: Text(text),
        onTap: () {
          Navigator.pop(c);
          run();
        },
      );

  Future<void> _invite(int seat) async {
    final free = mockViewers.where((v) => !_seats.contains(v)).toList();
    final v = await _sheet<ViewerModel>((c) => [
          for (final v in free)
            ListTile(
              leading: CircleAvatar(child: Text(v.avatar)),
              title: Text(v.userName),
              trailing: const Icon(Icons.person_add_alt),
              onTap: () => Navigator.pop(c, v),
            ),
        ]);
    if (v != null && mounted) setState(() => _seats[seat] = v);
  }

  void _manage(int seat, ViewerModel v) => _sheet<void>((c) => [
        _item(c, Icons.mic_off, _muted.contains(v.id) ? 'إلغاء الكتم' : 'كتم',
            () => _toggle(_muted, v.id)),
        _item(c, Icons.videocam_off,
            _camOff.contains(v.id) ? 'تشغيل الكاميرا' : 'إطفاء الكاميرا',
            () => _toggle(_camOff, v.id)),
        _item(c, Icons.person_remove, 'إخراج من البث', () {
          setState(() {
            _seats[seat] = null;
            _muted.remove(v.id);
            _camOff.remove(v.id);
          });
        }),
      ]);

  Widget _seat(int i) {
    final v = _seats[i];
    final waiting = _requested == i;
    final Widget content;
    if (v == null) {
      content = Column(
          key: ValueKey('empty$waiting'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(waiting ? Icons.hourglass_top : Icons.add,
                color: Colors.white70, size: 28),
            Text(waiting ? 'بانتظار الموافقة' : (widget.isHost ? 'دعوة' : 'انضم'),
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ]);
    } else {
      content = Stack(key: ValueKey(v.id), fit: StackFit.expand, children: [
        Center(
          child: _camOff.contains(v.id)
              ? const Icon(Icons.videocam_off, color: Colors.white54)
              : Text(v.avatar, style: const TextStyle(fontSize: 36)),
        ),
        PositionedDirectional(
          start: 6,
          end: 6,
          bottom: 4,
          child: Row(children: [
            Icon(_muted.contains(v.id) ? Icons.mic_off : Icons.mic,
                size: 12, color: Colors.white),
            const SizedBox(width: 4),
            Expanded(
              child: Text(v.userName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 11)),
            ),
          ]),
        ),
      ]);
    }
    return Material(
      color: v == null ? Colors.black45 : const Color(0xFF2C2C2E),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (widget.isHost) {
            v == null ? _invite(i) : _manage(i, v);
          } else if (v == null) {
            setState(() => _requested = waiting ? null : i);
          }
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (child, a) =>
              ScaleTransition(scale: a, child: child),
          child: content,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // نكبّر الشبكة إذا قُبل ضيف خارج المقاعد الظاهرة
    final used = _seats.lastIndexWhere((v) => v != null) + 1;
    final size = used > _size ? (used > 6 ? 9 : 6) : _size;
    return Column(mainAxisSize: MainAxisSize.min, children: [
        if (widget.isHost)
          Wrap(spacing: 8, children: [
            for (final n in const [4, 6, 9])
              ChoiceChip(
                label: Text('$n'),
                selected: size == n,
                // لا نصغّر الشبكة إذا ضيف راح يختفي
                onSelected: _seats.skip(n).any((v) => v != null)
                    ? null
                    : (_) => setState(() => _size = n),
              ),
          ]),
        Flexible(
          child: GridView.count(
            shrinkWrap: true,
            crossAxisCount: size == 4 ? 2 : 3,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: size == 4 ? 1.3 : 1,
            children: [for (var i = 0; i < size; i++) _seat(i)],
          ),
        ),
      ]);
  }
}
