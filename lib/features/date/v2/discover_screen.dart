// §9.4 Person Card + §3.2 exact swipe physics + §3.3 spring ceiling.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_effects.dart';
import '../../../core/theme/aurora/av_gallery.dart';
import '../../../core/theme/aurora/av_motion.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../../../core/theme/aurora/av_ui.dart';
import '../core/date_models.dart';
import '../core/date_store.dart';
import 'profile_detail_screen.dart';
import 'sheets.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final DateStore _s = DateStore.I;

  @override
  void initState() { super.initState(); _s.addListener(_r); }
  void _r() { if (mounted) setState(() {}); }
  @override
  void dispose() { _s.removeListener(_r); super.dispose(); }

  void _filters() => avSheet(context,
      title: 'فلاتر الاكتشاف', subtitle: '${_s.deck.length} مطابق الآن',
      child: DateFiltersSheet(store: _s));

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final deck = _s.deck;
    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(children: [
            Text('اكتشف', style: AvText.displayLarge.copyWith(color: c.textPrimary)),
            const SizedBox(width: AvSpace.s8),
            if (_s.boostActive) AvPill(text: 'BOOST', icon: Icons.bolt, tint: c.warning),
            const Spacer(),
            if (_s.me.city != 'الجزائر')
              Padding(padding: const EdgeInsets.only(right: 4),
                  child: AvPill(text: '${_s.me.flag} ${_s.me.city}',
                      icon: Icons.flight, tint: c.secondary)),
            AvIconBtn(icon: Icons.tune, onTap: _filters),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Expanded(child: Text(_s.prefs.summary,
                style: AvText.caption.copyWith(color: c.textSecondary))),
            Text(_s.unlimitedLikes ? 'إعجابات ∞' : 'بقي ${_s.likesRemaining} إعجاب',
                style: AvText.caption.copyWith(
                    color: _s.likesRemaining == 0 ? c.warning : c.textSecondary)),
          ]),
        ),
        const SizedBox(height: AvSpace.s12),
        Expanded(
          child: deck.isEmpty
              ? AvEmpty(title: 'لا يوجد أحد جديد الآن',
                  body: 'وسّع المسافة أو العمر، أو عد لاحقاً.',
                  actionLabel: 'تعديل الفلاتر', onAction: _filters)
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _SwipeDeck(
                    key: ValueKey(deck.first.id),
                    profiles: deck.take(3).toList().reversed.toList(),
                    onDecide: _s.swipe,
                    onOpen: (p) => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ProfileDetailScreen(profile: p))),
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _circle(c, Icons.replay, c.warning,
                _s.canRewind && _s.history.isNotEmpty, _s.rewind),
            _circle(c, Icons.close, c.textPrimary, deck.isNotEmpty,
                () => _s.swipe(deck.first, SwipeKind.nope), big: true, size: 30),
            _circle(c, Icons.star, c.secondary, deck.isNotEmpty && _s.superRemaining > 0,
                () => _s.swipe(deck.first, SwipeKind.superLike)),
            _circle(c, Icons.favorite, c.like, deck.isNotEmpty,
                () => _s.swipe(deck.first, SwipeKind.like), big: true, size: 30),
            _circle(c, Icons.bolt, c.warning, !_s.boostActive, _s.activateBoost),
          ]),
        ),
      ]),
    );
  }

  Widget _circle(AvPalette c, IconData i, Color color, bool on, VoidCallback tap,
      {bool big = false, double size = 22}) {
    final d = big ? 60.0 : 48.0;
    return GestureDetector(
      onTap: on ? () { HapticFeedback.lightImpact(); tap(); } : null,
      child: Opacity(
        opacity: on ? 1 : AvColors.disabledContent,
        child: Container(
          width: d, height: d,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AvColors.tone(c.surface, 0.05, dark: c.dark),
            border: Border.all(color: AvColors.hairline(c)),
            boxShadow: AvFx.elevation1(c),
          ),
          child: Icon(i, size: size, color: color),
        ),
      ),
    );
  }
}

