import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class WalletPaymentScreen extends StatelessWidget {
  final double amount;
  const WalletPaymentScreen({super.key, required this.amount});

  @override
  Widget build(BuildContext context) {
    final colors = context.shopColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTopBar(context),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.divider),
                ),
                child: Column(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined,
                        size: 64, color: colors.brandViolet),
                    const SizedBox(height: 12),
                    Text('الدفع بالمحفظة',
                        style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('رصيد المحفظة غير متاح للتحقق حالياً',
                        style: TextStyle(color: colors.textSecondary)),
                    const SizedBox(height: 8),
                    Text('المبلغ المطلوب: ${amount.toStringAsFixed(2)}',
                        style: TextStyle(color: colors.brandViolet, fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.warning.withOpacity(0.5)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: colors.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'بوابة الدفع والمحفظة غير متصلتين. لن يتم خصم أي مبلغ، وتم تعطيل تأكيد الدفع حتى ربط مزود دفع حقيقي.',
                        style: TextStyle(color: colors.textSecondary, height: 1.45),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: null,
                  child: const Text('الدفع غير متاح حالياً'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: context.shopColors.textPrimary),
          ),
          const SizedBox(width: 8),
          Text('الدفع بالمحفظة',
              style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
        ],
      );
}
