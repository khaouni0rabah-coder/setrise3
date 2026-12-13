// lib/features/shop/screens/shop_home_screen.dart
// SetRise Shop home — Aurora UI v4.0 adaptive surface and motion pass.

import 'package:flutter/material.dart';
import 'package:setrise/core/theme/app_colors.dart';
import 'package:setrise/core/theme/app_motion.dart';
import 'package:setrise/core/theme/app_radius.dart';
import 'package:setrise/core/theme/app_text_styles.dart';

import '../data/mock_categories.dart';
import '../data/mock_products.dart';
import '../models/product_model.dart';
import '../widgets/product_card.dart';
import '../controllers/shop_controller.dart';
import '../controllers/wishlist_controller.dart';
import '../services/cart_service.dart';
import 'auction_list_screen.dart';
import 'marketplace_screen.dart';
import 'food_delivery_screen.dart';
import 'cart_screen.dart';
import 'wishlist_screen.dart';
import 'search_shop_screen.dart';
import 'order_history_screen.dart';
import 'category_screen.dart';
import 'shop_all_screen.dart';

class ShopHomeScreen extends StatefulWidget {
  const ShopHomeScreen({super.key});

  @override
  State<ShopHomeScreen> createState() => _ShopHomeScreenState();
}

class _ShopHomeScreenState extends State<ShopHomeScreen> {
  final _shopCtrl = ShopController();
  final _wishlist = WishlistController();
  final _cart = CartService();

  @override
  void initState() {
    super.initState();
    _shopCtrl.loadProducts();
    _shopCtrl.addListener(_onChanged);
    _wishlist.addListener(_onChanged);
    _cart.addListener(_onChanged);
  }

  @override
  void dispose() {
    _shopCtrl.removeListener(_onChanged);
    _wishlist.removeListener(_onChanged);
    _cart.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final products = _shopCtrl.products.isNotEmpty
        ? _shopCtrl.products
        : mockProducts;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, colors),
              if (_shopCtrl.isPreviewData)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 8),
                  child: Text(
                    'كتالوج معاينة محلي — المنتجات والأسعار ليست متصلة بمتجر أو مخزون مباشر.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                  ),
                ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _quickAction(
                        icon: Icons.receipt_long_rounded,
                        label: 'طلباتي',
                        color: colors.brandViolet,
                        surface: colors.surface,
                        border: colors.divider,
                        textColor: colors.textSecondary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const OrderHistoryScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _quickAction(
                        icon: Icons.gavel_rounded,
                        label: 'المزادات',
                        color: colors.secondary,
                        surface: colors.surface,
                        border: colors.divider,
                        textColor: colors.textSecondary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AuctionListScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _quickAction(
                        icon: Icons.storefront_rounded,
                        label: 'السوق المفتوح',
                        color: colors.primary,
                        surface: colors.surface,
                        border: colors.divider,
                        textColor: colors.textSecondary,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MarketplaceScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeading(
                context,
                title: 'تصفح الفئات',
                subtitle: 'اكتشف ما تبحث عنه',
                colors: colors,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 82,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return _CategoryItem(
                      icon: category['icon']!,
                      label: category['name']!,
                      onTap: () => _openCategory(context, category['name']!),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeading(
                context,
                title: 'منتجات مميزة',
                subtitle: _shopCtrl.isLoading
                    ? 'جارٍ تحديث المنتجات'
                    : '${products.length} منتج',
                colors: colors,
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : AuroraMotion.standard,
                reverseDuration:
                    reduceMotion ? Duration.zero : AuroraMotion.micro,
                switchInCurve: AuroraMotion.standardCurve,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  final slide = animation.drive(
                    Tween<Offset>(
                      begin: const Offset(0, 0.025),
                      end: Offset.zero,
                    ).chain(
                      CurveTween(curve: AuroraMotion.standardCurve),
                    ),
                  );
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: _buildProductContent(
                  context,
                  colors: colors,
                  products: products,
                  key: ValueKey<String>(
                    _shopCtrl.isLoading
                        ? 'shop-loading'
                        : _shopCtrl.error != null
                            ? 'shop-error-${_shopCtrl.error}'
                            : 'shop-products-${products.length}',
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AuroraColorTokens colors) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: AuroraTextStyles.titleLarge.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    children: [
                      TextSpan(
                        text: 'SetRise',
                        style: TextStyle(color: colors.brandViolet),
                      ),
                      TextSpan(
                        text: ' Shop',
                        style: TextStyle(color: colors.textPrimary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'اختيارات تستحق الاكتشاف',
                  style: AuroraTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'كل الأقسام',
            icon: const Icon(Icons.grid_view_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ShopAllScreen()),
            ),
          ),
          IconButton(
            tooltip: 'البحث',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchShopScreen()),
            ),
          ),
          _CountAction(
            icon: Icons.favorite_border_rounded,
            tooltip: 'قائمة الأمنيات',
            count: _wishlist.size,
            badgeColor: colors.social,
            badgeForeground: colors.onBrandViolet,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WishlistScreen()),
            ),
          ),
          _CountAction(
            icon: Icons.shopping_bag_outlined,
            tooltip: 'سلة التسوق',
            count: _cart.totalItems,
            badgeColor: colors.brandViolet,
            badgeForeground: colors.onBrandViolet,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(
    BuildContext context, {
    required String title,
    required String subtitle,
    required AuroraColorTokens colors,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              title,
              style: AuroraTextStyles.titleMedium.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            subtitle,
            style: AuroraTextStyles.caption.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductContent(
    BuildContext context, {
    required AuroraColorTokens colors,
    required List<ProductModel> products,
    required Key key,
  }) {
    if (_shopCtrl.isLoading) {
      return SizedBox(
        key: key,
        height: 220,
        child: Center(
          child: CircularProgressIndicator(
            color: colors.secondary,
            strokeWidth: 2.4,
          ),
        ),
      );
    }

    if (_shopCtrl.error != null) {
      return SizedBox(
        key: key,
        height: 220,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              _shopCtrl.error!,
              textAlign: TextAlign.center,
              style: AuroraTextStyles.bodyMedium.copyWith(
                color: colors.error,
              ),
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      key: key,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: products.length,
      itemBuilder: (_, index) => ProductCard(product: products[index]),
    );
  }

  void _openCategory(BuildContext context, String name) {
    if (name == 'مزادات') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AuctionListScreen()),
      );
    } else if (name == 'سوق مفتوح') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MarketplaceScreen()),
      );
    } else if (name == 'طعام' || name == 'توصيل') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FoodDeliveryScreen()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CategoryScreen(categoryName: name)),
      );
    }
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
    required Color color,
    required Color surface,
    required Color border,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AuroraRadius.lg),
        side: BorderSide(color: border.withOpacity(0.72)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraTextStyles.caption.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AuroraRadius.md),
        child: SizedBox(
          width: 68,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(icon, style: const TextStyle(fontSize: 27, height: 1.15)),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AuroraTextStyles.caption.copyWith(
                  color: colors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountAction extends StatelessWidget {
  const _CountAction({
    required this.icon,
    required this.tooltip,
    required this.count,
    required this.badgeColor,
    required this.badgeForeground,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final int count;
  final Color badgeColor;
  final Color badgeForeground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon, color: colors.textPrimary),
          if (count > 0)
            PositionedDirectional(
              top: -7,
              end: -9,
              child: AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Container(
                  key: ValueKey<int>(count),
                  constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(AuroraRadius.radiusPill),
                    border: Border.all(color: colors.surface, width: 1.5),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: AuroraTextStyles.overline.copyWith(
                      color: badgeForeground,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