class _SwipeDeck extends StatefulWidget {
  final List<DateProfile> profiles;
  final void Function(DateProfile, SwipeKind) onDecide;
  final void Function(DateProfile) onOpen;
  const _SwipeDeck({super.key, required this.profiles, required this.onDecide, required this.onOpen});
  @override
  State<_SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<_SwipeDeck> with SingleTickerProviderStateMixin {
  late final AnimationController _drag = AnimationController.unbounded(vsync: this);
  Timer? _watchdog;
  bool _crossed = false, _busy = false;
  double _velocity = 0;

  @override
  void initState() {
    super.initState();
    _drag.addListener(() { if (mounted) setState(() {}); });
  }

  @override
  void dispose() { _watchdog?.cancel(); _drag.dispose(); super.dispose(); }

  void _springBack() {
    _watchdog?.cancel();
    _watchdog = Timer(AvMotion.springCeiling, () {
      if (mounted) _drag.animateTo(0, duration: AvMotion.settleTail, curve: Curves.easeOut);
    });
    _drag.animateWith(SpringSimulation(AvMotion.deckBack, _drag.value, 0, _velocity))
        .whenComplete(() => _watchdog?.cancel());
  }

  void _flingOff(SwipeKind kind, double width) {
    if (_busy) return;
    _busy = true;
    HapticFeedback.mediumImpact();
    final target = (kind == SwipeKind.nope ? -1.0 : 1.0) * width * 1.6;
    _drag.animateWith(SpringSimulation(AvMotion.deckFling, _drag.value, target, _velocity))
        .whenComplete(() {
      if (!mounted) return;
      final p = widget.profiles.last;
      _drag.value = 0;
      _busy = false;
      _crossed = false;
      widget.onDecide(p, kind);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    return LayoutBuilder(builder: (_, box) {
      final w = box.maxWidth;
      final th = AvMotion.deckThreshold(w);
      final dx = _drag.value;
      final turns = (dx / screenW * AvMotion.rotationDeg) / 360;
      final stamp = AvMotion.unit((dx.abs() - AvMotion.stampStart) / AvMotion.stampFull);

      return GestureDetector(
        onHorizontalDragStart: (_) {
          if (_busy) return;
          _watchdog?.cancel();
          _crossed = false;
        },
        onHorizontalDragUpdate: (d) {
          if (_busy) return;
          _drag.value += d.delta.dx;
          if (!_crossed && _drag.value.abs() >= th) {
            _crossed = true; HapticFeedback.lightImpact();
          } else if (_crossed && _drag.value.abs() < th) {
            _crossed = false;
          }
        },
        onHorizontalDragEnd: (d) {
          if (_busy) return;
          _velocity = d.primaryVelocity ?? 0;
          final fast = _velocity.abs() > AvMotion.deckVelocity;
          if (fast || _drag.value.abs() >= th) {
            final right = (_velocity.abs() > 0 ? _velocity : _drag.value) > 0;
            _flingOff(right ? SwipeKind.like : SwipeKind.nope, w);
          } else {
            _springBack();
          }
        },
        child: Stack(children: List.generate(widget.profiles.length, (i) {
          final p = widget.profiles[i];
          final top = i == widget.profiles.length - 1;
          final depth = (widget.profiles.length - 1 - i).toDouble();
          return Positioned.fill(
            child: Transform.translate(
              offset: top ? Offset(dx, dx * 0.06) : Offset(0, depth * 10),
              child: Transform.rotate(
                angle: top ? turns * 2 * math.pi : 0,
                child: Transform.scale(
                  scale: top ? 1 : 1 - depth * 0.03,
                  child: _PersonCard(
                      profile: p,
                      stamp: top ? stamp : 0,
                      stampRight: dx > 0,
                      onTap: () => widget.onOpen(p)),
                ),
              ),
            ),
          );
        })),
      );
    });
  }
}

class _PersonCard extends StatefulWidget {
  final DateProfile profile;
  final double stamp;
  final bool stampRight;
  final VoidCallback onTap;
  const _PersonCard({required this.profile, required this.stamp,
      required this.stampRight, required this.onTap});
  @override
  State<_PersonCard> createState() => _PersonCardState();
}

class _PersonCardState extends State<_PersonCard> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();

  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final p = widget.profile;
    return Container(
      decoration: BoxDecoration(
          borderRadius: AvRadius.r(AvRadius.cardLarge), boxShadow: AvFx.elevation1(c)),
      child: ClipRRect(
        borderRadius: AvRadius.r(AvRadius.cardLarge),
        child: ColoredBox(
          color: AvColors.tone(c.surfaceVariant, 0.05, dark: c.dark),
          child: Stack(fit: StackFit.expand, children: [
            AvGallery(items: p.photos.map((g) => AvGalleryItem('${p.id}_$g', g)).toList()),
            IgnorePointer(
              child: AnimatedBuilder(
                animation: AvContentColor.revision,
                builder: (_, __) => DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: AvFx.mediaScrim('${p.id}_${p.cover}', bottom: 0.8)),
                ),
              ),
            ),
            Positioned(
              left: 16, right: 16, bottom: 18,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text('${p.name}، ${p.age}',
                      overflow: TextOverflow.ellipsis,
                      style: AvText.personName.copyWith(color: Colors.white))),
                  if (p.verified) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.verified, size: 18, color: c.secondary),
                  ],
                  const SizedBox(width: 6),
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, __) => Transform.scale(
                      scale: p.online ? AvFx.pulse(_pulse.value) : 1,
                      child: Container(width: 8, height: 8,
                          decoration: BoxDecoration(
                              color: p.online ? c.success : c.textDisabled,
                              shape: BoxShape.circle)),
                    ),
                  ),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.place_outlined, size: 14, color: Colors.white70),
                  const SizedBox(width: 4),
                  Text('${p.flag} ${p.city} • ${p.distanceKm.toStringAsFixed(0)} كم',
                      style: AvText.bodyMedium.copyWith(color: Colors.white.withOpacity(0.9))),
                ]),
                if (p.job.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(p.job, style: AvText.bodyMedium.copyWith(color: Colors.white.withOpacity(0.9))),
                ],
                const SizedBox(height: AvSpace.s8),
                Wrap(spacing: 6, runSpacing: 6,
                    children: p.interests.take(3).map((i) => AvPill(text: i)).toList()),
                const SizedBox(height: AvSpace.s12),
                GestureDetector(
                  onTap: widget.onTap,
                  child: Row(children: [
                    Text('عرض البروفايل الكامل',
                        style: AvText.caption.copyWith(color: Colors.white)),
                    const SizedBox(width: 4),
                    const Icon(Icons.expand_less, size: 16, color: Colors.white),
                  ]),
                ),
              ]),
            ),
            if (widget.stamp > 0)
              Positioned(
                top: 28,
                left: widget.stampRight ? 24 : null,
                right: widget.stampRight ? null : 24,
                child: Opacity(
                  opacity: widget.stamp,
                  child: Transform.rotate(
                    angle: widget.stampRight ? -0.22 : 0.22,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: widget.stampRight ? c.success : c.error, width: 3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(widget.stampRight ? 'LIKE' : 'NOPE',
                          style: AvText.displayLarge.copyWith(
                              color: widget.stampRight ? c.success : c.error)),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
