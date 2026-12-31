import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../controllers/live_discovery_controller.dart';
import '../models/live_discovery_models.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import 'live_viewer_screen.dart';

class LiveFeedScreen extends ConsumerStatefulWidget {
  final String category; final String initialId;
  const LiveFeedScreen({super.key, required this.category, required this.initialId});
  @override
  ConsumerState<LiveFeedScreen> createState() => _LiveFeedScreenState();
}

class _LiveFeedScreenState extends ConsumerState<LiveFeedScreen> {
  late final PageController _cat;
  @override
  void initState() {
    super.initState();
    _cat = PageController(initialPage: kLiveCategories.indexOf(widget.category).clamp(0, kLiveCategories.length - 1));
  }
  @override
  void dispose() { _cat.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext c) {
    return Scaffold(backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _cat, scrollDirection: Axis.horizontal,
        itemCount: kLiveCategories.length,
        itemBuilder: (_, ci) => _CategoryFeed(category: kLiveCategories[ci], initialId: widget.initialId),
      ),
    );
  }
}

class _CategoryFeed extends ConsumerWidget {
  final String category; final String initialId;
  const _CategoryFeed({required this.category, required this.initialId});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final rooms = ref.read(liveDiscoveryRepoProvider).page(category, 0, size: 24);
    final initial = rooms.indexWhere((r) => r.id == initialId);
    return PageView.builder(
      scrollDirection: Axis.vertical,
      controller: PageController(initialPage: initial < 0 ? 0 : initial),
      itemCount: rooms.length,
      itemBuilder: (_, i) => _FeedPage(room: rooms[i]),
    );
  }
}

class _FeedPage extends ConsumerWidget {
  final LiveRoom room;
  const _FeedPage({required this.room});

  void _enter(BuildContext c, WidgetRef ref) {
    ref.read(liveControllerProvider.notifier).joinAsViewer(
        hostName: room.hostName, title: room.title, viewers: room.viewers,
        mode: room.type == LiveRoomType.audio ? LiveMode.audio : LiveMode.camera);
    Navigator.push(c, MaterialPageRoute(builder: (_) => LiveViewerScreen(
        hostName: room.hostName, title: room.title, viewers: room.viewers,
        mode: room.type == LiveRoomType.audio ? LiveMode.audio : LiveMode.camera)));
  }

  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final s = ref.watch(liveDiscoveryProvider);
    final ctl = ref.read(liveDiscoveryProvider.notifier);
    final followed = s.followed.contains(room.hostId);
    return Stack(fit: StackFit.expand, children: [
      Container(color: LiveTheme.sheetInk,
        child: Center(child: Text(room.hostName[0],
          style: const TextStyle(color: Colors.white12, fontSize: 120, fontWeight: FontWeight.w800)))),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Colors.black54, Colors.transparent, Colors.black87]))),
      SafeArea(child: Padding(padding: const EdgeInsets.all(12),
        child: Row(children: [
          CircleAvatar(radius: 18, backgroundColor: Colors.white24,
            child: Text(room.hostName[0], style: const TextStyle(color: Colors.white))),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(room.hostName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            Text('${room.viewers} مشاهد', style: const TextStyle(color: Colors.white60, fontSize: 11)),
          ])),
          IconButton(onPressed: () => ctl.toggleFollow(room.hostId),
            icon: Icon(followed ? Icons.check : Icons.person_add, color: Colors.white)),
          IconButton(onPressed: () => Navigator.pop(c), icon: const Icon(Icons.close, color: Colors.white)),
        ]))),
      Positioned(right: 12, bottom: 120, child: Column(children: [
        _rail(Icons.chat_bubble_outline, () => _enter(c, ref)),
        _rail(Icons.card_giftcard, () => _enter(c, ref)),
        _rail(Icons.share, () {}),
      ])),
      Positioned(left: 12, right: 70, bottom: 24, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(room.title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('اسحب أعلى/أسفل لتغيير الغرفة • يمين/يسار لتغيير الفئة',
          style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ])),
    ]);
  }
  Widget _rail(IconData i, VoidCallback f) => Padding(padding: const EdgeInsets.only(bottom: 16),
    child: IconButton(onPressed: f, icon: Icon(i, color: Colors.white, size: 28)));
}
