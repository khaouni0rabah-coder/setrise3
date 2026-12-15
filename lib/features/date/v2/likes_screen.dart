import 'package:flutter/material.dart';

import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_motion.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../../../core/theme/aurora/av_ui.dart';
import '../core/date_models.dart';
import '../core/date_store.dart';
import 'profile_detail_screen.dart';
import 'sheets.dart';

class LikesScreen extends StatefulWidget {
  const LikesScreen({super.key});
  @override
  State<LikesScreen> createState() => _LikesScreenState();
}

class _LikesScreenState extends State<LikesScreen> {
  final DateStore _s = DateStore.I;
  int _seg = 0;

  @override
  void initState() { super.initState(); _s.addListener(_r); }
  void _r() { if (mounted) setState(() {}); }
  @override
  void dispose() { _s.removeListener(_r); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final likes = _s.likesYouList, supers = _s.superLikesList;
    final list = _seg == 0 ? likes : supers;
    final locked = _seg == 0 && !_s.canSeeLikes;

    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(children: [
            Text('أعجبوا بك', style: AvText.displayLarge.copyWith(color: c.textPrimary)),
            const Spacer(),
            AvButton(label: _s.tier.label, icon: Icons.workspace_premium,
                small: true, filled: false,
                onTap: () => avSheet(context, title: 'الاشتراكات',
                    subtitle: 'افتح كل الميزات', child: DateUpgradeSheet(store: _s))),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            AvChipPick(label: 'إعجابات (${likes.length})', selected: _seg == 0,
                onTap: () => setState(() => _seg = 0)),
            const SizedBox(width: AvSpace.s8),
            AvChipPick(label: 'Super (${supers.length})', selected: _seg == 1,
                onTap: () => setState(() => _seg = 1)),
          ]),
        ),
        const SizedBox(height: AvSpace.s16),
        Expanded(
          child: list.isEmpty
              ? const AvEmpty(title: 'لا شيء بعد',
                  body: 'كلما أكملت بروفايلك زادت فرص الظهور والإعجابات.')
              : AvScrollbar(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, mainAxisSpacing: AvSpace.airy,
                        crossAxisSpacing: AvSpace.s12, childAspectRatio: 0.72),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final p = list[i];
                      return AvMount(
                        child: GestureDetector(
                          onTap: () {
                            if (locked) {
                              avSheet(context, title: 'افتح Gold',
                                  subtitle: '${likes.length} شخص أعجب بك',
                                  child: DateUpgradeSheet(store: _s));
                            } else {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => ProfileDetailScreen(profile: p)));
                            }
                          },
                          child: ClipRRect(
                            borderRadius: AvRadius.r(),
                            child: Stack(fit: StackFit.expand, children: [
                              AvMedia(seed: '${p.id}_${p.cover}',
                                  glyph: locked ? '❔' : p.cover, glyphSize: 64),
                              DecoratedBox(decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter, end: Alignment.topCenter,
                                  colors: [Colors.black.withOpacity(0.78), Colors.transparent]),
                              )),
                              Positioned(left: 10, right: 10, bottom: 10,
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(locked ? '•••••' : '${p.name}، ${p.age}',
                                      style: AvText.username.copyWith(color: Colors.white)),
                                  const SizedBox(height: 4),
                                  Row(children: [
                                    Icon(locked ? Icons.lock_outline : Icons.favorite,
                                        size: 12, color: locked ? Colors.white70 : c.like),
                                    const SizedBox(width: 4),
                                    Text(locked ? 'افتح للمشاهدة' : 'أعجب بك',
                                        style: AvText.overline.copyWith(color: Colors.white)),
                                  ]),
                                ])),
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ]),
    );
  }
}
