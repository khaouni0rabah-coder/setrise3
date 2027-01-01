import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_access_controller.dart';
import '../controllers/live_controller.dart';
import '../models/live_access_models.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import '../widgets/live_access_widgets.dart';
import '../widgets/live_widgets.dart';
import 'live_private_host_screen.dart';

class LivePrivateSetupScreen extends ConsumerStatefulWidget {
  const LivePrivateSetupScreen({super.key});
  @override
  ConsumerState<LivePrivateSetupScreen> createState() => _State();
}

class _State extends ConsumerState<LivePrivateSetupScreen> {
  final _title = TextEditingController();
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() { _title.dispose(); _search.dispose(); super.dispose(); }

  void _start() {
    ref.read(liveAccessProvider.notifier).startPrivateRoom();
    final a = ref.read(liveAccessProvider);
    ref.read(liveControllerProvider.notifier).setMode(a.kind == PrivateRoomKind.audio ? LiveMode.audio : LiveMode.camera);
    ref.read(liveControllerProvider.notifier).startLive();
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LivePrivateHostScreen()));
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveAccessProvider);
    final ctl = ref.read(liveAccessProvider.notifier);
    final contacts = ref.read(liveAccessRepoProvider).contacts()
        .where((e) => _q.isEmpty || e.name.contains(_q) || e.handle.contains(_q))
        .toList();

    return Scaffold(
      backgroundColor: LiveTheme.sheet,
      appBar: AppBar(
        backgroundColor: LiveTheme.sheet, elevation: 0,
        foregroundColor: LiveTheme.sheetInk,
        title: Text('بث خاص', style: LiveTheme.t(c, 17, FontWeight.w800, LiveTheme.sheetInk)),
      ),
      body: SafeArea(child: ListView(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: TextField(controller: _title, onChanged: ctl.setTitle,
            decoration: InputDecoration(hintText: 'عنوان الغرفة الخاصة',
              filled: true, fillColor: LiveTheme.chip,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none)))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(children: [
            for (final k in PrivateRoomKind.values)
              Expanded(child: InkWell(
                onTap: () => ctl.setKind(k),
                child: Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: LiveTheme.chip,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(width: 2,
                        color: s.kind == k ? LiveTheme.sheetInk : Colors.transparent)),
                  child: Column(children: [
                    Icon(k == PrivateRoomKind.audio ? Icons.graphic_eq : Icons.videocam,
                        color: LiveTheme.sheetInk),
                    const SizedBox(height: 4),
                    Text(k == PrivateRoomKind.audio ? 'صوتي' : 'مرئي',
                        style: LiveTheme.t(c, 12, FontWeight.w700, LiveTheme.sheetInk)),
                  ]),
                ),
              )),
          ])),
        const Divider(color: LiveTheme.hair, height: 24),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('نوع الوصول', style: LiveTheme.t(c, 14, FontWeight.w800, LiveTheme.sheetInk))),
        for (final m in [LiveAccessMode.ticket, LiveAccessMode.invite])
          Semantics(
            selected: s.mode == m,
            inMutuallyExclusiveGroup: true,
            button: true,
            label: accessModeLabel(m),
            child: InkWell(
              onTap: () => ctl.setMode(m),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(children: [
                  Icon(
                    s.mode == m
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: s.mode == m ? LiveTheme.sheetInk : LiveTheme.sheetSub,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(accessModeLabel(m),
                          style: LiveTheme.t(c, 15, FontWeight.w600, LiveTheme.sheetInk)),
                      const SizedBox(height: 2),
                      Text(
                          m == LiveAccessMode.ticket
                              ? 'المشاهد يدفع تذكرة للدخول'
                              : 'أنت تختار من يستطيع الدخول',
                          style: LiveTheme.t(c, 12, FontWeight.w500, LiveTheme.sheetSub)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        if (s.mode == LiveAccessMode.ticket)
          StepperRow(label: 'سعر التذكرة', value: s.price, min: 10, max: 5000,
              step: 10, onChanged: ctl.setPrice),
        StepperRow(label: 'السعة القصوى', value: s.capacity, min: 2, max: 500,
            step: 2, onChanged: ctl.setCapacity),
        const Divider(color: LiveTheme.hair, height: 24),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Expanded(child: Text('المدعوون (${s.invited.length})',
                style: LiveTheme.t(c, 14, FontWeight.w800, LiveTheme.sheetInk))),
            SizedBox(width: 160, child: TextField(controller: _search,
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(hintText: 'بحث', isDense: true,
                filled: true, fillColor: LiveTheme.chip,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none)))),
          ])),
        for (final ct in contacts)
          ContactTile(ct, selected: s.invited.contains(ct.id),
              onTap: () => ctl.toggleInvite(ct.id)),
        const Divider(color: LiveTheme.hair, height: 24),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text('الدفع بالمال الحقيقي: غير متصل — يتطلب متجر تطبيقات/Backend.',
              style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.sheetSub))),
        Padding(padding: const EdgeInsets.all(20),
          child: LiveButton(label: 'بدء البث الخاص', onLight: true, onTap: _start)),
      ])),
    );
  }
}
