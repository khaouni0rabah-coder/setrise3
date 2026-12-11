/// Aurora UI v4.0 — Person Card (spec section 9.4, dating).
///
/// Near full width, 3:4 ratio, radius 24px squircle. Photo full cover
/// using the shared Gallery component for in-card photo browsing.
/// Bottom gradient rgba(0,0,0,0.8) -> transparent at 45% (or the
/// content-adaptive gradient, section 5.3, when a content color is
/// supplied). Name + age 22px Bold white, 6px gap before the status
/// dot. Online dot 8px success circle, pulse scale 1 -> 1.4 -> 1 every
/// 2s. Location bodyMedium + pin icon 14px, white 90% opacity. Tap
/// animation scale 1 -> 1.03, 150ms easeOut.
///
/// Swipe (interactive mode): rotation = (dragX / screenWidth) * 15
/// degrees (max 15); LIKE/NOPE stamp fades in after 40px drag,
/// opacity = min(dragX/120, 1); release threshold min(35% of card
/// width, 150px) or release velocity > 800px/s -> fling-off in the
/// drag's direction and speed, never a disappearance; below threshold
/// -> spring back (mass 1, stiffness 300, damping 20) with the 600ms
/// hard ceiling (section 3.3).
///
/// Two modes:
/// - Interactive (default): the card owns the drag gesture and fires
///   [onLike]/[onNope]. Photo browsing is by tap on the left/right
///   photo zones (top 55% of the card) — the horizontal drag belongs
///   to the card swipe, so the Gallery runs with
///   NeverScrollableScrollPhysics here (the Gallery's drag would
///   otherwise fight the card swipe in the gesture arena).
/// - External ([interactive] = false): a parent swipe controller owns
///   the gesture (e.g. the existing SwipeCard). The parent passes its
///   [externalDragOffset] and the card only renders rotation + stamps
///   from it. No internal gesture detectors are added in this mode.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_effects.dart';
import '../theme/app_motion.dart';
import '../theme/app_physics.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';
import '../theme/gallery_widget.dart';
import 'aurora_cards.dart';

/// Aurora Person Card (dating).
class AuroraPersonCard extends StatefulWidget {
  const AuroraPersonCard({
    super.key,
    required this.images,
    required this.name,
    required this.age,
    required this.location,
    this.isOnline = false,
    this.isVerified = false,
    this.contentColor,
    this.onTap,
    this.onLike,
    this.onNope,
    this.onSwipeEnd,
    this.interactive = true,
    this.externalDragOffset,
    this.leadingBadge,
    this.trailingBadge,
    this.topCenterBadge,
    this.belowLocation,
  });

  /// Photos, browsed with the shared Gallery component.
  final List<ImageProvider> images;

  final String name;
  final int age;

  /// Location line under the name (e.g. "Algiers · 5 km").
  final String location;

  /// Online status dot (8px success, pulsing).
  final bool isOnline;

  /// Verified check next to the name (optional extra).
  final bool isVerified;

  /// Raw dominant color of the first photo (optional). Clamped inside
  /// the card; drives the content-adaptive bottom gradient.
  final Color? contentColor;

  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onNope;

  /// Fired after a fling-off or a spring-back settles.
  final VoidCallback? onSwipeEnd;

  /// When false, the card adds no gesture detectors: the parent owns
  /// the drag and passes [externalDragOffset] for visuals only.
  final bool interactive;

  /// Current drag offset from the parent controller (external mode).
  final Offset? externalDragOffset;

  /// Optional slot: badge at the top-left (e.g. BOOST).
  final Widget? leadingBadge;

  /// Optional slot: badge at the top-right (e.g. compatibility %).
  final Widget? trailingBadge;

  /// Optional slot: badge centered at the top (e.g. SUPER LIKE).
  final Widget? topCenterBadge;

  /// Optional slot: extra content under the location line
  /// (e.g. job row, interest chips).
  final Widget? belowLocation;

  @override
  State<AuroraPersonCard> createState() => _AuroraPersonCardState();
}

