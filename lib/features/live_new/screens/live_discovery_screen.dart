import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_discovery_controller.dart';
import '../models/live_discovery_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_widgets.dart';
import 'live_feed_screen.dart';
import 'live_lobby_screen.dart';
import 'live_private_directory_screen.dart';

class LiveDiscoveryScreen extends ConsumerStatefulWidget {
  const LiveDiscoveryScreen({super.key});
  @override
  ConsumerState<LiveDiscoveryScreen> createState() => _LiveDiscoveryScreenState();
}

class _LiveDiscoveryScreenState extends ConsumerState<LiveDiscoveryScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        ref.read(liveDiscoveryProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() { _scroll.dispose(); super.dispose(); }

  void _sheet(Widget w) => showModalBottomSheet(
      context: context, isScrollControlled: true,
      backgroundColor: Colors.transparent, builder: (_) => w);

  void _openSearch() {
    final ctl = ref.read(liveDiscoveryProvider.notifier);
    _sheet(Consumer(builder: (ctx, r, __) {
      final s = r.watch(liveDiscoveryProvider);
      return LiveSheet(title: 'بحث', child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            autofocus: true,
            onChanged: ctl.search,
            style: LiveTheme.t(ctx, 14, FontWeight.w500, LiveTheme.sheetInk),
            decoration: InputDecoration(
              hintText: 'ابحث عن غرفة أو مضيف',
              hintStyle: LiveTheme.t(ctx, 14, FontWeight.w500, LiveTheme.sheetSub),
              filled: true, fillColor: LiveTheme.chip,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
        ),
        if (s.rooms.isEmpty)
          Padding(padding: const EdgeInsets.all(24),
            child: Text('لا نتائج مطابقة.',
                style: LiveTheme.t(ctx, 13, FontWeight.w500, LiveTheme.sheetSub)))
        else
          for (final room in s.rooms)
            ListTile(
              dense: true,
              title: Text(room.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: LiveTheme.t(ctx, 14, FontWeight.w600, LiveTheme.sheetInk)),
              subtitle: Text(room.hostName,
                  style: LiveTheme.t(ctx, 12, FontWeight.w500, LiveTheme.sheetSub)),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) =>
                    LiveFeedScreen(category: room.category, initialId: room.id)));
              },
            ),
      ]));
    }));
  }

  void _openAlerts() => _sheet(LiveSheet(title: 'التنبيهات', child: Padding(
    padding: const EdgeInsets.all(24),
    child: Text('لا توجد تنبيهات جديدة الآن.',
        style: LiveTheme.t(context, 13, FontWeight.w500, LiveTheme.sheetSub)))));

  Future<void> _share() async {
    await Clipboard.setData(const ClipboardData(text: 'https://setrise.app/live'));
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم نسخ رابط البث')));
    }
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveDiscoveryProvider);
    final ctl = ref.read(liveDiscoveryProvider.notifier);
    return Scaffold(
      backgroundColor: LiveTheme.canvas,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: LiveTheme.actionPrimary,
        foregroundColor: LiveTheme.onActionPrimary,
        onPressed: () => Navigator.push(c,
            MaterialPageRoute(builder: (_) => const LiveLobbyScreen())),
        icon: const Icon(Icons.videocam), label: const Text('ابدأ بث'),
      ),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 4), child: Row(children: [
          IconButton(tooltip: 'التنبيهات', onPressed: _openAlerts,
              icon: const Icon(Icons.notifications_none, color: LiveTheme.onMedia)),
          IconButton(tooltip: 'بحث', onPressed: _openSearch,
              icon: const Icon(Icons.search, color: LiveTheme.onMedia)),
          IconButton(tooltip: 'مشاركة', onPressed: _share,
              icon: const Icon(Icons.share, color: LiveTheme.onMedia)),
          IconButton(tooltip: 'البث الخاص',
              onPressed: () => Navigator.push(c, MaterialPageRoute(
                  builder: (_) => const LivePrivateDirectoryScreen())),
              icon: const Icon(Icons.lock_outline, color: LiveTheme.onMedia)),
          Expanded(child: SizedBox(height: 40, child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final cat in kLiveCategories)
                InkWell(
                  onTap: () => ctl.load(cat, refresh: true),
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(cat, style: LiveTheme.t(c, 14,
                          s.category == cat ? FontWeight.w800 : FontWeight.w500,
                          s.category == cat ? LiveTheme.onMedia : LiveTheme.onMediaSub)),
                      if (s.category == cat)
                        Container(height: 2, width: 24, color: LiveTheme.onMedia),
                    ])),
                ),
            ],
          ))),
        ])),
        Expanded(child: RefreshIndicator(
          onRefresh: () => ctl.load(s.category, refresh: true),
          child: s.loading
            ? const Center(child: CircularProgressIndicator(color: LiveTheme.onMedia))
            : s.error
              ? Center(child: TextButton(
                  onPressed: () => ctl.load(s.category, refresh: true),
                  child: Text('إعادة المحاولة',
                      style: LiveTheme.t(c, 14, FontWeight.w700, LiveTheme.onMedia))))
              : s.rooms.isEmpty
                ? ListView(children: [
                    Padding(padding: const EdgeInsets.all(48),
                      child: Center(child: Text('لا نتائج مطابقة.',
                          style: LiveTheme.t(c, 14, FontWeight.w600, LiveTheme.onMediaSub)))),
                  ])
                : GridView.builder(
                    controller: _scroll, padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, mainAxisSpacing: 12,
                      crossAxisSpacing: 12, childAspectRatio: .68),
                    itemCount: s.rooms.length + (s.hasMore ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i >= s.rooms.length) {
                        return const Center(child: Padding(padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(color: LiveTheme.onMedia)));
                      }
                      final r = s.rooms[i];
                      return _RoomCard(room: r, onTap: () => Navigator.push(c,
                        MaterialPageRoute(builder: (_) =>
                            LiveFeedScreen(category: r.category, initialId: r.id))));
                    }),
        )),
      ])),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final LiveRoom room;
  final VoidCallback onTap;
  const _RoomCard({required this.room, required this.onTap});

  @override
  Widget build(BuildContext c) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(LiveTheme.rCard),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(LiveTheme.rCard),
      child: Stack(fit: StackFit.expand, children: [
        Container(
          color: LiveTheme.surface,
          child: ExcludeSemantics(
            child: Center(child: Text(room.hostName[0],
                style: LiveTheme.t(c, 64, FontWeight.w800, LiveTheme.textDisabled))),
          ),
        ),
        const DecoratedBox(decoration: BoxDecoration(gradient: LiveTheme.mediaScrim)),
        Positioned(top: 8, right: 8, child: Row(children: [
          const Icon(Icons.person, size: 14, color: LiveTheme.onMediaSub),
          const SizedBox(width: 4),
          Text('${room.viewers}',
              style: LiveTheme.t(c, 12, FontWeight.w700, LiveTheme.onMedia)),
        ])),
        Positioned(top: 8, left: 8, child: Row(children: [
          Icon(roomTypeIcon(room.type), size: 14, color: LiveTheme.onMedia),
          const SizedBox(width: 4),
          Text(roomTypeLabel(room.type),
              style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.onMediaSub)),
        ])),
        if (room.badge != null)
          Positioned(bottom: 40, left: 8, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: LiveTheme.scrim,
                borderRadius: BorderRadius.circular(8)),
            child: Text(room.badge!,
                style: LiveTheme.t(c, 10, FontWeight.w700, LiveTheme.onMedia)))),
        Positioned(bottom: 8, left: 8, right: 8,
          child: Text(room.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: LiveTheme.t(c, 13, FontWeight.w600, LiveTheme.onMedia))),
      ]),
    ),
  );
}
