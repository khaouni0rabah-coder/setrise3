import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';
import '../data/mock_coupons.dart';
import '../widgets/cart_item.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';

class AdvancedCartScreen extends StatefulWidget {
  const AdvancedCartScreen({super.key});

  @override
  State<AdvancedCartScreen> createState() => _AdvancedCartScreenState();
}

class _AdvancedCartScreenState extends State<AdvancedCartScreen> {
  String? _appliedCoupon;

  void _applyCoupon(String code) {
    setState(() => _appliedCoupon = code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  CartItemWidget(item: CartItemModel(product: ProductModel(id: 'p1', name: 'هاتف ذكي Pro Max', description: '', price: 1200, images: ['assets/images/shop/smartphone.jpg'], category: '', sellerId: '', sellerName: '', rating: 0, reviewCount: 0, stock: 1))),
                  const SizedBox(height: 20),
                  // كوبونات متاحة
                  Text('الكوبونات المتاحة', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  ...mockCoupons.map((c) => ListTile(
                    leading: Icon(Icons.card_giftcard, color: context.shopColors.brandViolet),
                    title: Text(c['code'] as String, style: TextStyle(color: context.shopColors.textPrimary)),
                    subtitle: Text('خصم ${c['discount']}%', style: TextStyle(color: context.shopColors.textSecondary)),
                    trailing: _appliedCoupon == c['code']
                        ? Icon(Icons.check, color: context.shopColors.success)
                        : TextButton(onPressed: () => _applyCoupon(c['code'] as String), child: const Text('تطبيق')),
                  )),
                  const SizedBox(height: 20),
                  // مشاركة السلة
                  GestureDetector(
                    onTap: () => FeatureNotice.unavailable(context, 'advanced cart screen'),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        Icon(Icons.share, color: context.shopColors.brandViolet),
                        SizedBox(width: 10),
                        Text('مشاركة السلة', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: context.shopColors.surface, border: Border(top: BorderSide(color: context.shopColors.divider))),
              child: Row(children: [
                Text('الإجمالي: ', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 18)),
                const Spacer(),
                Text('\$${_appliedCoupon != null ? 1200 * (1 - (_appliedCoupon == 'BIG50' ? 0.5 : _appliedCoupon == 'SALE20' ? 0.2 : 0.1)) : 1200}', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => FeatureNotice.unavailable(context, 'advanced cart screen'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                    child: Text('الدفع', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800)),
                  ),
                ),
              ]),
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
      Text('سلتي', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
