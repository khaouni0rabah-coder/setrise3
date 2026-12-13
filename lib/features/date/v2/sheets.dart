import 'package:flutter/material.dart';

import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../../../core/theme/aurora/av_ui.dart';
import '../core/date_models.dart';
import '../core/date_seed.dart';
import '../core/date_store.dart';

class DateFiltersSheet extends StatelessWidget {
  final DateStore store;
  const DateFiltersSheet({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) {
        // Read preferences inside the builder so every interaction starts
        // from the latest value instead of a stale snapshot captured at build.
        final p = store.prefs;
        return AvScrollbar(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            _h(c, 'أرني'),
            Wrap(spacing: 8, children: DateSeek.values.map((s) => AvChipPick(
                label: s.label, selected: p.seek == s,
                onTap: () => store.setPrefs(store.prefs.copyWith(seek: s)))).toList()),
            _h(c, 'العمر: ${p.minAge} — ${p.maxAge}'),
            RangeSlider(
              values: RangeValues(p.minAge.toDouble(), p.maxAge.toDouble()),
              min: 18, max: 60, divisions: 42,
              activeColor: c.primary, inactiveColor: c.divider,
              labels: RangeLabels('${p.minAge}', '${p.maxAge}'),
              onChanged: (v) {
                // Keep a minimum 2-year interval without ever exceeding
                // the RangeSlider's declared bounds.
                final lo = v.start.round().clamp(18, 58).toInt();
                final hi = v.end.round().clamp(lo + 2, 60).toInt();
                store.setPrefs(store.prefs.copyWith(minAge: lo, maxAge: hi));
              }),
            _h(c, 'المسافة: ${p.global ? 'عالمي' : '${p.maxDistance} كم'}'),
            Slider(value: p.maxDistance.toDouble(), min: 2, max: 100, divisions: 49,
              activeColor: c.primary, inactiveColor: c.divider,
              onChanged: (v) => store.setPrefs(
                  store.prefs.copyWith(maxDistance: v.round()))),
            SwitchListTile(value: p.global, activeColor: c.primary,
              contentPadding: EdgeInsets.zero,
              title: Text('عالمي (Passport)', style: AvText.bodyLarge.copyWith(color: c.textPrimary)),
              subtitle: Text(store.canPassport ? 'مشترك مفعّل' : 'يتطلب Plus',
                  style: AvText.caption.copyWith(color: c.textSecondary)),
              onChanged: (v) {
                if (!store.canPassport) {
                  store.showMessage('Passport لمشتركي Plus وأكثر');
                  return;
                }
                store.setPrefs(store.prefs.copyWith(global: v));
              }),
            SwitchListTile(value: p.verifiedOnly, activeColor: c.primary,
              contentPadding: EdgeInsets.zero,
              title: Text('الموثّقون فقط', style: AvText.bodyLarge.copyWith(color: c.textPrimary)),
              onChanged: (v) => store.setPrefs(
                  store.prefs.copyWith(verifiedOnly: v))),
            _h(c, 'اهتمامات مشتركة'),
            Wrap(spacing: 8, runSpacing: 8, children: dateInterestOptions.map((i) {
              final on = p.interests.contains(i);
              return AvChipPick(label: i, selected: on, onTap: () {
                final next = Set<String>.from(store.prefs.interests);
                if (!next.add(i)) next.remove(i);
                store.setPrefs(store.prefs.copyWith(interests: next));
              });
            }).toList()),
            const SizedBox(height: AvSpace.s20),
            Text('${store.deck.length} شخص مطابق الآن',
                style: AvText.caption.copyWith(color: c.success)),
            const SizedBox(height: AvSpace.s12),
            Row(children: [
              Expanded(child: AvButton(label: 'إعادة ضبط', filled: false,
                  onTap: () => store.setPrefs(const DatePrefs()))),
              const SizedBox(width: AvSpace.s12),
              Expanded(child: AvButton(label: 'تم', onTap: () => Navigator.pop(context))),
            ]),
          ]),
        );
      },
    );
  }

  Widget _h(AvPalette c, String t) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(t, style: AvText.caption.copyWith(color: c.textSecondary)));
}

