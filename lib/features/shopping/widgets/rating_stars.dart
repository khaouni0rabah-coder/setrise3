import 'package:flutter/material.dart';

import '../models/commerce_models.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';

/// نجوم تقييم بتعبئة كسورية دقيقة — التعبئة تبدأ من جهة القراءة
/// (يمين في RTL) عبر AlignmentDirectional، والمعنى مكشوف لقارئ الشاشة.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 14,
    this.spacing = 2,
    this.reviewCount,
  });

  final double rating;
  final double size;
  final double spacing;
  final int? reviewCount;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final clamped = rating.clamp(0.0, 5.0);
    final label = reviewCount == null
        ? 'التقييم ${clamped.toStringAsFixed(1)} من 5'
        : 'التقييم ${clamped.toStringAsFixed(1)} من 5، '
            '${ShopFormat.compact(reviewCount!)} تقييم';
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            SizedBox(
              width: size,
              height: size,
              child: Stack(
                children: [
                  Icon(Icons.star_rounded, size: size, color: p.inkDisabled),
                  if (clamped > i)
                    ClipRect(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: (clamped - i).clamp(0.0, 1.0),
                        heightFactor: 1,
                        child: Icon(Icons.star_rounded,
                            size: size, color: p.star),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// شارة مضغوطة: نجمة + قيمة (+ عدد اختياري) — لبطاقات الشبكة.
class RatingBadge extends StatelessWidget {
  const RatingBadge({
    super.key,
    required this.rating,
    this.reviewCount,
    this.size = 12,
  });

  final double rating;
  final int? reviewCount;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Semantics(
      label: 'التقييم ${rating.toStringAsFixed(1)} من 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: size + 2, color: p.star),
          const SizedBox(width: 2),
          Text(
            rating.toStringAsFixed(1),
            style: Theme.of(context)
                .textTheme
                .labelSmall!
                .copyWith(color: p.ink, fontWeight: FontWeight.w800),
          ),
          if (reviewCount != null) ...[
            const SizedBox(width: 3),
            Text('(${ShopFormat.compact(reviewCount!)})',
                style: Theme.of(context).textTheme.labelSmall),
          ],
        ],
      ),
    );
  }
}

/// مُدخل تقييم تفاعلي 1..5 بالنقر والسحب الأفقي، مع Semantics slider
/// وأفعال زيادة/نقصان لقارئ الشاشة. 0 = لم يُحدد بعد.
class RatingInput extends StatelessWidget {
  const RatingInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 36,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  void _pick(BuildContext context, double dx, double width) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final logical = rtl ? width - dx : dx;
    final star = (logical / (width / 5)).ceil().clamp(1, 5);
    if (star != value) {
      ShopHaptics.select();
      onChanged(star);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Semantics(
      slider: true,
      label: 'تقييمك بالنجوم',
      value: value == 0 ? 'لم يُحدد' : '$value من 5',
      onIncrease: value < 5 ? () => onChanged(value + 1) : null,
      onDecrease: value > 1 ? () => onChanged(value - 1) : null,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : size * 5 + 24;
            return SizedBox(
              height: size + 8,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _pick(context, d.localPosition.dx, width),
                onHorizontalDragUpdate: (d) =>
                    _pick(context, d.localPosition.dx, width),
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(value),
                    tween: Tween(begin: 0.85, end: 1),
                    duration: ShopMotion.d(context, ShopMotion.fast),
                    curve: ShopMotion.pop,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 1; i <= 5; i++) ...[
                          if (i > 1) const SizedBox(width: 6),
                          Icon(
                            i <= value
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: size,
                            color: i <= value ? p.star : p.inkDisabled,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
