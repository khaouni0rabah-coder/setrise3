import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../user/screens/user_preview_sheet.dart';
import '../data/mock_live_rooms.dart';
import '../models/live_room_model.dart';
import 'live_room_screen.dart';
import '../widgets/live_category_tabs.dart';
import '../widgets/live_mini_player.dart';
import 'stream_settings_screen.dart';
import 'schedule_live_screen.dart';
import 'go_live_setup_screen.dart';

Widget _cover(BuildContext context, LiveRoomModel r, {required bool liked}) =>
    Container(
      decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.all(10),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(6)),
            child: const Text('LIVE',
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.w900)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.remove_red_eye_outlined,
                  size: 13, color: Colors.white),
              const SizedBox(width: 4),
              Text('${r.viewerCount}',
                  style: const TextStyle(color: Colors.white, fontSize: 11)),
              if (liked) ...[
                const SizedBox(width: 6),
                const Icon(Icons.favorite, color: Colors.white, size: 14),
              ],
            ]),
          ),
        ]),
        Expanded(
          child: Center(
              child: Text(r.thumbnailEmoji ?? '🔴',
                  style: const TextStyle(fontSize: 56))),
        ),
        Text(r.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
        if (r.category != null)
          Text(r.category!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 6),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showUserPreviewSheet(context,
              userId: r.hostId,
              userName: r.hostName,
              username: '@${r.hostName}'),
          child: Row(children: [
            CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white24,
                child: Text(r.hostAvatar)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(r.hostName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ]),
        ),
      ]),
    );


void _prepareLive(BuildContext context) {
  var title = '';
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.viewInsetsOf(sheet).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(
          maxLength: 60,
          onChanged: (v) => title = v,
          decoration: const InputDecoration(labelText: 'عنوان البث'),
        ),
        TextButton.icon(
          icon: const Icon(Icons.schedule_outlined),
          label: const Text('جدولة بث قادم'),
          onPressed: () => Navigator.push(sheet,
              MaterialPageRoute(builder: (_) => const ScheduleLiveScreen())),
        ),
        TextButton.icon(
          icon: const Icon(Icons.tune),
          label: const Text('إعدادات البث'),
          onPressed: () => Navigator.push(sheet,
              MaterialPageRoute(builder: (_) => const StreamSettingsScreen())),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(sheet);
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => LiveRoomScreen(
                        isHost: true,
                        room: LiveRoomModel(
                            id: 'my_live',
                            hostId: 'u1',
                            hostName: 'Ahmed K.',
                            hostAvatar: '🧑',
                            title: title.trim().isEmpty
                                ? 'بثي المباشر'
                                : title.trim()))));
          },
          child: const Text('ابدأ البث (معاينة)'),
        ),
      ]),
    ),
  );
}

class LiveFeedScreen extends StatefulWidget {
  const LiveFeedScreen({super.key});
  @override
  State<LiveFeedScreen> createState() => _LiveFeedScreenState();
}

class _LiveFeedScreenState extends State<LiveFeedScreen> {
  final Set<String> _liked = {}, _disliked = {};
  String _tab = 'الكل';
  String _query = '';
  LiveRoomModel? _pip;

  @override
  Widget build(BuildContext context) {
    var rooms = mockLiveRooms
        .where((r) => r.isLive && !_disliked.contains(r.id))
        .where((r) {
          final q = _query.trim();
          if (q.isEmpty) return true;
          return r.title.contains(q) ||
              r.hostName.contains(q) ||
              (r.category?.contains(q) ?? false) ||
              r.tags.any((tag) => tag.contains(q));
        })
        .where((r) => switch (_tab) {
              'القريب' => r.lat != null && r.lng != null,
              'الألعاب' => r.category == 'ألعاب' || r.tags.contains('ألعاب'),
              'الدردشة' =>
                r.category == 'حوار' || r.tags.contains('تفاعل'),
              'الموسيقى' =>
                r.category == 'موسيقى' || r.tags.contains('موسيقى'),
              _ => true,
            })
        .toList();
    if (_tab == 'الشائع') {
      rooms.sort((a, b) => b.viewerCount.compareTo(a.viewerCount));
    }
    return Stack(children: [
      Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(children: [
          const Text('مباشر',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999)),
            child: Text('LIVE ${rooms.length}',
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 11,
                    fontWeight: FontWeight.w900)),
          ),
          const Spacer(),
          const Text('مربعات • سواب • فوق وتحت',
              style: TextStyle(color: Colors.white54, fontSize: 11)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: FilledButton.icon(
          icon: const Icon(Icons.videocam),
          label: const Text('ابدأ بث (معاينة)'),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const GoLiveSetupScreen())),
        ),
      ),
      LiveCategoryTabs(
        selected: _tab,
        onSelected: (v) => setState(() => _tab = v),
      ),
      LiveSearchField(onChanged: (v) => setState(() => _query = v)),
      Expanded(
        child: rooms.isEmpty
            ? Center(child: Text(_query.isEmpty ? 'لا توجد بثوث في هذا القسم' : 'لا نتائج لـ «$_query»', style: const TextStyle(color: Colors.white70)))
            : GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.75),
                itemCount: rooms.length,
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => _LivePager(
                                rooms: rooms,
                                start: i,
                                liked: _liked,
                                disliked: _disliked)));
                    if (mounted) setState(() {});
                  },
                  onLongPress: () {
                    HapticFeedback.mediumImpact();
                    setState(() => _pip = rooms[i]);
                  },
                  child: _cover(context, rooms[i],
                      liked: _liked.contains(rooms[i].id)),
                ),
              ),
      ),
      ]),
      if (_pip != null)
        LiveMiniPlayer(
          room: _pip!,
          onClose: () => setState(() => _pip = null),
          onOpen: () async {
            final room = _pip!;
            setState(() => _pip = null);
            await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => _LivePager(
                        rooms: rooms,
                        start: rooms.indexOf(room).clamp(0, rooms.length - 1),
                        liked: _liked,
                        disliked: _disliked)));
            if (mounted) setState(() {});
          },
        ),
    ]);
  }
}

