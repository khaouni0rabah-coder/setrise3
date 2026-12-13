import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class SellOnSetRiseScreen extends StatelessWidget {
  const SellOnSetRiseScreen({super.key});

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
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(16)),
                child: Column(children: [
                  Icon(Icons.storefront, size: 64, color: context.shopColors.brandViolet),
                  const SizedBox(height: 12),
                  Text('ابدأ البيع على SetRise', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('افتح متجرك الخاص وابدأ في بيع منتجاتك لملايين المستخدمين.', textAlign: TextAlign.center, style: TextStyle(color: context.shopColors.textSecondary)),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => FeatureNotice.unavailable(context, 'sell on setrise screen'),
                    child: Container(
                      width: double.infinity, height: 52,
                      decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                      child: Center(child: Text('سجل كبائع', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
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
  ]);
}