class _AuroraPersonCardState extends State<AuroraPersonCard>
    with TickerProviderStateMixin,
        AuroraAdaptiveContentMixin<AuroraPersonCard> {
  final PageController _galleryController = PageController();

  // Interactive drag state.
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  // Spring / fling animation state. One controller drives both: the
  // current tween maps its 0 -> 1 value onto an Offset path.
  late final AnimationController _springController;
  Tween<Offset>? _springTween;
  bool _springing = false;
  bool _springIsFling = false;
  bool _flingToRight = false;
  Timer? _springCeilingTimer;

  // Tap-scale state (interactive mode only).
  bool _pressed = false;

  // Online-dot pulse (2s loop).
  late final AnimationController _pulseController;

  @override
  ImageProvider? get auroraContentImageProvider =>
      widget.images.isEmpty ? null : widget.images.first;

  @override
  Color? get auroraContentColorOverride => widget.contentColor;

  @override
  void initState() {
    super.initState();
    _springController = AnimationController(vsync: this);
    _springController.addListener(_onSpringTick);
    _pulseController = AnimationController(
      vsync: this,
      duration: AuroraMotion.onlinePulse,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncOnlinePulse();
  }

  @override
  void didUpdateWidget(covariant AuroraPersonCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncOnlinePulse();
  }

  void _syncOnlinePulse() {
    final shouldPulse =
        widget.isOnline && !MediaQuery.of(context).disableAnimations;
    if (shouldPulse && !_pulseController.isAnimating) {
      _pulseController.repeat();
    } else if (!shouldPulse && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _springController.dispose();
    _springCeilingTimer?.cancel();
    _pulseController.dispose();
    _galleryController.dispose();
    super.dispose();
  }

  void _onSpringTick() {
    if (!_springing || _springTween == null) return;
    setState(() {
      _dragOffset = _springTween!.evaluate(_springController);
    });
    // Spring-back settles here; fling-off settles in its own .then().
    if (!_springIsFling && _springController.isCompleted) {
      _finishSpring();
    }
  }

  void _finishSpring() {
    if (!_springing) return;
    _springing = false;
    _springCeilingTimer?.cancel();
    _springTween = null;
    setState(() {
      _dragOffset = Offset.zero;
      _isDragging = false;
    });
    widget.onSwipeEnd?.call();
  }

  void _cancelSpring() {
    _springController.stop();
    _springing = false;
    _springCeilingTimer?.cancel();
    _springTween = null;
  }

  void _armCeilingTimer() {
    _springCeilingTimer?.cancel();
    _springCeilingTimer = Timer(AuroraMotion.springCeiling, () {
      if (!_springing || !mounted) return;
      _springController.stop();
      // A fling that never settled still leaves the card: snap it off
      // in its direction; a spring-back snaps home.
      if (_springIsFling) {
        _springing = false;
        _springTween = null;
        _dragOffset = Offset.zero;
        _isDragging = false;
        if (_flingToRight) {
          widget.onLike?.call();
        } else {
          widget.onNope?.call();
        }
        widget.onSwipeEnd?.call();
      } else {
        _finishSpring();
      }
    });
  }

  void _startSpringBack(double velocityX) {
    _springTween = Tween<Offset>(begin: _dragOffset, end: Offset.zero);
    _springing = true;
    _springIsFling = false;
    final dx = _dragOffset.dx;
    // SpringSimulation velocity is in units of the 0 -> 1 range per
    // second: d(value)/dt = -vx/dx at the start of the return.
    final v = dx.abs() > 1
        ? (-velocityX / dx).clamp(-5.0, 5.0).toDouble()
        : 0.0;
    _springController.reset();
    _springController.animateWith(
      SpringSimulation(AuroraPhysics.swipeSpringBack, 0, 1, v),
    );
    _armCeilingTimer();
  }

  void _flingOff({required bool toRight, required double velocityX}) {
    final width =
        context.size?.width ?? MediaQuery.of(context).size.width;
    final targetX = toRight ? width * 1.5 : -width * 1.5;
    final distance = (targetX - _dragOffset.dx).abs();
    final speed = velocityX.abs() < 1 ? 800.0 : velocityX.abs();
    // Duration from distance / speed, clamped to [150, 600]ms.
    final durationMs =
        (distance / speed * 1000).clamp(150.0, 600.0).round();
    _springTween = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(targetX, _dragOffset.dy * 0.5),
    );
    _springing = true;
    _springIsFling = true;
    _flingToRight = toRight;
    _armCeilingTimer();
    _springController
        .animateTo(
      1,
      duration: Duration(milliseconds: durationMs),
      curve: Curves.easeOut,
    )
        .then((_) {
      if (!mounted || !_springing || !_springIsFling) return;
      _springing = false;
      _springCeilingTimer?.cancel();
      _springTween = null;
      _dragOffset = Offset.zero;
      _isDragging = false;
      if (toRight) {
        widget.onLike?.call();
      } else {
        widget.onNope?.call();
      }
      widget.onSwipeEnd?.call();
    });
  }

  void _onDragStart(DragStartDetails details) {
    if (!widget.interactive) return;
    _cancelSpring();
    setState(() => _isDragging = true);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!widget.interactive) return;
    final width = MediaQuery.of(context).size.width;
    setState(() {
      _dragOffset = Offset(
        (_dragOffset.dx + details.delta.dx)
            .clamp(-width * 1.2, width * 1.2),
        (_dragOffset.dy + details.delta.dy)
            .clamp(-width * 0.6, width * 0.6),
      );
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (!widget.interactive) return;
    final cardWidth =
        context.size?.width ?? MediaQuery.of(context).size.width;
    final threshold = AuroraPhysics.datingReleaseThreshold(cardWidth);
    final vx = details.velocity.pixelsPerSecond.dx;
    final dx = _dragOffset.dx;
    if (dx > threshold || vx > AuroraPhysics.datingFlingVelocity) {
      HapticFeedback.mediumImpact();
      _flingOff(toRight: true, velocityX: vx);
    } else if (dx < -threshold || vx < -AuroraPhysics.datingFlingVelocity) {
      HapticFeedback.mediumImpact();
      _flingOff(toRight: false, velocityX: vx);
    } else {
      HapticFeedback.selectionClick();
      _startSpringBack(vx);
    }
  }

  void _flipPhoto({required bool next}) {
    final page = _galleryController.page?.round() ?? 0;
    final target = next
        ? (page + 1).clamp(0, widget.images.length - 1)
        : (page - 1).clamp(0, widget.images.length - 1);
    if (target == page) return;
    _galleryController.animateToPage(
      target,
      duration: AuroraMotion.standard,
      curve: AuroraMotion.standardCurve,
    );
  }

  Offset get _effectiveDragOffset => widget.interactive
      ? _dragOffset
      : (widget.externalDragOffset ?? Offset.zero);

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final rawContentColor = auroraAdaptiveContentColor;
    final clamped = rawContentColor == null
        ? null
        : AuroraContentColor.clamp(rawContentColor);
    final screenWidth = MediaQuery.of(context).size.width;
    final drag = _effectiveDragOffset;
    // Rotation = (dragX / screenWidth) * 15 degrees, max 15.
    final rotationDeg = AuroraPhysics.swipeRotation(drag.dx, screenWidth)
        .clamp(-15.0, 15.0)
        .toDouble();
    final rotation = rotationDeg * (math.pi / 180);

    Widget card = AspectRatio(
      aspectRatio: 3 / 4,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AuroraRadius.radiusCardLarge),
          boxShadow: AuroraElevation.elevation1,
        ),
        child: Material(
          shape: AuroraRadius.squircleBorder(AuroraRadius.radiusCardLarge),
          clipBehavior: Clip.antiAlias,
          color: colors.surfaceVariant,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildPhotos(),
              // Bottom gradient: rgba(0,0,0,0.8) -> transparent at 45%
              // (or the content-adaptive gradient, section 5.3).
              Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  widthFactor: 1,
                  heightFactor: 0.45,
                  child: AnimatedContainer(
                    duration: MediaQuery.of(context).disableAnimations
                        ? Duration.zero
                        : AuroraMotion.standard,
                    curve: AuroraMotion.standardCurve,
                    decoration: BoxDecoration(
                      gradient: clamped != null
                          ? AuroraContentColor.bottomGradient(clamped)
                          : const LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Color.fromRGBO(0, 0, 0, 0.8),
                                Color.fromRGBO(0, 0, 0, 0.0),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
              // LIKE / NOPE stamps (fade in after 40px drag).
              if (drag.dx > 40)
                Positioned(
                  top: 40,
                  left: 20,
                  child: Transform.rotate(
                    angle: -0.18,
                    child: Opacity(
                      opacity: AuroraPhysics.swipeStampOpacity(drag.dx),
                      child: _Stamp(text: 'LIKE', color: colors.success),
                    ),
                  ),
                ),
              if (drag.dx < -40)
                Positioned(
                  top: 40,
                  right: 20,
                  child: Transform.rotate(
                    angle: 0.18,
                    child: Opacity(
                      opacity: AuroraPhysics.swipeStampOpacity(-drag.dx),
                      child: _Stamp(text: 'NOPE', color: colors.error),
                    ),
                  ),
                ),
              if (widget.leadingBadge != null)
                Positioned(top: 16, left: 16, child: widget.leadingBadge!),
              if (widget.trailingBadge != null)
                Positioned(top: 16, right: 16, child: widget.trailingBadge!),
              if (widget.topCenterBadge != null)
                Positioned(
                  top: 40,
                  left: 0,
                  right: 0,
                  child: Center(child: widget.topCenterBadge!),
                ),
              // Name + age + status dot, location, extras.
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${widget.name}, ${widget.age}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (widget.isVerified) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.verified_rounded,
                              color: colors.secondary, size: 22),
                        ],
                        if (widget.isOnline) ...[
                          const SizedBox(width: 6),
                          _OnlineDot(pulseController: _pulseController),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: Colors.white, size: 14),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            widget.location,
                            style: AuroraTextStyles.bodyMedium.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (widget.belowLocation != null) ...[
                      const SizedBox(height: 10),
                      widget.belowLocation!,
                    ],
                  ],
                ),
              ),
              // Photo tap zones are handled by the outer GestureDetector
              // (onTapUp by position) — see the build() note above.
            ],
          ),
        ),
      ),
    );

    // Tap animation: scale 1 -> 1.03, 150ms easeOut (interactive only).
    // Photo flipping is handled in onTapUp by tap position (left/right
    // third of the top 55% flips photos) — NOT by nested detectors,
    // because a nested tap would also fire the card's own onTap.
    if (widget.interactive) {
      card = AnimatedScale(
        scale: _pressed ? 1.03 : 1.0,
        duration: AuroraMotion.micro,
        curve: AuroraMotion.microCurve,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (details) {
            setState(() => _pressed = false);
            if (widget.images.length > 1) {
              final size = context.size;
              if (size != null) {
                final pos = details.localPosition;
                if (pos.dy < size.height * 0.55) {
                  if (pos.dx < size.width * 0.35) {
                    _flipPhoto(next: false);
                    return;
                  }
                  if (pos.dx > size.width * 0.65) {
                    _flipPhoto(next: true);
                    return;
                  }
                }
              }
            }
            widget.onTap?.call();
          },
          onTapCancel: () => setState(() => _pressed = false),
          onPanStart: _onDragStart,
          onPanUpdate: _onDragUpdate,
          onPanEnd: _onDragEnd,
          child: card,
        ),
      );
    }

    return Transform.translate(
      offset: drag,
      child: Transform.rotate(
        angle: rotation,
        child: card,
      ),
    );
  }

  Widget _buildPhotos() {
    if (widget.images.isEmpty) return const AuroraBrokenImage();
    return AuroraGallery(
      images: widget.images,
      context: AuroraGalleryContext.feed,
      aspectRatio: 3 / 4,
      controller: _galleryController,
      // The card swipe owns the horizontal drag; photos flip by tap.
      physics: const NeverScrollableScrollPhysics(),
    );
  }
}

/// LIKE / NOPE stamp (spec section 3.2): fades in after 40px drag.
class _Stamp extends StatelessWidget {
  const _Stamp({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.7), width: 2.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w900,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
}

/// Online dot: 8px success circle, pulse scale 1 -> 1.4 -> 1 every 2s.
class _OnlineDot extends StatelessWidget {
  const _OnlineDot({required this.pulseController});

  final AnimationController pulseController;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return AnimatedBuilder(
      animation: pulseController,
      builder: (context, child) {
        final t = pulseController.value;
        // 1 -> 1.4 -> 1 across the 2s loop.
        final scale = 1 + 0.4 * math.sin(math.pi * t);
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: colors.success,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
