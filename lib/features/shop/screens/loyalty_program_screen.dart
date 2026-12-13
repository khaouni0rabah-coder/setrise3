import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class LoyaltyProgramScreen extends StatelessWidget {
  const LoyaltyProgramScreen({super.key});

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
              Icon(Icons.card_giftcard, size: 80, color: context.shopColors.brandViolet),
              const SizedBox(height: 16),
              Text('برنامج الولاء', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('لديك 250 نقطة', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: 0.5, color: context.shopColors.brandViolet, backgroundColor: context.shopColors.surface),
              const SizedBox(height: 20),
              Text('استبدل نقاطك:', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.discount, color: context.shopColors.brandViolet),
                title: Text('خصم \$5', style: TextStyle(color: context.shopColors.textPrimary)),
                subtitle: Text('100 نقطة', style: TextStyle(color: context.shopColors.textSecondary)),
                onTap: () => FeatureNotice.unavailable(context, 'loyalty program screen'),
              ),
              ListTile(
                leading: Icon(Icons.discount, color: context.shopColors.brandViolet),
                title: Text('خصم \$15', style: TextStyle(color: context.shopColors.textPrimary)),
                subtitle: Text('250 نقطة', style: TextStyle(color: context.shopColors.textSecondary)),
                onTap: () => FeatureNotice.unavailable(context, 'loyalty program screen'),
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
    Text('برنامج الولاء', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
