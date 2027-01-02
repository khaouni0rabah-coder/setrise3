import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../services/cart_service.dart';
import '../services/shop_service.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import 'cart_controls.dart';
import 'price_tag.dart';
import 'product_art.dart';
import 'rating_stars.dart';
import 'shop_shimmer.dart';

/// بطاقة المنتج للشبكة: فن ثابت النسبة، شارات صادقة فوق الصورة،
/// مفضلة حية من ShopService، إضافة للسلة حقيقية من CartService،
/// وحالة نفاد كاملة. لا حركة دخول لكل صف عند التمرير (بوابة التكرار).
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.shop,
    required this.cart,
    required this.onTap,
    this.onNeedVariant,
    this.onAdded,
  });

  final Product product;
  final ShopService shop;
  final CartService cart;
  final VoidCallback onTap;
  final void Function(Product product)? onNeedVariant;
  final void Function(AddResult result)? onAdded;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final out = product.outOfStock;

    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ProductArt(product: product),
                ),
                if (product.hasDiscount)
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: DiscountChip(
                      percent: product.discountPercent,
                      solid: true,
                      flash: product.isFlashDeal,
                    ),
                  ),
                PositionedDirectional(
                  top: 4,
                  end: 4,
                  child: _WishlistButton(product: product, shop: shop),
                ),
                if (product.freeShipping && !out)
                  PositionedDirectional(
                    bottom: 8,
                    start: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.successSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.local_shipping_rounded,
                              size: 11, color: p.successDeep),
                          const SizedBox(width: 3),
                          Text(
                            'شحن مجاني',
                            style: text.labelSmall!.copyWith(
                              color: p.successDeep,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (out)
                  Positioned.fill(
                    child: ColoredBox(
                      color: p.canvas.withOpacity(0.55),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.outline),
                          ),
                          child: Text(
                            'نفدت الكمية',
                            style: text.labelMedium!
                                .copyWith(color: p.ink),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall!.copyWith(
                      color: p.ink,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      RatingBadge(rating: product.rating),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'بيع ${ShopFormat.compact(product.soldCount)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelSmall,
                        ),
                      ),
                    ],
                  ),
                  if (product.codAvailable) ...[
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.payments_outlined,
                            size: 12, color: p.trust),
                        const SizedBox(width: 3),
                        Text(
                          'دفع عند الاستلام',
                          style: text.labelSmall!.copyWith(
                            color: p.trust,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 7),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: PriceTag(
                          price: product.price,
                          compareAt: product.compareAtPrice,
                          showDiscount: false,
                        ),
                      ),
                      AddToCartButton(
                        product: product,
                        cart: cart,
                        compact: true,
                        onNeedVariant: onNeedVariant,
                        onResult: onAdded,
                      ),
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

class _WishlistButton extends StatelessWidget {
  const _WishlistButton({required this.product, required this.shop});

  final Product product;
  final ShopService shop;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return ListenableBuilder(
      listenable: shop,
      builder: (context, _) {
        final saved = shop.isWishlisted(product.id);
        return Semantics(
          button: true,
          toggled: saved,
          label: saved ? 'إزالة من المفضلة' : 'أضف للمفضلة',
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                ShopHaptics.threshold();
                shop.toggleWishlist(product.id);
              },
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: p.surface.withOpacity(0.92),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: p.scrim.withOpacity(0.10),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(saved),
                        tween: Tween(begin: 0.7, end: 1),
                        duration:
                            ShopMotion.d(context, ShopMotion.standard),
                        curve: ShopMotion.pop,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: AnimatedSwitcher(
                          duration:
                              ShopMotion.d(context, ShopMotion.micro),
                          child: Icon(
                            saved
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            key: ValueKey(saved),
                            size: 18,
                            color: saved ? p.deal : p.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// سكيلتون بطاقة المنتج — يطابق هندسة البطاقة الحقيقية لمنع القفز.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: ShopShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const AspectRatio(aspectRatio: 1, child: SkeletonBox(radius: 0)),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(height: 12),
                  const SizedBox(height: 6),
                  const FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 0.6,
                    child: SkeletonBox(height: 12),
                  ),
                  const SizedBox(height: 10),
                  const FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 0.45,
                    child: SkeletonBox(height: 10),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(
                        child: FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: 0.7,
                          child: SkeletonBox(height: 18),
                        ),
                      ),
                      SkeletonBox(width: 40, height: 40, radius: 12),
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
