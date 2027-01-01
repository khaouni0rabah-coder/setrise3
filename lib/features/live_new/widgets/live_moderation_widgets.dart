import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../models/live_moderation_models.dart';
import '../theme/live_theme.dart';
import 'live_widgets.dart';

/// شارة دور فوق أي سطح: scrim + حد، لا رمز نص كخلفية.
class RoleBadge extends StatelessWidget {
  final LiveRole role;
  const RoleBadge(this.role, {super.key});
  @override
  Widget build(BuildContext c) => Semantics(
        container: true,
        label: roleLabel(role),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: LiveTheme.scrim,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: LiveTheme.outline),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                role == LiveRole.host
                    ? Icons.star
                    : role == LiveRole.moderator
                        ? Icons.shield
                        : Icons.person,
                size: 12,
                color: LiveTheme.onMedia),
            const SizedBox(width: 4),
            Text(roleLabel(role),
                style: LiveTheme.t(c, 10, FontWeight.w700, LiveTheme.onMedia)),
          ]),
        ),
      );
}

class PinnedAnnouncementBanner extends ConsumerWidget {
  const PinnedAnnouncementBanner({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    // اشتقاق ضيق: لا إعادة بناء عند كل حدث دردشة/هدية.
    final text = ref.watch(liveControllerProvider.select((s) => s.pinnedAnnouncement));
    final canUnpin = ref.watch(liveControllerProvider.select((s) => s.permissions.pin));
    if (text == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: LiveTheme.scrim, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.push_pin, size: 14, color: LiveTheme.onMedia),
        const SizedBox(width: 8),
        Expanded(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.onMedia))),
        if (canUnpin)
          IconButton(tooltip: 'إلغاء التثبيت', visualDensity: VisualDensity.compact,
              onPressed: ref.read(liveControllerProvider.notifier).clearPin,
              icon: const Icon(Icons.close, size: 14, color: LiveTheme.onMedia)),
      ]),
    );
  }
}

/// لوحة إجراءات على مستخدم، مبنية على الصلاحيات الفعلية.
class ModUserSheet extends ConsumerWidget {
  final LiveUser user;
  const ModUserSheet(this.user, {super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    final p = s.permissions;
    final isMuted = s.muted.any((u) => u.id == user.id);
    final isBlocked = s.blocked.any((u) => u.id == user.id);
    final isMod = s.moderators.any((u) => u.id == user.id);
    void done() => Navigator.pop(c);
    return LiveSheet(title: user.name, child: Column(children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(children: [
          RoleBadge(s.role),
          if (isMuted) ...[
            const SizedBox(width: 8),
            Text('مكتوم', style: LiveTheme.t(c, 12, FontWeight.w700, LiveTheme.danger)),
          ],
          if (isBlocked) ...[
            const SizedBox(width: 8),
            Text('محظور', style: LiveTheme.t(c, 12, FontWeight.w700, LiveTheme.danger)),
          ],
          if (isMod) ...[
            const SizedBox(width: 8),
            Text('مشرف', style: LiveTheme.t(c, 12, FontWeight.w700, LiveTheme.sheetInk)),
          ],
        ])),
      if (p.mute && !isMuted) ...[
        SheetRow('كتم 60 ثانية', onTap: () { ctl.muteUser(user, seconds: 60); done(); }),
        SheetRow('كتم 5 دقائق', onTap: () { ctl.muteUser(user, seconds: 300); done(); }),
        SheetRow('كتم دائم', onTap: () { ctl.muteUser(user); done(); }),
      ],
      if (p.mute && isMuted) SheetRow('إلغاء الكتم', onTap: () { ctl.unmuteUser(user); done(); }),
      if (p.kick) SheetRow('طرد من الغرفة', onTap: () { ctl.kickUser(user); done(); }),
      if (p.block && !isBlocked) SheetRow('حظر', onTap: () { ctl.blockUser(user); done(); }),
      if (p.block && isBlocked) SheetRow('إلغاء الحظر', onTap: () { ctl.unblockUser(user); done(); }),
      if (p.assignModerators && !isMod)
        SheetRow('تعيين مشرفاً', onTap: () { ctl.assignModerator(user); done(); }),
      if (p.assignModerators && isMod)
        SheetRow('سحب الإشراف', onTap: () { ctl.revokeModerator(user); done(); }),
      if (p.manageSeats)
        SheetRow('دعوة إلى مقعد', onTap: () { ctl.inviteViewerToSeat(user); done(); }),
      SheetRow('الإبلاغ عن المستخدم', onTap: () { ctl.reportUser(user); done(); }),
      if (!p.mute && !p.kick)
        Padding(padding: const EdgeInsets.all(16),
          child: Text('دورك الحالي لا يملك صلاحيات إشراف على المستخدمين.',
              style: LiveTheme.t(c, 12, FontWeight.w500, LiveTheme.sheetSub))),
    ]));
  }
}

