import 'package:flutter/material.dart';

import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_gallery.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../../../core/theme/aurora/av_ui.dart';
import '../core/date_models.dart';
import '../core/date_store.dart';
import 'sheets.dart';

class ProfileDetailScreen extends StatelessWidget {
  final DateProfile profile;
  const ProfileDetailScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final s = DateStore.I;
    final p = profile;

    return Theme(
      data: Theme.of(context),
      child: Scaffold(
        backgroundColor: c.background,
        appBar: AppBar(
          leading: AvIconBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
          title: Text(p.name),
          actions: [
            AvIconBtn(icon: Icons.shield_outlined,
                onTap: () => avSheet(context,
                    title: 'الأمان', subtitle: p.name, heightFactor: 0.6,
                    child: DateSafetySheet(store: s, targetId: p.id))),
          ],
        ),
        body: AvScrollbar(
          child: ListView(padding: const EdgeInsets.all(AvSpace.s16), children: [
            AvGallery(
              items: p.photos.map((g) => AvGalleryItem('${p.id}_$g', g)).toList(),
              showThumbs: p.photos.length > 1,
            ),
            const SizedBox(height: AvSpace.s16),
            Row(children: [
              Expanded(child: Text('${p.name}، ${p.age}',
                  style: AvText.displayLarge.copyWith(color: c.textPrimary))),
              if (p.verified) Icon(Icons.verified, color: c.secondary, size: 22),
            ]),
            const SizedBox(height: 4),
            Text('${p.flag} ${p.city} • ${p.distanceKm.toStringAsFixed(0)} كم • ${p.goal}',
                style: AvText.caption.copyWith(color: c.textSecondary)),
            if (p.job.isNotEmpty) _line(c, Icons.work_outline, p.job),
            if (p.school.isNotEmpty) _line(c, Icons.school_outlined, p.school),
            const SizedBox(height: AvSpace.s12),
            Text(p.bio, style: AvText.bodyLarge.copyWith(color: c.textPrimary)),
            const SizedBox(height: AvSpace.s20),
            Text('الاهتمامات', style: AvText.titleMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: AvSpace.s8),
            Wrap(spacing: 8, runSpacing: 8,
              children: p.interests
                  .map((i) => AvTag(text: i, shared: s.me.interests.contains(i))).toList()),
            if (p.prompts.isNotEmpty) ...[
              const SizedBox(height: AvSpace.s24),
              ...p.prompts.entries.map((e) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: AvSpace.s12),
                    padding: const EdgeInsets.all(AvSpace.s16),
                    decoration: BoxDecoration(
                      color: c.surface, borderRadius: AvRadius.r(),
                      border: Border.all(color: AvColors.hairline(c)),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.key, style: AvText.caption.copyWith(color: c.textSecondary)),
                      const SizedBox(height: 6),
                      Text(e.value, style: AvText.titleMedium.copyWith(color: c.textPrimary)),
                    ]),
                  )),
            ],
            const SizedBox(height: AvSpace.s16),
            Row(children: [
              Expanded(child: AvButton(label: 'تخطي', icon: Icons.close, filled: false,
                  onTap: () { s.swipe(p, SwipeKind.nope); Navigator.pop(context); })),
              const SizedBox(width: AvSpace.s12),
              Expanded(child: AvButton(label: 'Super Like', icon: Icons.star,
                  onTap: s.superRemaining == 0 ? null
                      : () { s.swipe(p, SwipeKind.superLike); Navigator.pop(context); })),
            ]),
            const SizedBox(height: AvSpace.s12),
            AvButton(label: 'إعجاب', icon: Icons.favorite,
                onTap: () { s.swipe(p, SwipeKind.like); Navigator.pop(context); }),
            const SizedBox(height: AvSpace.s20),
            Center(child: Text(
              'توافق ${s.score(p).round()} • ${p.online ? 'متصل الآن' : 'آخر ظهور ${DateTime.now().difference(p.lastActive).inMinutes} د'}',
              style: AvText.caption.copyWith(color: c.textSecondary))),
            const SizedBox(height: AvSpace.s48),
          ]),
        ),
      ),
    );
  }

  Widget _line(AvPalette c, IconData i, String t) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(children: [
          Icon(i, size: AvSize.iconSmall, color: c.textSecondary),
          const SizedBox(width: AvSpace.s8),
          Text(t, style: AvText.bodyMedium.copyWith(color: c.textPrimary)),
        ]),
      );
}
