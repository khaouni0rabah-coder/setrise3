import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final String orderId;
  const OrderConfirmationScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.check_circle, color: context.shopColors.success, size: 80),
              const SizedBox(height: 20),
              Text('تم تأكيد الطلب!', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Text('رقم الطلب: $orderId', style: TextStyle(color: context.shopColors.textSecondary)),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Text('العودة للمتجر', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
