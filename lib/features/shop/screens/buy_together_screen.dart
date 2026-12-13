import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class BuyTogetherScreen extends StatelessWidget {
  const BuyTogetherScreen({super.key});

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
                decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(16)),
                child: Column(children: [
                  Text('اشتري معًا ووفر', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 18)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: Center(child: Text('📱', style: TextStyle(fontSize: 48)))),
                    Icon(Icons.add, color: context.shopColors.textSecondary),
                    Expanded(child: Center(child: Text('🎧', style: TextStyle(fontSize: 48)))),
                  ]),
                  const SizedBox(height: 12),
                  Text('\$150 بدلاً من \$180', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => FeatureNotice.unavailable(context, 'buy together screen'),
                    child: Container(
                      width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(12)),
                      child: Center(child: Text('أضف الاثنين للسلة', style: TextStyle(color: context.shopColors.onBrandViolet))),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('اشتري معًا', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
