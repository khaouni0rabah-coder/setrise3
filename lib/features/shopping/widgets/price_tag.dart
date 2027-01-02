import 'package:flutter/material.dart';

import '../models/commerce_models.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';

enum PriceSize { sm, md, lg }

/// السعر بلغة المتجر: أرقام جدولية، مقارنة مشطوبة، شارة خصم محسوبة
/// من بيانات المنتج نفسها — لا خصومات مُختلقة. تبديل السعر عند تغيّر
/// الكمية حركة قصيرة تحفظ موضع الصف.
class PriceTag extends StatelessWidget {
  const PriceTag({
    super.key,
    required this.price,
    this.compareAt,
    this.size = PriceSize.md,
    this.showDiscount = true,
  });

  final double price;
  final double? compareAt;
  final PriceSize size;
  final bool showDiscount;

  bool get _hasDiscount => compareAt != null && compareAt! > price;

  int get _percent =>
      _hasDiscount ? ((1 - price / compareAt!) * 100).round() : 0;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final priceStyle = switch (size) {
      PriceSize.sm => text.titleSmall!,
      PriceSize.md => text.titleMedium!,
      PriceSize.lg => text.headlineSmall!,
    }
        .copyWith(color: p.priceColor, fontWeight: FontWeight.w800);
    final compareStyle = (size == PriceSize.lg
            ? text.bodyMedium!
            : text.labelSmall!)
        .copyWith(
      color: p.inkTertiary,
      decoration: TextDecoration.lineThrough,
      decorationColor: p.inkTertiary,
    );

    final priceText = AnimatedSwitcher(
      duration: ShopMotion.d(context, ShopMotion.micro),
      switchInCurve: ShopMotion.enter,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.3),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: Text(
        ShopFormat.price(price),
        key: ValueKey(price),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: priceStyle,
      ),
    );

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        priceText,
        if (_hasDiscount) ...[
          const SizedBox(height: 1),
          Text(ShopFormat.price(compareAt!),
              maxLines: 1, style: compareStyle),
        ],
      ],
    );

    return Semantics(
      label: _hasDiscount
          ? 'السعر ${ShopFormat.price(price)} بدلًا من '
              '${ShopFormat.price(compareAt!)}، خصم $_percent بالمئة'
          : 'السعر ${ShopFormat.price(price)}',
      excludeSemantics: true,
      child: showDiscount && _hasDiscount
          ? Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(child: column),
                const SizedBox(width: 8),
                DiscountChip(percent: _percent),
              ],
            )
          : column,
    );
  }
}

/// شارة خصم: صلبة فوق صور المنتج، ناعمة داخل النصوص.
class DiscountChip extends StatelessWidget {
  const DiscountChip({
    super.key,
    required this.percent,
    this.solid = false,
    this.flash = false,
  });

  final int percent;
  final bool solid;
  final bool flash;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: solid ? p.deal : p.dealSoft,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (flash) ...[
            Icon(Icons.bolt_rounded,
                size: 11, color: solid ? Colors.white : p.deal),
            const SizedBox(width: 1),
          ],
          Text(
            '-$percent%',
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: solid ? Colors.white : p.deal,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

/// شارة التوفير الفعلية (مقارنة + كوبون) — للسلة وإتمام الشراء.
class SavingsBadge extends StatelessWidget {
  const SavingsBadge({super.key, required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    if (amount <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: p.successSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.savings_rounded, size: 13, color: p.successDeep),
          const SizedBox(width: 4),
          Text(
            'وفّرت ${ShopFormat.price(amount)}',
            style: Theme.of(context)
                .textTheme
                .labelSmall!
                .copyWith(color: p.successDeep, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
