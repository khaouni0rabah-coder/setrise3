import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../services/cart_service.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/product_card.dart';
import '../widgets/shop_feedback.dart';
import '../widgets/variant_sheet.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

/// المفضلة: شبكة حية من ShopService، فرز محلي، إضافة الكل للسلة
/// (تتخطى النافد وتحترم المخزون)، وتفريغ كامل بتراجع حقيقي.
enum _WishSort { added, priceLow, priceHigh, rating, discount }

extension _WishSortX on _WishSort {
  String get label => switch (this) {
        _WishSort.added => 'كما أُضيفت',
        _WishSort.priceLow => 'السعر: الأقل أولًا',
        _WishSort.priceHigh => 'السعر: الأعلى أولًا',
        _WishSort.rating => 'الأعلى تقييمًا',
        _WishSort.discount => 'أقوى خصم',
      };
}

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key, this.onBrowse});

  final VoidCallback? onBrowse;

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  _WishSort _sort = _WishSort.added;

  List<Product> _sorted(List<Product> source) {
    final list = List<Product>.of(source);
    switch (_sort) {
      case _WishSort.added:
        break; // LinkedHashSet يحفظ ترتيب الإضافة
      case _WishSort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _WishSort.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case _WishSort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case _WishSort.discount:
        list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    }
    return list;
  }

  void _openProduct(Product product) {
    Navigator.push(
      context,
      ShopMotion.route(
          ProductDetailScreen(product: product, productId: product.id)),
    );
  }

  void _toastResult(AddResult result) {
    switch (result) {
      case AddResult.added:
      case AddResult.merged:
        ShopToast.show(context, 'أضيفت إلى السلة',
            tone: ShopToastTone.success);
      case AddResult.cappedAtStock:
        ShopToast.show(context, 'أضفنا الحد المتاح من المخزون فقط',
            tone: ShopToastTone.warning);
      case AddResult.outOfStock:
        ShopToast.show(context, 'نفدت الكمية من هذا المنتج',
            tone: ShopToastTone.danger);
    }
  }

  Future<void> _needVariant(Product product) async {
    final s = ShopScope.of(context);
    final result = await VariantSheet.show(context,
        product: product, cart: s.cart);
    if (result != null && mounted) _toastResult(result);
  }

  void _addAll() {
    final s = ShopScope.of(context);
    final products = s.shop.wishlistProducts;
    var added = 0;
    var skipped = 0;
    for (final product in products) {
      if (product.outOfStock) {
        skipped++;
        continue;
      }
      // الخيارات الافتراضية = أول خيار في كل مجموعة (نفس سلوك زر الإضافة).
      final options = {
        for (final g in product.variantGroups) g.id: g.options.first.id,
      };
      final result = s.cart.add(product, options: options);
      if (result == AddResult.outOfStock) {
        skipped++;
      } else {
        added++;
      }
    }
    if (added > 0) {
      ShopHaptics.confirm();
      ShopToast.show(
        context,
        skipped > 0
            ? 'أُضيفت $added منتجات — $skipped غير متوفر حاليًا'
            : 'أُضيفت $added منتجات إلى السلة',
        tone: ShopToastTone.success,
        actionLabel: 'عرض السلة',
        onAction: () => Navigator.push(
            context, ShopMotion.route(const CartScreen())),
      );
    } else {
      ShopToast.show(context, 'كل المنتجات المحفوظة غير متوفرة حاليًا',
          tone: ShopToastTone.warning);
    }
  }

  Future<void> _clearAll() async {
    final s = ShopScope.of(context);
    final p = context.shop;
    final ids = s.shop.wishlistProducts.map((e) => e.id).toList();
    if (ids.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تفريغ المفضلة؟'),
        content: Text('سيُزال ${ids.length} منتجات من قائمتك.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: p.deal),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تفريغ'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    for (final id in ids) {
      s.shop.toggleWishlist(id);
    }
    ShopHaptics.threshold();
    ShopToast.show(
      context,
      'أُفرغت المفضلة (${ids.length})',
      actionLabel: 'تراجع',
      onAction: () {
        for (final id in ids) {
          if (!s.shop.isWishlisted(id)) s.shop.toggleWishlist(id);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([s.shop, s.cart]),
      builder: (context, _) {
        final products = _sorted(s.shop.wishlistProducts);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('المفضلة'),
                if (products.isNotEmpty)
                  Text('${products.length} منتج محفوظ',
                      style: text.labelSmall),
              ],
            ),
            actions: [
              if (products.isNotEmpty) ...[
                PopupMenuButton<_WishSort>(
                  tooltip: 'ترتيب المفضلة',
                  onSelected: (v) => setState(() => _sort = v),
                  itemBuilder: (_) => [
                    for (final s in _WishSort.values)
                      PopupMenuItem(
                        value: s,
                        child: Row(
                          children: [
                            Text(s.label),
                            const Spacer(),
                            if (s == _sort)
                              Icon(Icons.check_rounded,
                                  size: 16, color: p.brand),
                          ],
                        ),
                      ),
                  ],
                  icon: const Icon(Icons.sort_rounded),
                ),
                IconButton(
                  tooltip: 'تفريغ المفضلة',
                  onPressed: _clearAll,
                  icon: Icon(Icons.delete_sweep_outlined, color: p.deal),
                ),
                const SizedBox(width: 4),
              ],
            ],
          ),
          body: products.isEmpty
              ? ShopEmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: 'قائمتك فارغة',
                  message:
                      'اضغط على القلب في أي منتج لحفظه هنا والرجوع إليه لاحقًا.',
                  actionLabel: 'اكتشف المنتجات',
                  onAction:
                      widget.onBrowse ?? () => Navigator.maybePop(context),
                )
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: FilledButton.tonalIcon(
                          onPressed: _addAll,
                          icon: const Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 18),
                          label: const Text('أضف الكل إلى السلة'),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverLayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.crossAxisExtent;
                          final cols = width >= 1000
                              ? 4
                              : (width >= 680 ? 3 : 2);
                          const spacing = 12.0;
                          final tileW =
                              (width - spacing * (cols - 1)) / cols;
                          final scaler =
                              MediaQuery.textScalerOf(context);
                          final infoH = scaler.scale(62) + 81;

                          return SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              crossAxisSpacing: spacing,
                              mainAxisSpacing: spacing,
                              mainAxisExtent: tileW + infoH,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (_, i) => ProductCard(
                                key: ValueKey(products[i].id),
                                product: products[i],
                                shop: s.shop,
                                cart: s.cart,
                                onTap: () => _openProduct(products[i]),
                                onNeedVariant: _needVariant,
                                onAdded: _toastResult,
                              ),
                              childCount: products.length,
                            ),
                          );
                        },
                      ),
                    ),
                    const SliverToBoxAdapter(
                        child: SizedBox(height: 32)),
                  ],
                ),
        );
      },
    );
  }
}
