// §13 Sectioned List Rows — every Date capability reachable from the profile.
import 'package:flutter/material.dart';

import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../../../core/theme/aurora/av_ui.dart';
import '../core/date_models.dart';
import '../core/date_store.dart';
import 'edit_profile_screen.dart';
import 'extras_screen.dart';
import 'sheets.dart';
import '../screens/date_all_screen.dart';

class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});
  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final DateStore _s = DateStore.I;

  @override
  void initState() { super.initState(); _s.addListener(_r); }
  void _r() { if (mounted) setState(() {}); }
  @override
  void dispose() { _s.removeListener(_r); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final me = _s.me;
    final pct = me.completeness;

    return SafeArea(
      bottom: false,
      child: AvScrollbar(
        child: ListView(padding: const EdgeInsets.only(bottom: 120), children: [
          Padding(
            padding: const EdgeInsets.all(AvSpace.s16),
            child: Row(children: [
              SizedBox(width: 84, height: 84,
                child: ClipOval(child: AvMedia(
                    seed: 'me_${me.cover}', glyph: me.cover, glyphSize: 40))),
              const SizedBox(width: AvSpace.s16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text('${me.name}، ${me.age}',
                      overflow: TextOverflow.ellipsis,
                      style: AvText.titleLarge.copyWith(color: c.textPrimary))),
                  if (me.verified) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.verified, size: 18, color: c.secondary),
                  ],
                ]),
                const SizedBox(height: 4),
                Text('${me.flag} ${me.city} • ${me.goal}',
                    style: AvText.caption.copyWith(color: c.textSecondary)),
                const SizedBox(height: AvSpace.s8),
                ClipRRect(borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(value: pct / 100, minHeight: 6,
                    backgroundColor: c.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation(pct >= 80 ? c.success : c.warning))),
                const SizedBox(height: 4),
                Text('اكتمال البروفايل $pct٪',
                    style: AvText.overline.copyWith(color: c.textSecondary)),
              ])),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              _stat(c, '${_s.liked.length}', 'إعجابات'),
              const SizedBox(width: AvSpace.s12),
              _stat(c, '${_s.matches.length}', 'تطابقات'),
              const SizedBox(width: AvSpace.s12),
              _stat(c, '${_s.liveSessions}', 'مكالمات'),
              const SizedBox(width: AvSpace.s12),
              _stat(c, '${_s.coins}', 'عملات'),
            ]),
          ),
          const SizedBox(height: AvSpace.s16),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AvButton(label: 'تعديل البروفايل', icon: Icons.edit_outlined,
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const EditProfileScreen())))),
          const SizedBox(height: AvSpace.s24),
          AvSection(header: 'الحساب', rows: [
            AvRow(icon: Icons.verified_user_outlined, label: 'توثيق الحساب',
              value: switch (_s.verify) {
                VerifyState.approved => 'موثّق',
                VerifyState.pending => 'قيد المراجعة',
                VerifyState.rejected => 'مرفوض',
                VerifyState.none => 'غير موثّق',
              },
              onTap: () => avSheet(context, title: 'توثيق الحساب',
                  subtitle: 'صورة سيلفي واحدة تكفي', heightFactor: 0.6,
                  child: DateVerifySheet(store: _s))),
            AvRow(icon: Icons.workspace_premium_outlined, label: 'الاشتراك',
              value: _s.tier.label, pinned: _s.tier != DateTier.free,
              onTap: () => avSheet(context, title: 'الاشتراكات',
                  child: DateUpgradeSheet(store: _s))),
            AvRow(icon: Icons.monetization_on_outlined, label: 'العملات والهدايا',
              value: '${_s.coins}',
              onTap: () => avSheet(context, title: 'العملات',
                  subtitle: 'رصيدك ${_s.coins} عملة', heightFactor: 0.55,
                  child: DateGiftSheet(store: _s))),
          ]),
          AvSection(header: 'الاكتشاف', rows: [
            AvRow(icon: Icons.tune, label: 'الفلاتر', value: _s.prefs.summary,
              onTap: () => avSheet(context, title: 'فلاتر الاكتشاف',
                  subtitle: '${_s.deck.length} مطابق', child: DateFiltersSheet(store: _s))),
            AvRow(icon: Icons.flight_takeoff, label: 'Passport — وضع السفر', value: me.city,
              onTap: () => avSheet(context, title: 'Passport',
                  subtitle: 'غيّر مدينتك قبل السفر', heightFactor: 0.6,
                  child: DatePassportSheet(store: _s))),
            AvRow(icon: Icons.bolt, label: 'Boost — 60 عملة',
              value: _s.boostActive ? 'يعمل الآن' : 'غير مفعّل', onTap: _s.activateBoost),
          ]),
          AvSection(header: 'الأمان', rows: [
            AvRow(icon: Icons.shield_outlined, label: 'مركز الأمان',
              value: '${_s.contacts.length} جهة',
              onTap: () => avSheet(context, title: 'مركز الأمان',
                  heightFactor: 0.78, child: DateSafetySheet(store: _s))),
            AvRow(icon: Icons.block, label: 'المحظورون', value: '${_s.blocked.length}',
              onTap: () => avSheet(context, title: 'المحظورون',
                  heightFactor: 0.55, child: DateBlockedSheet(store: _s))),
          ]),
          AvSection(header: 'استكشف أكثر', rows: [
            AvRow(icon: Icons.auto_stories_outlined, label: 'القصص',
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ExtrasScreen(tab: 0)))),
            AvRow(icon: Icons.place_outlined, label: 'أماكن المواعدة',
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ExtrasScreen(tab: 1)))),
            AvRow(icon: Icons.help_outline, label: 'الأسئلة اليومية',
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ExtrasScreen(tab: 2)))),
            AvRow(icon: Icons.apps, label: 'كل شاشات المواعدة',
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DateAllScreen()))),
          ]),
          AvSection(header: 'المظهر', rows: [
            AvRow(icon: Icons.dark_mode_outlined, label: 'الوضع',
              trailing: DropdownButton<ThemeMode>(
                value: _s.themeMode,
                dropdownColor: c.surfaceVariant,
                underline: const SizedBox.shrink(),
                style: AvText.caption.copyWith(color: c.textPrimary),
                items: const [
                  DropdownMenuItem(value: ThemeMode.dark, child: Text('داكن')),
                  DropdownMenuItem(value: ThemeMode.light, child: Text('فاتح')),
                  DropdownMenuItem(value: ThemeMode.system, child: Text('النظام')),
                ],
                onChanged: (m) { if (m != null) _s.setThemeMode(m); },
              )),
          ]),
          AvSection(header: 'إحصاءات اللايف', rows: [
            AvRow(icon: Icons.videocam_outlined, label: 'المكالمات', value: '${_s.liveSessions}'),
            AvRow(icon: Icons.timer_outlined, label: 'مجموع الثواني', value: '${_s.liveSeconds}'),
            AvRow(icon: Icons.favorite_outline, label: 'تطابقات اللايف', value: '${_s.liveMatches}'),
            AvRow(icon: Icons.card_giftcard_outlined, label: 'هدايا مُرسلة', value: '${_s.giftsSent}'),
          ]),
        ]),
      ),
    );
  }

  Widget _stat(AvPalette c, String v, String l) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: c.surface,
            borderRadius: AvRadius.r(AvRadius.shop),
            border: Border.all(color: AvColors.hairline(c))),
          child: Column(children: [
            Text(v, style: AvText.titleMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: 2),
            Text(l, style: AvText.overline.copyWith(color: c.textSecondary)),
          ]),
        ),
      );
}
