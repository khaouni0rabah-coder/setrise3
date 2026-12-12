import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ShippingInfoScreen extends StatelessWidget {
  const ShippingInfoScreen({super.key});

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
                  Text('معلومات الشحن', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800)),
                  SizedBox(height: 10),
                  Text('- توصيل عادي: 3-5 أيام عمل (مجاني للطلبات فوق 100 دج)', style: TextStyle(color: context.shopColors.textSecondary)),
                  Text('- توصيل سريع: 1-2 يوم عمل (رسوم إضافية)', style: TextStyle(color: context.shopColors.textSecondary)),
                  Text('- التوصيل للمدن الكبرى: الجزائر، وهران، قسنطينة', style: TextStyle(color: context.shopColors.textSecondary)),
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
    Text('الشحن', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
