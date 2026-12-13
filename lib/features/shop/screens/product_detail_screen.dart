import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';

import '../models/product_model.dart';
import '../theme/app_colors.dart';
import '../widgets/share_product_button.dart';
import '../widgets/wishlist_button.dart';
import '../widgets/shop_product_image.dart';
import '../services/cart_service.dart';
import '../controllers/wishlist_controller.dart';
import '../../comment/screens/comments_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 350,
                width: double.infinity,
                decoration: BoxDecoration(color: context.shopColors.surface),
                child: ShopProductImage(
                  source: product.images.isNotEmpty ? product.images.first : null,
                  fit: BoxFit.contain,
                  fallbackFontSize: 96,
                  fallbackColor: context.shopColors.surface,
                  width: double.infinity,
                  height: 350,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: TextStyle(
                        color: context.shopColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '\$${product.price}',
                          style: TextStyle(
                            color: context.shopColors.brandViolet,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (product.oldPrice != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            '\$${product.oldPrice}',
                            style: TextStyle(
                              color: context.shopColors.textSecondary,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      product.description,
                      style:
                          TextStyle(color: context.shopColors.textSecondary, height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.store,
                            color: context.shopColors.textSecondary, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            product.sellerName,
                            style: TextStyle(color: context.shopColors.textSecondary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CommentsScreen(
                                contextId: product.id,
                                contextName: product.name,
                                accent: context.shopColors.brandViolet,
                              ),
                            ),
                          ),
                          child: Icon(Icons.comment,
                              color: context.shopColors.brandViolet),
                        ),
                        const SizedBox(width: 12),
                        AnimatedBuilder(
                          animation: WishlistController(),
                          builder: (context, _) => WishlistButton(
                            isInWishlist: WishlistController().isInWishlist(product.id),
                            onToggle: () => WishlistController().toggle(product),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ShareProductButton(
                          productId: product.id,
                          productName: product.name,
                          description: product.description,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              if (product.stock <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('هذا المنتج غير متوفر حالياً')),
                                );
                                return;
                              }
                              CartService().addItem(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('تمت إضافة ${product.name} إلى السلة')),
                              );
                            },
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: context.shopColors.brandViolet,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  'أضف للسلة',
                                  style: TextStyle(
                                    color: context.shopColors.onBrandViolet,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => FeatureNotice.unavailable(context, 'product detail screen'),
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: context.shopColors.success,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  'اشتري الآن',
                                  style: TextStyle(
                                    color: context.shopColors.onPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (product.codAvailable) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.shopColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.handshake,
                                color: context.shopColors.success, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'الدفع عند الاستلام متاح',
                              style: TextStyle(
                                color: context.shopColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
