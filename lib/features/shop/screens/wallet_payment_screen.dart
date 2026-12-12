import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class WalletPaymentScreen extends StatelessWidget {
  final double amount;
  const WalletPaymentScreen({super.key, required this.amount});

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
                  Icon(Icons.account_balance_wallet, size: 64, color: context.shopColors.brandViolet),
                  const SizedBox(height: 12),
                  Text('الدفع بالمحفظة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('رصيدك: \$500.00', style: TextStyle(color: context.shopColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text('المبلغ المطلوب: \$${amount.toStringAsFixed(2)}', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 18, fontWeight: FontWeight.w600)),
                ]),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {},
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text('تأكيد الدفع', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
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
    Text('الدفع بالمحفظة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
