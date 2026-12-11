/// Aurora UI v4.0 — Shop Card (spec section 9.5).
///
/// ~half screen width (2-column grid), 1:1 image ratio, radius 18px
/// squircle. Grid thumbnail: single image only — the full Gallery
/// component appears in the product detail view, not here. Text area:
/// 12px inner padding. Product name bodyMedium SemiBold maxLines 1.
/// Rating: 5 stars @ 12px, filled = warning, empty = divider.
/// Price in price style; discounted -> original price in priceStrike
/// alongside. Discount badge: top corner, warning background (never
/// like-red), white overline text. Cart button: floating 40px circle,
/// primary bg with onPrimary icon, bounce on add (550ms elasticOut).
/// Shop top edge: 2px hairline in the product photo's clamped dominant
/// color at 40% opacity (section 5.3) when a content color is supplied.
/// Image failure: section 17 treatment (surfaceVariant + 32px
/// broken-image icon).
library;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_effects.dart';
import '../theme/app_motion.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';
import 'aurora_cards.dart';

/// Aurora Shop Card (marketplace grid item).
class AuroraShopCard extends StatefulWidget {
  const AuroraShopCard({
    super.key,
    this.image,
    this.imagePlaceholder,
    required this.name,
    this.rating = 0,
    this.reviewCount = 0,
    required this.priceLabel,
    this.originalPriceLabel,
    this.discountLabel,
    this.contentColor,
    this.onTap,
    required this.onAddToCart,
  });

  /// Product photo. When null, [imagePlaceholder] (or the section 17
  /// broken-image treatment) fills the 1:1 image area instead.
  final ImageProvider? image;

  /// Shown in the image area when [image] is null — e.g. an emoji
  /// stand-in for catalogues without real photos.
  final Widget? imagePlaceholder;

  final String name;

  /// 0–5. Rendered as 5 stars @ 12px (filled warning, empty divider).
  final double rating;
  final int reviewCount;

  /// Pre-formatted price (e.g. "\$1200"). Original price, when present,
  /// is shown in priceStrike alongside.
  final String priceLabel;
  final String? originalPriceLabel;

  /// Discount badge text (e.g. "-20%"). When null and
  /// [originalPriceLabel] is set, no badge is shown — pass a label to
  /// show one.
  final String? discountLabel;

  /// Raw dominant color of the product photo (optional). Clamped
  /// inside the card; drives the 2px top-edge hairline.
  final Color? contentColor;

  final VoidCallback? onTap;
  final VoidCallback onAddToCart;

  @override
  State<AuroraShopCard> createState() => _AuroraShopCardState();
}

class _AuroraShopCardState extends State<AuroraShopCard>
    with SingleTickerProviderStateMixin,
        AuroraAdaptiveContentMixin<AuroraShopCard> {
  late final AnimationController _cartController;
  late final Animation<double> _cartScale;

  @override
  ImageProvider? get auroraContentImageProvider => widget.image;

  @override
  Color? get auroraContentColorOverride => widget.contentColor;

  @override
  void initState() {
    super.initState();
    // Cart bounce on add: 550ms elasticOut (section 3.1 bouncy).
    // A 1 -> 1.3 elasticOut tween overshoots, then settles at 1.3;
    // a second phase returns to 1.0 — implemented as a sequence.
    _cartController = AnimationController(
      vsync: this,
      duration: AuroraMotion.bouncy,
    );
    _cartScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.3),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.3, end: 1.0),
        weight: 60,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _cartController,
        curve: AuroraMotion.bouncyCurve,
      ),
    );
  }

  @override
  void dispose() {
    _cartController.dispose();
    super.dispose();
  }

  void _onAddToCart() {
    AuroraHaptics.medium();
    if (!MediaQuery.of(context).disableAnimations) {
      _cartController.forward(from: 0);
    }
    widget.onAddToCart();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final rawContentColor = auroraAdaptiveContentColor;
    final clamped = rawContentColor == null
        ? null
        : AuroraContentColor.clamp(rawContentColor);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: widget.onTap,
      child: Material(
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(AuroraRadius.radiusShop),
          // Hairline card border: 1px divider @ 60% (Dark); full
          // divider in Light where surfaceVariant is white.
          side: BorderSide(
            color: colors.divider
                .withOpacity(isDark ? 0.60 : 1.0),
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        color: colors.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (widget.image != null)
                    Image(
                      image: widget.image!,
                      fit: BoxFit.cover,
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
                  else if (widget.imagePlaceholder != null)
                    Container(
                      color: colors.surfaceVariant,
                      child: Center(child: widget.imagePlaceholder!),
                    )
                  else
                    const AuroraBrokenImage(),
                  // Shop top edge: 2px hairline in the clamped content
                  // color at 40% opacity (section 5.3).
                  if (clamped != null)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: AnimatedContainer(
                        duration: MediaQuery.of(context).disableAnimations
                            ? Duration.zero
                            : AuroraMotion.standard,
                        curve: AuroraMotion.standardCurve,
                        height: 2,
                        color: clamped.withOpacity(0.40),
                      ),
                    ),
                  // Discount badge: top corner, warning bg (never
                  // like-red), white overline text.
                  if (widget.discountLabel != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: colors.warning,
                          borderRadius: BorderRadius.circular(
                              AuroraRadius.radiusPill),
                        ),
                        child: Text(
                          widget.discountLabel!,
                          style: AuroraTextStyles.overline
                              .copyWith(color: colors.onWarning),
                        ),
                      ),
                    ),
                  // Cart button: floating 40px circle, primary bg,
                  // onPrimary icon, bounce on add.
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: AnimatedBuilder(
                      animation: _cartScale,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _cartScale.value,
                          child: child,
                        );
                      },
                      child: GestureDetector(
                        onTap: _onAddToCart,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                            boxShadow: AuroraElevation.elevation1,
                          ),
                          child: Icon(
                            Icons.shopping_cart_rounded,
                            color: colors.onPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.name,
                    style: AuroraTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _StarRow(rating: widget.rating),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          widget.reviewCount > 0
                              ? '${widget.rating.toStringAsFixed(1)} (${widget.reviewCount})'
                              : widget.rating.toStringAsFixed(1),
                          style: AuroraTextStyles.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.priceLabel,
                          style: AuroraTextStyles.price.copyWith(
                            color: colors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (widget.originalPriceLabel != null) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            widget.originalPriceLabel!,
                            style: AuroraTextStyles.priceStrike.copyWith(
                              color: colors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rating stars: 5 stars @ 12px, filled = warning, empty = divider.
class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final filled = rating.round().clamp(0, 5);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        return Icon(
          Icons.star_rounded,
          size: 12,
          color: i < filled ? colors.warning : colors.divider,
        );
      }),
    );
  }
}
