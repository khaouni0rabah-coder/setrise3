/// Aurora UI v4.0 — Story Card (spec section 9.1).
///
/// 104 x 150 (~9:16), radius 22px squircle, 3px gradient ring.
/// Unviewed: primary -> secondary gradient at 135 degrees + a solid 4px
/// dot (textPrimary) at the top-right of the ring. Viewed: divider
/// color, no gradient, no dot — the dot's absence is the second,
/// non-color cue for colorblind users. Live: success -> info gradient
/// at 135 degrees, gentle pulse every 1.5s on the red-dot badge.
/// Bottom gradient over the image + content-adaptive tint (section 5)
/// when a content color is supplied. Name pill: overline style,
/// rgba(background, 0.55) + 6px blur, 9px/5px padding, bottom corner
/// with 8px margin. Status badge: top corner, 14px, 8px margin.
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_effects.dart';
import '../theme/app_motion.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';
import 'aurora_cards.dart';

/// Aurora Story Card.
class AuroraStoryCard extends StatefulWidget {
  const AuroraStoryCard({
    super.key,
    this.image,
    this.imageUrl,
    this.placeholder,
    required this.name,
    this.isViewed = false,
    this.isLive = false,
    this.isOwn = false,
    this.onTap,
    this.contentColor,
    this.width = 104,
    this.height = 150,
  });

  /// Photo for the card. Takes precedence over [imageUrl].
  final ImageProvider? image;

  /// Convenience: network URL for the photo (used when [image] is null).
  final String? imageUrl;

  /// Optional content shown when no image provider is available.
  final Widget? placeholder;

  /// Name shown in the bottom pill.
  final String name;

  /// Viewed stories lose the gradient ring AND the dot.
  final bool isViewed;

  /// Live stories use the success -> info ring + pulsing red-dot badge.
  final bool isLive;

  /// Own story (add): dashed-outline treatment with a + button,
  /// adapted from the empty-story-rail state (spec section 17).
  final bool isOwn;

  final VoidCallback? onTap;

  /// Raw dominant color of the photo (optional). It is clamped inside
  /// the card via [AuroraContentColor.clamp] and used for the
  /// content-adaptive bottom gradient (spec section 5.3). When null,
  /// the plain rgba(0,0,0,0.75) -> transparent @55% gradient is used.
  final Color? contentColor;

  /// Spec size: 104 x 150 (~9:16).
  final double width;
  final double height;

  @override
  State<AuroraStoryCard> createState() => _AuroraStoryCardState();
}

class _AuroraStoryCardState extends State<AuroraStoryCard>
    with SingleTickerProviderStateMixin,
        AuroraAdaptiveContentMixin<AuroraStoryCard> {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    // Live badge: gentle pulse every 1.5s (spec section 9.1).
    _pulseController = AnimationController(
      vsync: this,
      duration: AuroraMotion.livePulse,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLivePulse();
  }

  @override
  void didUpdateWidget(covariant AuroraStoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncLivePulse();
  }

  void _syncLivePulse() {
    final shouldPulse =
        widget.isLive && !MediaQuery.of(context).disableAnimations;
    if (shouldPulse && !_pulseController.isAnimating) {
      _pulseController.repeat();
    } else if (!shouldPulse && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  ImageProvider? get _provider =>
      widget.image ??
      (widget.imageUrl != null ? NetworkImage(widget.imageUrl!) : null);

  @override
  ImageProvider? get auroraContentImageProvider => _provider;

  @override
  Color? get auroraContentColorOverride => widget.contentColor;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final rawContentColor = auroraAdaptiveContentColor;
    final clamped = rawContentColor == null
        ? null
        : AuroraContentColor.clamp(rawContentColor);

    // Ring treatment (spec section 9.1).
    final Gradient? ringGradient = widget.isLive
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.success, colors.info],
          )
        : widget.isViewed
        ? null
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.brandViolet, colors.secondary],
          );

    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 3px gradient ring.
            Container(
              decoration: ShapeDecoration(
                shape: AuroraRadius.squircleBorder(AuroraRadius.radiusCard),
                gradient: ringGradient,
                color: ringGradient == null ? colors.divider : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Material(
                  shape: AuroraRadius.squircleBorder(
                    AuroraRadius.radiusCard - 3,
                  ),
                  clipBehavior: Clip.antiAlias,
                  color: colors.surfaceVariant,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (widget.isOwn)
                        _ownPlaceholder(colors)
                      else if (_provider != null)
                        Image(
                          image: _provider!,
                          fit: BoxFit.cover,
                          // Image placeholder -> loaded crossfade:
                          // 200ms linear, no movement (section 3.1).
                          frameBuilder:
                              (context, child, frame, wasSynchronouslyLoaded) {
                                if (wasSynchronouslyLoaded) return child;
                                return AnimatedOpacity(
                                  opacity: frame == null ? 0 : 1,
                                  duration: MediaQuery.of(context).disableAnimations
                                      ? Duration.zero
                                      : AuroraMotion.imageCrossfade,
                                  curve: Curves.linear,
                                  child: child,
                                );
                              },
                          errorBuilder: (context, error, stackTrace) =>
                              const AuroraBrokenImage(),
                        )
                      else if (widget.placeholder != null)
                        widget.placeholder!
                      else
                        const AuroraBrokenImage(),
                      // Bottom gradient over the image.
                      if (!widget.isOwn)
                        Positioned.fill(
                          child: AnimatedContainer(
                            duration: MediaQuery.of(context).disableAnimations
                                ? Duration.zero
                                : AuroraMotion.standard,
                            curve: AuroraMotion.standardCurve,
                            decoration: BoxDecoration(
                              gradient: clamped != null
                                  ? AuroraContentColor.bottomGradient(clamped)
                                  : AuroraContentColor.fallbackBottomGradient,
                            ),
                          ),
                        ),
                      // Name pill: bottom corner, 8px margin.
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AuroraRadius.radiusPill,
                          ),
                          child: BackdropFilter(
                            // Small pills: 6px blur,
                            // rgba(background, 0.55) (section 6.6).
                            filter: ui.ImageFilter.blur(
                              sigmaX: AuroraGlass.pillBlur,
                              sigmaY: AuroraGlass.pillBlur,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              color: colors.background.withOpacity(
                                AuroraGlass.pillFillOpacity,
                              ),
                              child: Text(
                                widget.name,
                                style: AuroraTextStyles.overline.copyWith(
                                  color: Colors.white,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Unviewed dot: small solid 4px dot (textPrimary) at the
            // top-right of the ring. Absent when viewed (second,
            // non-color cue for colorblind users).
            if (!widget.isViewed && !widget.isOwn)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.textPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            // Live badge: 14px red dot, top corner, 8px margin,
            // gentle pulse every 1.5s.
            if (widget.isLive)
              Positioned(
                top: 8,
                right: 8,
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    // Scale 1 -> 1.3 -> 1 across the 1.5s loop.
                    final t = _pulseController.value;
                    final scale = 1 + 0.3 * (1 - (2 * t - 1).abs());
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: colors.like,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.background, width: 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Own-story placeholder: surfaceVariant + centered + button
  /// (adapted from the empty-story-rail state, spec section 17).
  Widget _ownPlaceholder(AuroraColorTokens colors) {
    return Container(
      color: colors.surfaceVariant,
      child: Center(
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.brandViolet,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.add_rounded, color: colors.onBrandViolet, size: 24),
        ),
      ),
    );
  }
}
