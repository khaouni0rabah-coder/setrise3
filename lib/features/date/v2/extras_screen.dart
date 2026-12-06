// §9.1 Story Card + spots + daily questions (repo mocks fully wired).
import 'package:flutter/material.dart';

import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_effects.dart';
import '../../../core/theme/aurora/av_motion.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../../../core/theme/aurora/av_ui.dart';
import '../core/date_seed.dart';
import '../core/date_store.dart';

class ExtrasScreen extends StatefulWidget {
  final int tab;
  const ExtrasScreen({super.key, this.tab = 0});
  @override
  State<ExtrasScreen> createState() => _ExtrasScreenState();
}

class _ExtrasScreenState extends State<ExtrasScreen> with SingleTickerProviderStateMixin {
  late final TabController _tc = TabController(length: 3, vsync: this, initialIndex: widget.tab);
  final DateStore _s = DateStore.I;

  @override
  void initState() { super.initState(); _s.addListener(_r); }
  void _r() { if (mounted) setState(() {}); }
  @override
  void dispose() { _s.removeListener(_r); _tc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return Theme(
      data: Theme.of(context),
      child: Scaffold(
        backgroundColor: c.background,
        appBar: AppBar(
          leading: AvIconBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
          title: const Text('استكشف أكثر'),
          bottom: TabBar(controller: _tc, indicatorColor: c.primary,
            labelColor: c.textPrimary, unselectedLabelColor: c.textSecondary,
            labelStyle: AvText.caption,
            tabs: const [Tab(text: 'القصص'), Tab(text: 'الأماكن'), Tab(text: 'الأسئلة')]),
        ),
        body: TabBarView(controller: _tc, children: [_stories(c), _spots(c), _questions(c)]),
      ),
    );
  }

  Widget _stories(AvPalette c) {
    final list = dateStories;
    if (list.isEmpty) return const AvEmpty(title: 'لا قصص الآن');
    return AvScrollbar(
      child: GridView.builder(
        padding: const EdgeInsets.all(AvSpace.s16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: AvSpace.s16,
            crossAxisSpacing: AvSpace.s12, childAspectRatio: AvSize.storyW / AvSize.storyH),
        itemCount: list.length,
        itemBuilder: (_, i) {
          final st = list[i];
          return AvMount(
            child: GestureDetector(
              onTap: () => avSheet(context, title: st.userName,
                  subtitle: st.isLive ? 'مباشر الآن' : 'قصة', heightFactor: 0.62,
                  child: Padding(padding: const EdgeInsets.all(AvSpace.s16),
                    child: ClipRRect(borderRadius: AvRadius.r(AvRadius.cardLarge),
                      child: AvMedia(seed: st.id, glyph: st.avatar, glyphSize: 96)))),
              child: Container(
                padding: const EdgeInsets.all(AvSize.ring),
                decoration: BoxDecoration(
                  gradient: st.isLive ? AvFx.ringLive(c) : AvFx.ringUnviewed(c),
                  borderRadius: AvRadius.r()),
                child: ClipRRect(
                  borderRadius: AvRadius.r(AvRadius.card - 3),
                  child: Stack(fit: StackFit.expand, children: [
                    AvMedia(seed: st.id, glyph: st.avatar, glyphSize: 40),
                    DecoratedBox(decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter, end: Alignment.topCenter,
                        colors: [Colors.black.withOpacity(0.75), Colors.transparent],
                        stops: const [0, 0.55]))),
                    Positioned(left: 8, bottom: 8, child: AvPill(text: st.userName)),
                    Positioned(right: 8, top: 8,
                      child: Container(width: 14, height: 14,
                        decoration: BoxDecoration(
                          color: st.isLive ? c.success : c.textPrimary,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.background, width: 2)))),
                  ]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _spots(AvPalette c) {
    final list = dateSpots;
    if (list.isEmpty) return const AvEmpty(title: 'لا أماكن بعد');
    return AvScrollbar(
      child: ListView.separated(
        padding: const EdgeInsets.all(AvSpace.s16),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: AvSpace.s12),
        itemBuilder: (_, i) {
          final sp = list[i];
          final liked = _s.spotLikes.contains(sp.id);
          return Container(
            padding: const EdgeInsets.all(AvSpace.s16),
            decoration: BoxDecoration(color: c.surface,
              borderRadius: AvRadius.r(AvRadius.shop),
              border: Border.all(color: AvColors.hairline(c))),
            child: Row(children: [
              Text(sp.imageEmoji, style: const TextStyle(fontSize: 30)),
              const SizedBox(width: AvSpace.s12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(sp.name, style: AvText.titleMedium.copyWith(color: c.textPrimary)),
                Text('${sp.type} • ${sp.address}',
                    style: AvText.caption.copyWith(color: c.textSecondary)),
                const SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.star, size: 12, color: c.warning),
                  Text(' ${sp.rating} • ${sp.checkins} تسجيل • ${sp.distance} كم',
                      style: AvText.overline.copyWith(color: c.textSecondary)),
                ]),
              ])),
              AvIconBtn(icon: liked ? Icons.favorite : Icons.favorite_border,
                  tint: liked ? c.like : c.textSecondary, size: 20,
                  onTap: () => _s.toggleSpot(sp.id)),
            ]),
          );
        },
      ),
    );
  }

  Widget _questions(AvPalette c) {
    final list = dateQuestions;
    if (list.isEmpty) return const AvEmpty(title: 'لا أسئلة اليوم');
    return AvScrollbar(
      child: ListView.separated(
        padding: const EdgeInsets.all(AvSpace.s16),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: AvSpace.s16),
        itemBuilder: (_, i) {
          final q = list[i];
          final voted = _s.questionVotes[q.id];
          return Container(
            padding: const EdgeInsets.all(AvSpace.s16),
            decoration: BoxDecoration(color: c.surface, borderRadius: AvRadius.r(),
              border: Border.all(color: AvColors.hairline(c))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(q.question, style: AvText.titleMedium.copyWith(color: c.textPrimary)),
              const SizedBox(height: AvSpace.s12),
              ...q.options.asMap().entries.map((e) {
                final chosen = voted == e.key;
                final pct = voted == null ? 0.0 : (chosen ? 0.62 : 0.19);
                return GestureDetector(
                  onTap: () => _s.voteQuestion(q.id, e.key),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: AvSpace.s8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(color: c.surfaceVariant,
                      borderRadius: BorderRadius.circular(AvRadius.input),
                      border: Border.all(color: chosen ? c.primary : AvColors.hairline(c),
                          width: chosen ? 1.5 : 1)),
                    child: Row(children: [
                      Expanded(child: Text(e.value,
                          style: AvText.bodyMedium.copyWith(color: c.textPrimary))),
                      if (voted != null)
                        Text('${(pct * 100).round()}٪',
                            style: AvText.caption.copyWith(color: c.textSecondary)),
                    ]),
                  ),
                );
              }),
              Text('${q.totalVotes + (voted == null ? 0 : 1)} صوت',
                  style: AvText.overline.copyWith(color: c.textSecondary)),
            ]),
          );
        },
      ),
    );
  }
}
