import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DeliveryTrackingScreen extends StatelessWidget {
  const DeliveryTrackingScreen({super.key});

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
                  Icon(Icons.local_shipping, color: context.shopColors.brandViolet, size: 48),
                  const SizedBox(height: 12),
                  Text('طلبك في الطريق!', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 18)),
                  const SizedBox(height: 8),
                  Text('رقم التتبع: TRK12345', style: TextStyle(color: context.shopColors.textSecondary)),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: 0.6, color: context.shopColors.brandViolet),
                  const SizedBox(height: 10),
                  Text('المسافة المتبقية: 2 كم', style: TextStyle(color: context.shopColors.textSecondary)),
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
    Text('تتبع التوصيل', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