class ModLogSheet extends ConsumerWidget {
  const ModLogSheet({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final log = ref.watch(liveControllerProvider.select((s) => s.modLog)).reversed.toList();
    return LiveSheet(title: 'سجل الإجراءات (${log.length})', child: log.isEmpty
      ? Padding(padding: const EdgeInsets.all(24),
          child: Text('لا إجراءات إشرافية بعد.', style: LiveTheme.t(c, 13, FontWeight.w500, LiveTheme.sheetSub)))
      : Column(children: [
          for (final e in log)
            ListTile(dense: true,
              leading: Icon(modActionIcon(e.kind), color: LiveTheme.sheetInk, size: 20),
              title: Text('${modActionLabel(e.kind)} — ${e.targetName}',
                  style: LiveTheme.t(c, 13, FontWeight.w600, LiveTheme.sheetInk)),
              subtitle: Text('${e.actorName}${e.reason == null ? '' : ' • ${e.reason}'}',
                  style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.sheetSub))),
        ]));
  }
}

class ReportsSheet extends ConsumerWidget {
  const ReportsSheet({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    final open = s.reports.where((r) => r.status == ReportStatus.open).toList();
    return LiveSheet(title: 'البلاغات (${open.length})', child: open.isEmpty
      ? Padding(padding: const EdgeInsets.all(24),
          child: Text('لا بلاغات مفتوحة.', style: LiveTheme.t(c, 13, FontWeight.w500, LiveTheme.sheetSub)))
      : Column(children: [
          for (final r in open)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.targetName, style: LiveTheme.t(c, 14, FontWeight.w700, LiveTheme.sheetInk)),
                Text('${r.reason} • بواسطة ${r.reporterName}',
                    style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.sheetSub)),
                const SizedBox(height: 8),
                Row(children: [
                  LiveButton(label: 'معالجة', primary: false, onTap: () => ctl.resolveReport(r.id)),
                  const SizedBox(width: 8),
                  LiveButton(label: 'تجاهل', primary: false, onTap: () => ctl.dismissReport(r.id)),
                ]),
              ])),
        ]));
  }
}

class BlockedWordsSheet extends ConsumerStatefulWidget {
  const BlockedWordsSheet({super.key});
  @override
  ConsumerState<BlockedWordsSheet> createState() => _BlockedWordsState();
}
class _BlockedWordsState extends ConsumerState<BlockedWordsSheet> {
  final _t = TextEditingController();
  @override
  void dispose() { _t.dispose(); super.dispose(); }
  void _add() {
    final ok = ref.read(liveControllerProvider.notifier).addBlockedWord(_t.text);
    if (ok) { _t.clear(); } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('كلمة مكررة أو فارغة، أو لا تملك الصلاحية')));
    }
  }
  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    return LiveSheet(title: 'الكلمات المحظورة (${s.blockedWords.length})', child: Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: Row(children: [
        Expanded(child: TextField(controller: _t, onSubmitted: (_) => _add(),
          decoration: InputDecoration(hintText: 'أضف كلمة', filled: true, fillColor: LiveTheme.chip,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)))),
        const SizedBox(width: 8),
        LiveButton(label: 'إضافة', primary: false, onTap: _add),
      ])),
      if (s.blockedWords.isEmpty)
        Padding(padding: const EdgeInsets.all(16),
          child: Text('لا كلمات محظورة — الإرسال غير مقيّد.',
              style: LiveTheme.t(c, 12, FontWeight.w500, LiveTheme.sheetSub)))
      else
        for (final w in s.blockedWords)
          ListTile(dense: true, title: Text(w),
            trailing: IconButton(tooltip: 'إزالة', onPressed: () => ctl.removeBlockedWord(w),
                icon: const Icon(Icons.delete_outline, color: LiveTheme.danger))),
    ]));
  }
}

class PinAnnouncementSheet extends ConsumerStatefulWidget {
  const PinAnnouncementSheet({super.key});
  @override
  ConsumerState<PinAnnouncementSheet> createState() => _PinState();
}
class _PinState extends ConsumerState<PinAnnouncementSheet> {
  final _t = TextEditingController();
  @override
  void dispose() { _t.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext c) => LiveSheet(title: 'تثبيت إعلان', child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      TextField(controller: _t, maxLines: 2,
        decoration: InputDecoration(hintText: 'نص الإعلان للمشاهدين',
          filled: true, fillColor: LiveTheme.chip,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
      const SizedBox(height: 12),
      LiveButton(label: 'تثبيت', onLight: true, onTap: () {
        if (ref.read(liveControllerProvider.notifier).pinAnnouncement(_t.text)) Navigator.pop(c);
      }),
    ]),
  ));
}