class DateUpgradeSheet extends StatelessWidget {
  final DateStore store;
  const DateUpgradeSheet({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    const perks = {
      DateTier.plus: ['إعجابات غير محدودة', 'إرجاع (Rewind)', 'Passport', 'بدون إعلانات'],
      DateTier.gold: ['كل مزايا Plus', 'شاهد من أعجب بك', '5 Super Likes يومياً', 'أولوية الظهور'],
      DateTier.platinum: ['كل مزايا Gold', 'رسالة قبل التطابق', 'أعلى أولوية', 'شارة مميزة'],
    };
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) => AvScrollbar(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
          Container(
            padding: const EdgeInsets.all(AvSpace.s12),
            margin: const EdgeInsets.only(bottom: AvSpace.s12),
            decoration: BoxDecoration(
              color: c.warning.withOpacity(0.10),
              borderRadius: AvRadius.r(AvRadius.shop),
              border: Border.all(color: c.warning.withOpacity(0.35)),
            ),
            child: Text(
              'الاشتراكات معروضة للمعاينة فقط. بوابة الدفع غير موصولة، ولن يتم خصم مبلغ أو تفعيل خطة مدفوعة من هذه الشاشة.',
              style: AvText.bodyMedium.copyWith(color: c.textPrimary),
            ),
          ),
          ...[DateTier.plus, DateTier.gold, DateTier.platinum].map((t) {
            final active = store.tier == t;
            return Container(
              margin: const EdgeInsets.only(bottom: AvSpace.s12),
              padding: const EdgeInsets.all(AvSpace.s16),
              decoration: BoxDecoration(
                color: active ? c.surfaceVariant : c.surface,
                borderRadius: AvRadius.r(),
                border: Border.all(color: active ? c.primary : AvColors.hairline(c),
                    width: active ? 1.5 : 1)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(t.label, style: AvText.titleLarge.copyWith(color: c.textPrimary)),
                  const Spacer(),
                  Text(t.price, style: AvText.price.copyWith(color: c.textPrimary)),
                ]),
                const SizedBox(height: AvSpace.s8),
                ...perks[t]!.map((p) => Padding(padding: const EdgeInsets.only(bottom: 4),
                  child: Row(children: [
                    Icon(Icons.check, size: 14, color: c.success),
                    const SizedBox(width: 6),
                    Expanded(child: Text(p,
                        style: AvText.bodyMedium.copyWith(color: c.textSecondary))),
                  ]))),
                const SizedBox(height: AvSpace.s12),
                AvButton(label: active ? 'المستوى الحالي' : 'الدفع غير متاح حالياً',
                    icon: active ? Icons.verified_outlined : Icons.lock_outline,
                    small: true, filled: !active, onTap: null),
              ]),
            );
          }),
          if (store.tier != DateTier.free)
            AvButton(label: 'إدارة الاشتراك غير متاحة', filled: false,
                icon: Icons.lock_outline, onTap: null),
        ]),
      ),
    );
  }
}

class DateGiftSheet extends StatelessWidget {
  final DateStore store;
  final void Function(DateGift)? onSend;
  const DateGiftSheet({super.key, required this.store, this.onSend});

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) => AvScrollbar(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
          Padding(padding: const EdgeInsets.only(bottom: AvSpace.s12),
            child: Text(
              onSend == null
                  ? 'هذه معاينة للهدايا. يمكنك إرسالها من محادثة باستخدام رصيد المعاينة المحلي؛ شحن رصيد جديد غير متاح.'
                  : 'الإهداء هنا محاكاة محلية تخصم من رصيد المعاينة فقط، ولا تصل إلى مستخدم حقيقي.',
              style: AvText.bodyMedium.copyWith(color: c.textSecondary))),
          GridView.count(crossAxisCount: 3, shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AvSpace.s12, crossAxisSpacing: AvSpace.s12,
            childAspectRatio: 0.95,
            children: dateGifts.map((g) {
              final afford = store.coins >= g.cost;
              final usable = afford && onSend != null;
              return GestureDetector(
                onTap: onSend == null ? null : () => onSend!(g),
                child: Opacity(
                  opacity: usable ? 1 : AvColors.disabledContent,
                  child: Container(
                    decoration: BoxDecoration(color: c.surface,
                      borderRadius: AvRadius.r(AvRadius.shop),
                      border: Border.all(color: AvColors.hairline(c))),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(g.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 6),
                      Text(g.name, style: AvText.caption.copyWith(color: c.textPrimary)),
                      Text('${g.cost} 🪙', style: AvText.overline.copyWith(color: c.warning)),
                    ]),
                  ),
                ),
              );
            }).toList()),
          const SizedBox(height: AvSpace.s20),
          Text('شحن العملات غير متاح حالياً — لا توجد بوابة دفع متصلة.',
              style: AvText.caption.copyWith(color: c.textSecondary)),
          const SizedBox(height: AvSpace.s8),
          Row(children: coinPacks.map((p) => Expanded(child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Opacity(
              opacity: AvColors.disabledContent,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: c.surfaceVariant,
                  borderRadius: AvRadius.r(AvRadius.shop),
                  border: Border.all(color: AvColors.hairline(c))),
                child: Column(children: [
                  Text('${p.coins}', style: AvText.price.copyWith(color: c.textPrimary)),
                  Text(p.price, style: AvText.overline.copyWith(color: c.textSecondary)),
                  if (p.tag.isNotEmpty)
                    Text(p.tag, textAlign: TextAlign.center,
                        style: AvText.overline.copyWith(color: c.success)),
                ]),
              ),
            ),
          ))).toList()),
        ]),
      ),
    );
  }
}

