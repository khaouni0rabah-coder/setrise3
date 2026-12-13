import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class BoostProductScreen extends StatelessWidget {
  const BoostProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTopBar(context),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
                child: Column(children: [
                  Text('ترويج المنتج', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800)),
                  SizedBox(height: 10),
                  Text('اختر خطة الترويج المناسبة لزيادة ظهور منتجك.', style: TextStyle(color: context.shopColors.textSecondary)),
                ]),
              ),
              const SizedBox(height: 20),
              _buildPlan(context, 'يوم واحد', 5.0),
              _buildPlan(context, '3 أيام', 12.0),
              _buildPlan(context, 'أسبوع', 25.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlan(BuildContext context, String duration, double price) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: context.shopColors.divider)),
    child: Row(children: [
      Text(duration, style: TextStyle(color: context.shopColors.textPrimary)),
      const Spacer(),
      Text('\$$price', style: TextStyle(color: context.shopColors.brandViolet, fontWeight: FontWeight.w800)),
      const SizedBox(width: 10),
      GestureDetector(
        onTap: () => FeatureNotice.unavailable(context, 'boost product screen'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(12)),
          child: Text('اختيار', style: TextStyle(color: context.shopColors.onBrandViolet)),
        ),
      ),
    ]),
  );

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('ترويج', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
