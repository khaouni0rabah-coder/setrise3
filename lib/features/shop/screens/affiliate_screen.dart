import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class AffiliateScreen extends StatelessWidget {
  const AffiliateScreen({super.key});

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
                  Text('برنامج التسويق بالعمولة', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 18)),
                  const SizedBox(height: 10),
                  Text('اربح 10% من كل عملية شراء عبر رابطك.', style: TextStyle(color: context.shopColors.textSecondary)),
                  const SizedBox(height: 16),
                  Text('رابط الإحالة الخاص بك:', style: TextStyle(color: context.shopColors.textSecondary, fontSize: 12)),
                  Text('https://setrise.shop/ref/yourID', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 14)),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => FeatureNotice.unavailable(context, 'affiliate screen'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(12)),
                      child: Text('نسخ الرابط', style: TextStyle(color: context.shopColors.onBrandViolet)),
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
    Text('التسويق بالعمولة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
