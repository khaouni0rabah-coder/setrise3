import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';
import 'installment_payment_screen.dart';

class CartWithInstallments extends StatelessWidget {
  const CartWithInstallments({super.key});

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
                  Row(children: [
                    Text('الإجمالي', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
                    Spacer(),
                    Text('\$1200', style: TextStyle(color: context.shopColors.brandViolet, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    GestureDetector(
                      onTap: () => FeatureNotice.unavailable(context, 'cart with installments'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                        child: Text('ادفع الآن', style: TextStyle(color: context.shopColors.onBrandViolet)),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InstallmentPaymentScreen(totalAmount: 1200))),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: context.shopColors.brandViolet)),
                        child: Text('تقسيط', style: TextStyle(color: context.shopColors.brandViolet)),
                      ),
                    ),
                  ]),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
      const SizedBox(width: 12),
      Text('السلة والتقسيط', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
