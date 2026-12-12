import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CouponCard extends StatelessWidget {
  final String code;
  final double discount;
  final bool isActive;

  const CouponCard({super.key, required this.code, required this.discount, this.isActive = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive ? context.shopColors.brandViolet.withOpacity(0.1) : context.shopColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isActive ? context.shopColors.brandViolet : context.shopColors.divider),
      ),
      child: Row(children: [
        Icon(Icons.card_giftcard, color: context.shopColors.brandViolet),
        const SizedBox(width: 10),
        Text(code, style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
        const Spacer(),
        Text('خصم ${discount.toStringAsFixed(0)}%', style: TextStyle(color: context.shopColors.brandViolet)),
      ]),
    );
  }
}
