import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class ShopProfileScreen extends StatelessWidget {
  final String sellerName;
  const ShopProfileScreen({super.key, required this.sellerName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            const SizedBox(height: 20),
            CircleAvatar(radius: 40, backgroundColor: context.shopColors.surface, child: Icon(Icons.store, size: 40, color: context.shopColors.brandViolet)),
            const SizedBox(height: 12),
            Text(sellerName, style: TextStyle(color: context.shopColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text('تقييم 4.5 | 230 منتج', style: TextStyle(color: context.shopColors.textSecondary)),
            const SizedBox(height: 20),
            // أزرار متابعة المتجر
            GestureDetector(
              onTap: () => FeatureNotice.unavailable(context, 'shop profile screen'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(20)),
                child: Text('متابعة المتجر', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800)),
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
    ]),
  );
}