class DateVerifySheet extends StatelessWidget {
  final DateStore store;
  const DateVerifySheet({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) {
        final st = store.verify;
        return Padding(
          padding: const EdgeInsets.all(AvSpace.s24),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(st == VerifyState.approved ? Icons.verified : Icons.verified_user_outlined,
                size: 72, color: st == VerifyState.approved ? c.success : c.primary),
            const SizedBox(height: AvSpace.s16),
            Text(switch (st) {
              VerifyState.approved => 'حسابك موثّق ✅',
              VerifyState.pending => 'جارٍ مراجعة صورتك…',
              VerifyState.rejected => 'تم الرفض — أعد المحاولة',
              VerifyState.none => 'خدمة التوثيق غير متصلة حالياً',
            }, textAlign: TextAlign.center,
                style: AvText.titleMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: AvSpace.s8),
            Text(
              st == VerifyState.none || st == VerifyState.rejected
                  ? 'لم يتم إرسال صورة أو منح شارة توثيق. يجب ربط خدمة تحقق فعلية ومراجعة الطلب قبل اعتماد الحساب.'
                  : 'حالة التوثيق تظهر على ملفك الشخصي بعد اعتمادها.',
              textAlign: TextAlign.center,
              style: AvText.bodyMedium.copyWith(color: c.textSecondary)),
            const SizedBox(height: AvSpace.s24),
            if (st == VerifyState.pending)
              const AvSkeleton(height: 52, radius: 26)
            else
              AvButton(
                label: st == VerifyState.approved
                    ? 'تم' : 'التوثيق غير متاح حالياً',
                icon: st == VerifyState.approved
                    ? Icons.verified_outlined : Icons.lock_outline,
                onTap: st == VerifyState.approved
                    ? () => Navigator.pop(context) : null),
          ]),
        );
      },
    );
  }
}

class DatePassportSheet extends StatelessWidget {
  final DateStore store;
  const DatePassportSheet({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return AnimatedBuilder(
      animation: store,
      builder: (_, __) => AvScrollbar(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
          if (!store.canPassport)
            Padding(padding: const EdgeInsets.only(bottom: AvSpace.s12),
              child: Text('Passport يتطلب اشتراك Plus — فعّله من «الاشتراك».',
                  style: AvText.bodyMedium.copyWith(color: c.warning))),
          ...dateCities.entries.map((e) => AvRow(icon: Icons.location_city,
            label: '${e.value} ${e.key}', pinned: store.me.city == e.key,
            onTap: () { store.setPassport(e.key); Navigator.pop(context); })),
          const SizedBox(height: AvSpace.s12),
          AvButton(label: 'العودة لمدينتي الأصلية', filled: false,
              onTap: () { store.setPassport(null); Navigator.pop(context); }),
        ]),
      ),
    );
  }
}

class DateBlockedSheet extends StatelessWidget {
  final DateStore store;
  const DateBlockedSheet({super.key, required this.store});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (_, __) {
          final ids = store.blocked.toList();
          if (ids.isEmpty) return const AvEmpty(title: 'لا محظورين', body: 'قائمتك نظيفة.');
          return AvScrollbar(
            child: ListView(padding: const EdgeInsets.only(bottom: 24),
              children: ids.map((id) {
                final f = store.pool.where((p) => p.id == id);
                return AvRow(icon: Icons.person_off_outlined,
                  label: f.isEmpty ? id : f.first.name,
                  trailing: TextButton(onPressed: () => store.unblock(id),
                      child: const Text('رفع الحظر')));
              }).toList()),
          );
        },
      );
}

class DateSafetySheet extends StatefulWidget {
  final DateStore store;
  final String? targetId;
  const DateSafetySheet({super.key, required this.store, this.targetId});
  @override
  State<DateSafetySheet> createState() => _DateSafetySheetState();
}

