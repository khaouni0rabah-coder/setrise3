// lib/features/date/screens/widgets/swipe_card.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:creator_studio/core/theme/aurora.dart';
import 'package:creator_studio/core/widgets/aurora_cards.dart';
import 'package:creator_studio/features/date/models/dating_profile_model.dart';

/// Dating swipe card. The swipe CONTROLLER (drag state, thresholds,
/// super-like) lives here; the visuals are the Aurora Person Card
/// (spec section 9.4) in external-drag mode — the card only renders
/// rotation + LIKE/NOPE stamps from the offset this widget passes in,
/// so the two never fight over the gesture.
///
/// NOTE (pre-existing): `dating_profile_model.dart` does not exist in
/// the repo, so this file still does not compile until that model is
/// restored. The wiring below changes no imports and no public API.
class SwipeCard extends StatefulWidget {
  final DatingProfile profile;
  final bool isTop;
  final VoidCallback onLike;
  final VoidCallback onNope;
  final VoidCallback onSuperLike;

  const SwipeCard({
    super.key,
    required this.profile,
    required this.isTop,
    required this.onLike,
    required this.onNope,
    required this.onSuperLike,
  });

  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  // Spring-back state. _ctrl (previously unused) now drives the
  // spring return via a SpringSimulation; one listener maps its
  // 0 -> 1 value onto the offset path.
  Offset? _springStart;
  bool _springing = false;
  Timer? _springCeilingTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this);
    _ctrl.addListener(_onSpringTick);
  }

  @override
  void dispose() {
    _springCeilingTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onSpringTick() {
    if (!_springing || _springStart == null) return;
    setState(() {
      _dragOffset = Offset.lerp(_springStart!, Offset.zero, _ctrl.value)!;
    });
    if (_ctrl.isCompleted) _finishSpring();
  }

  void _finishSpring() {
    if (!_springing) return;
    _springing = false;
    _springCeilingTimer?.cancel();
    _springStart = null;
    setState(() {
      _dragOffset = Offset.zero;
      _isDragging = false;
    });
  }

  void _cancelSpring() {
    _ctrl.stop();
    _springing = false;
    _springCeilingTimer?.cancel();
    _springStart = null;
  }

  /// Spring-back (spec section 3.2): mass 1, stiffness 300,
  /// damping 20, with the 600ms hard ceiling (section 3.3).
  void _startSpringBack(double velocityX) {
    _springStart = _dragOffset;
    _springing = true;
    final dx = _dragOffset.dx;
    final v = dx.abs() > 1
        ? (-velocityX / dx).clamp(-5.0, 5.0).toDouble()
        : 0.0;
    _ctrl.reset();
    _ctrl.animateWith(
      SpringSimulation(AuroraPhysics.swipeSpringBack, 0, 1, v),
    );
    _springCeilingTimer?.cancel();
    _springCeilingTimer = Timer(AuroraMotion.springCeiling, () {
      if (!_springing || !mounted) return;
      _ctrl.stop();
      _finishSpring();
    });
  }

  double get _opacity =>
      (1 - (_dragOffset.dx.abs() / 300)).clamp(0.0, 1.0);

  bool get _showSuper => _dragOffset.dy < -60 && _dragOffset.dx.abs() < 60;

  void _onDragStart(DragStartDetails d) {
    if (!widget.isTop) return;
    _cancelSpring();
    setState(() => _isDragging = true);
  }

  void _onDragUpdate(DragUpdateDetails d) {
    if (!widget.isTop) return;
    setState(() => _dragOffset += d.delta);
  }

  void _onDragEnd(DragEndDetails d) {
    if (!widget.isTop) return;
    final vx = d.velocity.pixelsPerSecond.dx;
    final vy = d.velocity.pixelsPerSecond.dy;
    // Release threshold: min(35% of card width, 150px) (spec 3.2).
    final cardWidth =
        context.size?.width ?? MediaQuery.of(context).size.width;
    final threshold = AuroraPhysics.datingReleaseThreshold(cardWidth);

    if (_dragOffset.dx > threshold ||
        vx > AuroraPhysics.datingFlingVelocity) {
      HapticFeedback.mediumImpact();
      widget.onLike();
    } else if (_dragOffset.dx < -threshold ||
        vx < -AuroraPhysics.datingFlingVelocity) {
      HapticFeedback.mediumImpact();
      widget.onNope();
    } else if (_dragOffset.dy < -threshold ||
        vy < -AuroraPhysics.datingFlingVelocity) {
      HapticFeedback.heavyImpact();
      widget.onSuperLike();
    } else {
      _startSpringBack(vx);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The Aurora Person Card applies the translate + rotation itself
    // from the offset passed in (external-drag mode), so this widget
    // only keeps its fade + gesture handling.
    return GestureDetector(
      onPanStart: _onDragStart,
      onPanUpdate: _onDragUpdate,
      onPanEnd: _onDragEnd,
      child: Opacity(
        opacity: _dragOffset == Offset.zero ? 1.0 : _opacity,
        child: _buildCard(showOverlay: widget.isTop),
      ),
    );
  }

  Widget _buildCard({required bool showOverlay}) {
    final p = widget.profile;
    return AuroraPersonCard(
      images: p.photos.map((url) => NetworkImage(url)).toList(),
      name: p.name,
      age: p.age,
      location: '${p.city} · ${p.distanceKm}',
      isOnline: p.isOnline,
      isVerified: p.isVerified,
      // External-drag mode: SwipeCard owns the gesture; the card
      // renders rotation + LIKE/NOPE stamps from this offset only.
      interactive: false,
      externalDragOffset: _dragOffset,
      leadingBadge: p.isBoosted ? _boostBadge() : null,
      trailingBadge:
          p.compatibilityPct > 0 ? _compatBadge(p.compatibilityPct) : null,
      topCenterBadge: showOverlay && _showSuper
          ? _Label(
              text: '⭐ SUPER',
              color: AuroraColors.ofContext(context).secondary,
            )
          : null,
      belowLocation: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (p.job != null) ...[
            Row(children: [
              const Icon(Icons.work_outline_rounded,
                  color: Colors.white54, size: 14),
              const SizedBox(width: 4),
              Text(p.job!,
                  style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                      fontFamily: 'Inter')),
            ]),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: p.interests.take(4).map((tag) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Text(tag,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter')),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _boostBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AuroraColors.ofContext(context).warning,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text('🚀 Boosted',
          style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              fontFamily: 'Inter')),
    );
  }

  Widget _compatBadge(int pct) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(children: [
        const Text('✨', style: TextStyle(fontSize: 12)),
        const SizedBox(width: 4),
        Text('$pct%',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                fontFamily: 'Inter')),
      ]),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final Color color;
  const _Label({required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.7), width: 2.5)),
      child: Text(text,
          style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              fontFamily: 'Inter')));
}
