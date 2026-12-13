import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// A placeholder route retained for navigation compatibility. It is not an
/// order receipt: checkout/payment is not connected in this build.
class OrderConfirmationScreen extends StatelessWidget {
  final String orderId;
  const OrderConfirmationScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final colors = context.shopColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        title: const Text('حالة الطلب'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, color: colors.warning, size: 72),
              const SizedBox(height: 18),
              Text(
                'لم يتم تأكيد أي طلب',
                style: TextStyle(color: colors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                'الدفع وخدمة الطلبات غير متصلين حالياً. المعرف المعروض ($orderId) مرجع تجريبي فقط؛ لم يتم خصم أي مبلغ أو إنشاء طلب.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('العودة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
