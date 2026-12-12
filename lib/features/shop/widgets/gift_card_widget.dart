import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
class GiftCardWidget extends StatelessWidget {
  final double amount;
  const GiftCardWidget({super.key, required this.amount});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(6),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: context.shopColors.divider)),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.card_giftcard, color: context.shopColors.brandViolet, size: 32),
      const SizedBox(height: 8),
      Text('\$${amount.toInt()}', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800)),
    ]),
  );
}
