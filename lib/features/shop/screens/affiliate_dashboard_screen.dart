import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class AffiliateDashboardScreen extends StatelessWidget {
  const AffiliateDashboardScreen({super.key});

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
              Row(children: [
                _stat(context, 'الأرباح', '\$340'),
                const SizedBox(width: 12),
                _stat(context, 'النقرات', '1.2K'),
              ]),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('رابط الإحالة', style: TextStyle(color: context.shopColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text('https://setrise.shop/ref/yourID', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 14)),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => FeatureNotice.unavailable(context, 'affiliate dashboard screen'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(8)),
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

  Widget _stat(BuildContext context, String label, String value) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Text(value, style: TextStyle(color: context.shopColors.brandViolet, fontSize: 28, fontWeight: FontWeight.w900)),
        Text(label, style: TextStyle(color: context.shopColors.textSecondary)),
      ]),
    ),
  );

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('التسويق بالعمولة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
