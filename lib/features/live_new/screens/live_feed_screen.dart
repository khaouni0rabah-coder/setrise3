import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../controllers/live_discovery_controller.dart';
import '../models/live_discovery_models.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import 'live_viewer_screen.dart';

/// عمودي = تغيير الغرفة، أفقي = تغيير الفئة (تحكيم بالمحور).
class LiveFeedScreen extends ConsumerStatefulWidget {
  final String category;
  final String initialId;
  const LiveFeedScreen({super.key, required this.category, required this.initialId});
  @override
  ConsumerState<LiveFeedScreen> createState() => _LiveFeedScreenState();
}

class _LiveFeedScreenState extends ConsumerState<LiveFeedScreen> {
  late final PageController _cat;
  late final int _initialCat;

  @override
  void initState() {
    super.initState();
    final i = kLiveCategories.indexOf(widget.category);
    _initialCat = i < 0 ? 0 : i;
    _cat = PageController(initialPage: _initialCat);
  }

  @override
  void dispose() {
    _cat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
        backgroundColor: Colors.black,
        body: PageView.builder(
          controller: _cat,
          scrollDirection: Axis.horizontal,
          itemCount: kLiveCategories.length,
          itemBuilder: (_, ci) => _CategoryFeed(
            key: ValueKey('cat-${kLiveCategories[ci]}'),
            category: kLiveCategories[ci],
            initialId: ci == _initialCat ? widget.initialId : null,
          ),
        ),
      );
}

class _CategoryFeed extends ConsumerStatefulWidget {
  final String category;
  final String? initialId;
  const _CategoryFeed({super.key, required this.category, this.initialId});
  @override
  ConsumerState<_CategoryFeed> createState() => _CategoryFeedState();
}

class _CategoryFeedState extends ConsumerState<_CategoryFeed> {
  late final List<LiveRoom> _rooms;
  late final PageController _room;

  @override
  void initState() {
    super.initState();
    _rooms = ref.read(liveDiscoveryRepoProvider).page(widget.category, 0, size: 24);
    final id = widget.initialId;
    final i = id == null ? -1 : _rooms.indexWhere((r) => r.id == id);
    _room = PageController(initialPage: i < 0 ? 0 : i);
  }

  @override
  void dispose() {
    _room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    if (_rooms.isEmpty) {
      return Center(
        child: Text('لا غرف في هذه الفئة الآن.',
            style: LiveTheme.t(c, 14, FontWeight.w600, LiveTheme.sheetSub)),
      );
    }
    return PageView.builder(
      controller: _room,
      scrollDirection: Axis.vertical,
      itemCount: _rooms.length,
      itemBuilder: (_, i) => _FeedPage(key: ValueKey(_rooms[i].id), room: _rooms[i]),
    );
  }
}

class _FeedPage extends ConsumerStatefulWidget {
  final LiveRoom room;
  const _FeedPage({super.key, required this.room});
  @override
  ConsumerState<_FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends ConsumerState<_FeedPage> {
  LiveMode get _mode =>
      widget.room.type == LiveRoomType.audio ? LiveMode.audio : LiveMode.camera;

  void _enter() {
    final r = widget.room;
    ref.read(liveControllerProvider.notifier).joinAsViewer(
        hostName: r.hostName, title: r.title, viewers: r.viewers, mode: _mode);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiveViewerScreen(
            hostName: r.hostName, title: r.title, viewers: r.viewers, mode: _mode),
      ),
    );
  }

  Future<void> _share() async {
    await Clipboard.setData(
        ClipboardData(text: 'https://setrise.app/live/${widget.room.id}'));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('تم نسخ رابط الغرفة')));
  }

  @override
  Widget build(BuildContext c) {
    final room = widget.room;
    final followed =
        ref.watch(liveDiscoveryProvider.select((s) => s.followed.contains(room.hostId)));
    final ctl = ref.read(liveDiscoveryProvider.notifier);

    return Stack(fit: StackFit.expand, children: [
      Container(
        color: LiveTheme.sheetInk,
        child: Center(
          child: Text(room.hostName[0],
              style: const TextStyle(
                  color: Colors.white12, fontSize: 120, fontWeight: FontWeight.w800)),
        ),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black54, Colors.transparent, Colors.black87],
          ),
        ),
      ),
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white24,
              child: Text(room.hostName[0],
                  style: const TextStyle(color: Colors.white)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(room.hostName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
                Text('${room.viewers} مشاهد',
                    style: const TextStyle(color: Colors.white60, fontSize: 11)),
              ]),
            ),
            IconButton(
              tooltip: followed ? 'إلغاء المتابعة' : 'متابعة',
              onPressed: () => ctl.toggleFollow(room.hostId),
              icon: Icon(followed ? Icons.check : Icons.person_add, color: Colors.white),
            ),
            IconButton(
              tooltip: 'رجوع',
              onPressed: () => Navigator.maybePop(c),
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ]),
        ),
      ),
      Positioned(
        right: 12,
        bottom: 120,
        child: Column(children: [
          _rail(Icons.chat_bubble_outline, 'دردشة', _enter),
          _rail(Icons.card_giftcard, 'هدايا', _enter),
          _rail(Icons.share, 'مشاركة', _share),
        ]),
      ),
      Positioned(
        left: 12,
        right: 70,
        bottom: 24,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(room.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          const Text('اسحب أعلى/أسفل لتغيير الغرفة • يمين/يسار لتغيير الفئة',
              style: TextStyle(color: Colors.white38, fontSize: 11)),
        ]),
      ),
    ]);
  }

  Widget _rail(IconData i, String label, VoidCallback f) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: IconButton(
            tooltip: label, onPressed: f, icon: Icon(i, color: Colors.white, size: 28)),
      );
}
