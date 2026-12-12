import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_payment_methods.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  String _selected = 'cod';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: mockPaymentMethods.length,
                itemBuilder: (_, i) {
                  final method = mockPaymentMethods[i];
                  return GestureDetector(
                    onTap: () => setState(() => _selected = method['id']!),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _selected == method['id'] ? context.shopColors.brandViolet.withOpacity(0.1) : context.shopColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _selected == method['id'] ? context.shopColors.brandViolet : context.shopColors.divider),
                      ),
                      child: Row(children: [
                        Icon(method['icon'] as IconData, color: _selected == method['id'] ? context.shopColors.brandViolet : context.shopColors.textSecondary),
                        const SizedBox(width: 12),
                        Text(method['name'] as String, style: TextStyle(color: _selected == method['id'] ? context.shopColors.brandViolet : context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
                        const Spacer(),
                        if (_selected == method['id']) Icon(Icons.check_circle, color: context.shopColors.brandViolet),
                      ]),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text('تأكيد طريقة الدفع', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
      const SizedBox(width: 12),
      Text('طرق الدفع', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
