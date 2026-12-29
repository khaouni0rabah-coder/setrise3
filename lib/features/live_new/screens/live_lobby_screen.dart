import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_widgets.dart';
import 'live_room_screen.dart';

class LiveLobbyScreen extends ConsumerStatefulWidget {
  const LiveLobbyScreen({super.key});
  @override
  ConsumerState<LiveLobbyScreen> createState() => _LiveLobbyScreenState();
}

class _LiveLobbyScreenState extends ConsumerState<LiveLobbyScreen> {
  final _title = TextEditingController();
  bool _gameConsent = false;

  @override
  void dispose() { _title.dispose(); super.dispose(); }

  LinearGradient get _bg => switch (ref.read(liveControllerProvider).mode) {
        LiveMode.audio || LiveMode.multiGuest || LiveMode.virtual => LiveTheme.purple,
        LiveMode.game => LiveTheme.teal,
        LiveMode.camera => LiveTheme.red,
      };

  void _openSettings() {
    final c = ref.read(liveControllerProvider.notifier);
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => Consumer(builder: (ctx, r, __) {
        final s = r.watch(liveControllerProvider);
        return LiveSheet(title: 'اعدادات', child: Column(children: [
          SheetRow('تبديل', toggle: s.settings.flip,
              onToggle: (v) => c.setSetting(s.settings.copy(flip: v))),
          SheetRow('عكس', toggle: s.settings.mirror,
              onToggle: (v) => c.setSetting(s.settings.copy(mirror: v))),
          SheetRow('ضوء الإضاءة', value: s.settings.fillLight ? 'تشغيل' : 'ايقاف',
              onTap: () => c.setSetting(s.settings.copy(fillLight: !s.settings.fillLight))),
          SheetRow('عرض الأماكن المتاحة', toggle: s.settings.showEmptySeats,
              onToggle: (v) => c.setSetting(s.settings.copy(showEmptySeats: v))),
          const Divider(height: 1, color: LiveTheme.hair),
          SheetRow('الكلمات المحظورة', value: '0', onTap: () {}),
          SheetRow('جدول البث', onTap: () {}),
          const Divider(height: 1, color: LiveTheme.hair),
          SheetRow('الأحداث', onTap: () {}),
          SheetRow('مركز المبدعين', onTap: () {}),
        ]));
      }),
    );
  }

  void _openSeatCount() {
    final c = ref.read(liveControllerProvider.notifier);
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent,
      builder: (_) => Consumer(builder: (ctx, r, __) {
        final s = r.watch(liveControllerProvider);
        return LiveSheet(title: 'عدد الضيوف', child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [4, 6, 9, 12].map((n) => InkWell(
              onTap: () { c.setSeatCount(n); Navigator.pop(ctx); },
              borderRadius: BorderRadius.circular(LiveTheme.rPill),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: LiveTheme.chip, borderRadius: BorderRadius.circular(LiveTheme.rPill),
                  border: Border.all(color: s.seatCount == n ? LiveTheme.ctaA : Colors.transparent, width: 2)),
                child: Row(children: [const Icon(Icons.weekend, size: 18), const SizedBox(width: 6),
                  Text('$n', style: LiveTheme.t(ctx, 15, FontWeight.w700, LiveTheme.sheetInk))]),
              ),
            )).toList()),
        ));
      }),
    );
  }

  void _openLayout() {
    final c = ref.read(liveControllerProvider.notifier);
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => Consumer(builder: (ctx, r, __) {
        final s = r.watch(liveControllerProvider);
        return LiveSheet(title: 'التصميم', child: Column(children: [
          Padding(padding: const EdgeInsets.all(16),
            child: SizedBox(height: 120, child: ListView.separated(
              scrollDirection: Axis.horizontal, itemCount: kLayouts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => InkWell(
                onTap: () => c.setLayout(i),
                child: Container(width: 90,
                  decoration: BoxDecoration(color: LiveTheme.chip,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: s.layoutIndex == i ? LiveTheme.sheetInk : Colors.transparent, width: 2)),
                  child: Center(child: Text(kLayouts[i], textAlign: TextAlign.center,
                    style: LiveTheme.t(ctx, 10, FontWeight.w600, LiveTheme.sheetInk)))),
              ),
            ))),
          SheetRow('عرض الأماكن المتاحة', toggle: s.settings.showEmptySeats,
              onToggle: (v) => c.setSetting(s.settings.copy(showEmptySeats: v))),
        ]));
      }),
    );
  }

  void _start() {
    ref.read(liveControllerProvider.notifier).startLive();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LiveRoomScreen()));
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    final isVideo = s.mode == LiveMode.camera;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: _bg),
        child: SafeArea(child: Column(children: [
          Align(alignment: AlignmentDirectional.centerStart,
            child: IconButton(onPressed: () => Navigator.maybePop(c),
                icon: const Icon(Icons.close, color: Colors.white))),
          // بطاقة العنوان/الغلاف/الفئات
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.black.withOpacity(.28),
                borderRadius: BorderRadius.circular(LiveTheme.rCard)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: TextField(controller: _title,
                  onChanged: ctl.setTitle,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  decoration: const InputDecoration(hintText: 'أضف عنوان للدردشة',
                    hintStyle: TextStyle(color: Colors.white60), border: InputBorder.none))),
                Container(width: 64, height: 64,
                  decoration: BoxDecoration(color: Colors.white24,
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.image, color: Colors.white70)),
              ]),
              const Divider(color: Colors.white24),
              Wrap(spacing: 8, runSpacing: 8, children: kCategories.map((cat) => InkWell(
                onTap: () => ctl.setCategory(cat),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: s.category == cat ? Colors.white : Colors.transparent)),
                  child: Text(cat, style: LiveTheme.t(c, 12, FontWeight.w600, Colors.white))),
              )).toList()),
            ]),
          ),
          const Spacer(),
          if (s.mode == LiveMode.game && !_gameConsent)
            Padding(padding: const EdgeInsets.all(24),
              child: Text('بعد بدء البث المباشر، سيرى المشاهدون شاشة هاتفك.',
                textAlign: TextAlign.center,
                style: LiveTheme.t(c, 14, FontWeight.w500, Colors.white70))),
          // شبكة الأدوات (طي/توسيع)
          AnimatedSize(duration: LiveTheme.sheetDur, curve: LiveTheme.curve,
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  ToolItem(Icons.cameraswitch, 'تبديل', () {}),
                  ToolItem(Icons.auto_fix_high, 'تجميل', () {}),
                  ToolItem(Icons.star, 'سحر', () {}, dot: true),
                  ToolItem(Icons.school, 'الأكاديمية', () {}),
                  ToolItem(s.toolsExpanded ? Icons.expand_more : Icons.expand_less,
                      s.toolsExpanded ? 'إغلاق' : 'تكبير', ctl.toggleTools),
                ]),
                if (s.toolsExpanded) Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  ToolItem(Icons.videocam_off, 'الكاميرا', () {}),
                  ToolItem(Icons.highlight, 'ضوء الإضاءة', () {}),
                  ToolItem(Icons.event, 'الأحداث', () {}),
                  ToolItem(Icons.share, 'مشاركة', () {}),
                  ToolItem(Icons.settings, 'اعدادات', _openSettings),
                ]),
              ]))),
          if (s.mode == LiveMode.multiGuest)
            Padding(padding: const EdgeInsets.only(top: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                ToolItem(Icons.weekend, 'المقاعد', _openSeatCount),
                ToolItem(Icons.dashboard, 'مظهر', _openLayout),
              ])),
          Padding(padding: const EdgeInsets.all(16),
            child: SizedBox(width: double.infinity,
              child: LiveButton(
                label: s.mode == LiveMode.game && !_gameConsent ? 'موافق' : 'بدء البث المباشر',
                onTap: () {
                  if (s.mode == LiveMode.game && !_gameConsent) { setState(() => _gameConsent = true); return; }
                  _start();
                }))),
          // شريط الأوضاع
          SizedBox(height: 44, child: ListView(
            scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12),
            children: LiveMode.values.map((m) => InkWell(
              onTap: () => ctl.setMode(m),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(kModesLabels[m]!, style: LiveTheme.t(c, 14,
                      s.mode == m ? FontWeight.w800 : FontWeight.w500,
                      s.mode == m ? Colors.white : Colors.white60)),
                  if (s.mode == m) const CircleAvatar(radius: 3, backgroundColor: Colors.white),
                ])),
            )).toList())),
          const SizedBox(height: 8),
        ])),
      ),
    );
  }
}