class _LivePager extends StatefulWidget {
  final List<LiveRoomModel> rooms;
  final int start;
  final Set<String> liked, disliked;
  const _LivePager(
      {required this.rooms,
      required this.start,
      required this.liked,
      required this.disliked});
  @override
  State<_LivePager> createState() => _LivePagerState();
}

class _LivePagerState extends State<_LivePager> {
  late final List<LiveRoomModel> _deck = List.of(widget.rooms);
  late final PageController _page =
      PageController(initialPage: widget.start);

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _decide(LiveRoomModel room, bool like) {
    HapticFeedback.mediumImpact();
    (like ? widget.liked : widget.disliked).add(room.id);
    setState(() => _deck.remove(room));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
            backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: _deck.isEmpty
            ? const Center(
                child: Text('خلصت البثوث',
                    style: TextStyle(color: Colors.white)))
            : PageView.builder(
                controller: _page,
                scrollDirection: Axis.vertical,
                itemCount: _deck.length,
                itemBuilder: (context, i) {
                  final room = _deck[i];
                  return _SwipeToDecide(
                    key: ValueKey(room.id),
                    onDecide: (like) => _decide(room, like),
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => LiveRoomScreen(room: room))),
                      child: _cover(context, room,
                          liked: widget.liked.contains(room.id)),
                    ),
                  );
                },
              ),
      );
}

class _SwipeToDecide extends StatefulWidget {
  final Widget child;
  final ValueChanged<bool> onDecide;
  const _SwipeToDecide(
      {super.key, required this.child, required this.onDecide});
  @override
  State<_SwipeToDecide> createState() => _SwipeToDecideState();
}

class _SwipeToDecideState extends State<_SwipeToDecide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _x =
      AnimationController.unbounded(vsync: this);
  bool _done = false;

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  Future<void> _commit(bool like) async {
    if (_done) return;
    _done = true;
    final width = MediaQuery.sizeOf(context).width;
    await _x.animateTo(like ? width * 1.5 : -width * 1.5,
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    if (mounted) widget.onDecide(like);
  }

  void _release(DragEndDetails d) {
    if (_done) return;
    final speed = d.primaryVelocity ?? 0;
    final far =
        _x.value.abs() > MediaQuery.sizeOf(context).width * 0.3;
    final fling = speed.abs() > 700 && speed.sign == _x.value.sign;
    if (far || fling) {
      _commit(_x.value > 0);
    } else {
      _x.animateTo(0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Expanded(
            child: GestureDetector(
              onHorizontalDragStart: (_) {
                if (!_done) _x.stop();
              },
              onHorizontalDragUpdate: (d) {
                if (!_done) _x.value += d.delta.dx;
              },
              onHorizontalDragEnd: _release,
              child: AnimatedBuilder(
                animation: _x,
                builder: (_, __) => Transform.translate(
                  offset: Offset(_x.value, 0),
                  child: Transform.rotate(
                    angle: (_x.value / 1500).clamp(-0.25, 0.25),
                    child: Stack(fit: StackFit.expand, children: [
                      SizedBox.expand(child: widget.child),
                      PositionedDirectional(
                        top: 18,
                        start: 18,
                        child: Opacity(
                          opacity: (_x.value / 120).clamp(0.0, 1.0),
                          child: Transform.rotate(
                            angle: -0.18,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10)),
                              child: const Text('يهمني',
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: 18,
                        end: 18,
                        child: Opacity(
                          opacity: (-_x.value / 120).clamp(0.0, 1.0),
                          child: Transform.rotate(
                            angle: 0.18,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: Colors.white, width: 2)),
                              child: const Text('ما يهمنيش',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton.filledTonal(
                tooltip: 'ما يهمنيش',
                iconSize: 32,
                onPressed: () => _commit(false),
                icon: const Icon(Icons.close)),
            IconButton.filled(
                tooltip: 'يهمني',
                iconSize: 32,
                onPressed: () => _commit(true),
                icon: const Icon(Icons.favorite)),
          ]),
        ]),
      );
}