class _DateSafetySheetState extends State<DateSafetySheet> {
  String _reason = dateReportReasons.first;
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() { _name.dispose(); _phone.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final s = widget.store;
    return AnimatedBuilder(
      animation: s,
      builder: (_, __) => AvScrollbar(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
          if (widget.targetId != null) ...[
            Text('بلاغ عن هذا الحساب',
                style: AvText.titleMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: AvSpace.s8),
            Text('سيُسجّل البلاغ في ذاكرة الجلسة الحالية ويُحظر الحساب محلياً؛ الإرسال إلى فريق المراجعة غير متاح بعد.',
                style: AvText.caption.copyWith(color: c.textSecondary)),
            ...dateReportReasons.map((r) => RadioListTile<String>(
              value: r, groupValue: _reason, activeColor: c.primary,
              contentPadding: EdgeInsets.zero,
              title: Text(r, style: AvText.bodyMedium.copyWith(color: c.textPrimary)),
              onChanged: (v) => setState(() => _reason = v ?? _reason))),
            AvButton(label: 'بلاغ + حظر', destructive: true, icon: Icons.flag_outlined,
                onTap: () { s.report(widget.targetId!, _reason); Navigator.pop(context); }),
            const SizedBox(height: AvSpace.s24),
          ],
          Container(
            padding: const EdgeInsets.all(AvSpace.s12),
            decoration: BoxDecoration(
              color: c.warning.withOpacity(0.10),
              borderRadius: AvRadius.r(AvRadius.shop),
              border: Border.all(color: c.warning.withOpacity(0.35)),
            ),
            child: Text(
              'تنبيه أمان: هذه النسخة لا تتصل بخدمات الطوارئ ولا تشارك موقعك ولا ترسل البلاغات إلى فريق مراجعة. لا تعتمد عليها لطلب المساعدة العاجلة.',
              style: AvText.bodyMedium.copyWith(color: c.textPrimary),
            ),
          ),
          const SizedBox(height: AvSpace.s16),
          Text('جهات الاتصال (تُحفظ خلال الجلسة الحالية فقط)',
              style: AvText.titleMedium.copyWith(color: c.textPrimary)),
          const SizedBox(height: AvSpace.s8),
          ...s.contacts.asMap().entries.map((e) => AvRow(
            icon: e.value.emergency ? Icons.emergency : Icons.person_outline,
            label: e.value.name, value: e.value.phone,
            trailing: AvIconBtn(icon: Icons.delete_outline, size: 18, tint: c.error,
                onTap: () => s.removeContact(e.key)))),
          const SizedBox(height: AvSpace.s12),
          Row(children: [
            Expanded(child: _tf(c, 'الاسم', _name)),
            const SizedBox(width: AvSpace.s8),
            Expanded(child: _tf(c, 'الهاتف', _phone)),
          ]),
          const SizedBox(height: AvSpace.s8),
          AvButton(label: 'إضافة جهة', icon: Icons.add, small: true, filled: false,
              onTap: () {
                if (s.addContact(_name.text, _phone.text)) {
                  _name.clear();
                  _phone.clear();
                }
              }),
          const SizedBox(height: AvSpace.s20),
          SwitchListTile(value: false, activeColor: c.primary,
            contentPadding: EdgeInsets.zero,
            title: Text('مشاركة موقعي مع جهات الطوارئ',
                style: AvText.bodyLarge.copyWith(color: c.textPrimary)),
            subtitle: Text('غير متاحة حتى ربط خدمة الموقع والطوارئ',
                style: AvText.caption.copyWith(color: c.textSecondary)),
            onChanged: null),
          SwitchListTile(value: false, activeColor: c.primary,
            contentPadding: EdgeInsets.zero,
            title: Text('زر الطوارئ السريع',
                style: AvText.bodyLarge.copyWith(color: c.textPrimary)),
            subtitle: Text('غير مفعّل — لا ينفذ اتصالاً أو طلب مساعدة',
                style: AvText.caption.copyWith(color: c.textSecondary)),
            onChanged: null),
        ]),
      ),
    );
  }

  Widget _tf(AvPalette c, String hint, TextEditingController ctrl) => TextField(
        controller: ctrl,
        style: AvText.bodyMedium.copyWith(color: c.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AvText.bodyMedium.copyWith(color: c.textSecondary),
          filled: true, fillColor: c.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AvRadius.input),
              borderSide: BorderSide(color: c.divider, width: 1.5)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AvRadius.input),
              borderSide: BorderSide(color: c.primary, width: 1.5)),
        ),
      );
}
