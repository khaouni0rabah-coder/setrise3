import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class DeliveryInsuranceScreen extends StatelessWidget {
  const DeliveryInsuranceScreen({super.key});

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
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('تأمين الشحن', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Text('\$2.99', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 24, fontWeight: FontWeight.w900)),
                  Text('استرد كامل المبلغ في حال فقدان الشحنة.', style: TextStyle(color: context.shopColors.textSecondary)),
                ]),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => FeatureNotice.unavailable(context, 'delivery insurance screen'),
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text('أضف التأمين', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
                ),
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
    Text('تأمين التوصيل', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
