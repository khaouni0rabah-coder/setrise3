import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';
import '../models/product_model.dart';
import '../widgets/shop_product_image.dart';

class BuyAgainScreen extends StatelessWidget {
  const BuyAgainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // منتجات سبق شراؤها (وهمية)
    final items = [
      ProductModel(id: 'p1', name: 'هاتف ذكي Pro Max', description: '', price: 1200, images: ['assets/images/shop/smartphone.jpg'], category: '', sellerId: '', sellerName: '', rating: 4.5, reviewCount: 230, stock: 1),
      ProductModel(id: 'p2', name: 'حذاء رياضي نايك', description: '', price: 350, images: ['assets/images/shop/sneakers.jpg'], category: '', sellerId: '', sellerName: '', rating: 4.2, reviewCount: 89, stock: 1),
    ];

    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (_, i) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    ShopProductImage(
                      source: items[i].images.first,
                      width: 64,
                      height: 64,
                      fallbackFontSize: 30,
                      fallbackColor: context.shopColors.surface,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(items[i].name, style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
                      Text('\$${items[i].price}', style: TextStyle(color: context.shopColors.brandViolet)),
                    ])),
                    GestureDetector(
                      onTap: () => FeatureNotice.unavailable(context, 'buy again screen'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(12)),
                        child: Text('شراء', style: TextStyle(color: context.shopColors.onBrandViolet)),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
      const SizedBox(width: 12),
      Text('إعادة الشراء', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
