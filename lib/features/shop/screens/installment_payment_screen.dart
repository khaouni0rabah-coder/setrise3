import 'package:flutter/material.dart';
import '../../../core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class InstallmentPaymentScreen extends StatefulWidget {
  final double totalAmount;
  const InstallmentPaymentScreen({super.key, required this.totalAmount});

  @override
  State<InstallmentPaymentScreen> createState() => _InstallmentPaymentScreenState();
}

class _InstallmentPaymentScreenState extends State<InstallmentPaymentScreen> {
  int _months = 3;

  @override
  Widget build(BuildContext context) {
    final monthly = widget.totalAmount / _months;
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTopBar(context),
              const SizedBox(height: 20),
              Text('المبلغ الإجمالي: \$${widget.totalAmount.toStringAsFixed(2)}', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 18)),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _buildOption(3),
                _buildOption(6),
                _buildOption(12),
              ]),
              const SizedBox(height: 20),
              Text('القسط الشهري: \$${monthly.toStringAsFixed(2)}', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 20, fontWeight: FontWeight.w800)),
              const Spacer(),
              const Text('الحساب تقديري فقط. لا توجد خدمة تمويل أو موافقة تقسيط متصلة.', style: TextStyle(color: Colors.orangeAccent, height: 1.4)),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => FeatureNotice.unavailable(context, 'تأكيد التقسيط'),
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text('تأكيد خطة التقسيط', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption(int months) => GestureDetector(
    onTap: () => setState(() => _months = months),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: _months == months ? context.shopColors.brandViolet : context.shopColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _months == months ? context.shopColors.brandViolet : context.shopColors.divider),
      ),
      child: Text('$months شهور', style: TextStyle(color: _months == months ? context.shopColors.onBrandViolet : context.shopColors.textPrimary)),
    ),
  );

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('التقسيط', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
