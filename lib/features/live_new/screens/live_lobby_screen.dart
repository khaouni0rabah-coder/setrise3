import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_permission_gate.dart';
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
        LiveMode.audio || LiveMode.multiGuest || LiveMode.virtual => LiveTheme.stageAudio,
        LiveMode.game => LiveTheme.stageGame,
        LiveMode.camera => LiveTheme.stageVideo,
      };

  void _sheet(Widget Function(BuildContext, WidgetRef) b) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Consumer(builder: (ctx, r, __) => b(ctx, r)));

  void _openSettings() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'اعدادات', child: Column(children: [
        SheetRow('تبديل', toggle: s.settings.flip,
            onToggle: (v) => c.setSetting(s.settings.copy(flip: v))),
        SheetRow('عكس', toggle: s.settings.mirror,
            onToggle: (v) => c.setSetting(s.settings.copy(mirror: v))),
        SheetRow('ضوء الإضاءة', value: s.settings.fillLight ? 'تشغيل' : 'ايقاف',
            onTap: c.toggleFillLight),
        SheetRow('عرض الأماكن المتاحة', toggle: s.settings.showEmptySeats,
            onToggle: (v) => c.setSetting(s.settings.copy(showEmptySeats: v))),
        const Divider(height: 1, color: LiveTheme.hair),
        SheetRow('الكلمات المحظورة', value: '${s.blockedWords.length}', onTap: () {}),
        SheetRow('جدول البث', onTap: () {}),
        const Divider(height: 1, color: LiveTheme.hair),
        SheetRow('الأحداث', onTap: () {}),
        SheetRow('مركز المبدعين', onTap: () {}),
      ]));
    });
  }

  void _openSeatCount() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(
        title: 'عدد الضيوف',
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final n in [4, 6, 9, 12])
                InkWell(
                  onTap: () { c.setSeatCount(n); Navigator.pop(ctx); },
                  borderRadius: BorderRadius.circular(LiveTheme.rPill),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: LiveTheme.chip,
                      borderRadius: BorderRadius.circular(LiveTheme.rPill),
                      border: Border.all(
                          width: 2,
                          color: s.seatCount == n ? LiveTheme.ctaA : Colors.transparent),
                    ),
                    child: Row(children: [
                      const Icon(Icons.weekend, size: 18, color: LiveTheme.sheetInk),
                      const SizedBox(width: 6),
                      Text('$n', style: LiveTheme.t(ctx, 15, FontWeight.w700, LiveTheme.sheetInk)),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  void _openLayout() {
    final c = ref.read(liveControllerProvider.notifier);
    _sheet((ctx, r) {
      final s = r.watch(liveControllerProvider);
      return LiveSheet(title: 'التصميم', child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kLayouts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => InkWell(
                onTap: () => c.setLayout(i),
                child: Container(
                  width: 96,
                  decoration: BoxDecoration(
                    color: LiveTheme.chip,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        width: 2,
                        color: s.layoutIndex == i ? LiveTheme.sheetInk : Colors.transparent),
                  ),
                  child: Center(
                    child: Text(kLayouts[i],
                        textAlign: TextAlign.center,
                        style: LiveTheme.t(ctx, 10, FontWeight.w600, LiveTheme.sheetInk)),
                  ),
                ),
              ),
            ),
          ),
        ),
        SheetRow('عرض الأماكن المتاحة', toggle: s.settings.showEmptySeats,
            onToggle: (v) => c.setSetting(s.settings.copy(showEmptySeats: v))),
      ]));
    });
  }

  void _start() {
    ref.read(liveControllerProvider.notifier).startLive();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const LiveRoomScreen()));
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    return LivePermissionGate(
      child: Scaffold(
        backgroundColor: LiveTheme.canvas,
        body: Container(
          decoration: BoxDecoration(gradient: _bg),
          child: SafeArea(
            child: Column(children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.maybePop(c),
                  icon: const Icon(Icons.close, color: LiveTheme.onMedia),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LiveTheme.scrim,
                  borderRadius: BorderRadius.circular(LiveTheme.rCard),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _title,
                        onChanged: ctl.setTitle,
                        style: LiveTheme.t(c, 18, FontWeight.w600, LiveTheme.onMedia),
                        decoration: InputDecoration(
                          hintText: 'أضف عنوان للدردشة',
                          hintStyle: LiveTheme.t(c, 18, FontWeight.w500, LiveTheme.onMediaSub),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: LiveTheme.surfaceRaised,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: LiveTheme.outline),
                      ),
                      child: const Icon(Icons.image_outlined, color: LiveTheme.onMediaSub),
                    ),
                  ]),
                  const Divider(color: LiveTheme.outline),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final cat in kCategories)
                        InkWell(
                          onTap: () => ctl.setCategory(cat),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: LiveTheme.surfaceRaised,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                width: 1.5,
                                color: s.category == cat
                                    ? LiveTheme.textPrimary
                                    : LiveTheme.outline,
                              ),
                            ),
                            child: Text(cat,
                                style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.onMedia)),
                          ),
                        ),
                    ],
                  ),
                ]),
              ),
              const Spacer(),
              if (s.mode == LiveMode.game && !_gameConsent)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('بعد بدء البث المباشر، سيرى المشاهدون شاشة هاتفك.',
                      textAlign: TextAlign.center,
                      style: LiveTheme.t(c, 14, FontWeight.w500, LiveTheme.onMediaSub)),
                ),
              AnimatedSize(
                duration: LiveTheme.sheetMotion,
                curve: LiveTheme.curve,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      ToolItem(Icons.cameraswitch, 'تبديل', ctl.flipCamera),
                      ToolItem(Icons.auto_fix_high, 'تجميل', () {}),
                      ToolItem(Icons.star_outline, 'سحر', () {}, dot: true),
                      ToolItem(Icons.school_outlined, 'الأكاديمية', () {}),
                      ToolItem(s.toolsExpanded ? Icons.expand_more : Icons.expand_less,
                          s.toolsExpanded ? 'إغلاق' : 'تكبير', ctl.toggleTools),
                    ]),
                    if (s.toolsExpanded)
                      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                        ToolItem(Icons.videocam_off_outlined, 'الكاميرا', ctl.toggleHostCam),
                        ToolItem(Icons.highlight_outlined, 'ضوء الإضاءة', ctl.toggleFillLight),
                        ToolItem(Icons.event_outlined, 'الأحداث', () {}),
                        ToolItem(Icons.share_outlined, 'مشاركة', () {}),
                        ToolItem(Icons.settings_outlined, 'اعدادات', _openSettings),
                      ]),
                  ]),
                ),
              ),
              if (s.mode == LiveMode.multiGuest)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    ToolItem(Icons.weekend_outlined, 'المقاعد', _openSeatCount),
                    ToolItem(Icons.dashboard_outlined, 'مظهر', _openLayout),
                  ]),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: LiveButton(
                    label: s.mode == LiveMode.game && !_gameConsent
                        ? 'موافق'
                        : 'بدء البث المباشر',
                    onTap: () {
                      if (s.mode == LiveMode.game && !_gameConsent) {
                        setState(() => _gameConsent = true);
                        return;
                      }
                      _start();
                    },
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final m in LiveMode.values)
                      InkWell(
                        onTap: () => ctl.setMode(m),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text(kModesLabels[m]!,
                                style: LiveTheme.t(c, 14,
                                    s.mode == m ? FontWeight.w800 : FontWeight.w500,
                                    s.mode == m ? LiveTheme.onMedia : LiveTheme.onMediaSub)),
                            if (s.mode == m)
                              const CircleAvatar(radius: 3, backgroundColor: LiveTheme.onMedia),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ]),
          ),
        ),
      ),
    );
  }
}
