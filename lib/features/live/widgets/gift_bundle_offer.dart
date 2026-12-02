import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// عرض باقة هدايا في متجر الباقات.
class GiftBundleOffer extends StatelessWidget {
  final String bundleName;
  final int coinPrice;
  final List<String> gifts; // إيموجيات الهدايا داخل الباقة
  final VoidCallback onBuy;

  const GiftBundleOffer({
    super.key, required this.bundleName, required this.coinPrice,
    required this.gifts, required this.onBuy,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: LiveColors.surface, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: LiveColors.gold.withOpacity(0.3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(bundleName, style: const TextStyle(
            color: LiveColors.text, fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Wrap(spacing: 8,
          children: gifts.map((g) => Text(g, style: const TextStyle(fontSize: 26))).toList()),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Text('$coinPrice 🪙', style: const TextStyle(
              color: LiveColors.gold, fontSize: 18, fontWeight: FontWeight.w900))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LiveColors.accent, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: onBuy, child: const Text('شراء'),
          ),
        ]),
      ],
    ),
  );
}
