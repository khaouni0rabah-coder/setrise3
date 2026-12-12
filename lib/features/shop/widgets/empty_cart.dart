import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class EmptyCart extends StatelessWidget {
  const EmptyCart({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.shopping_cart_outlined, color: context.shopColors.textSecondary, size: 64),
        const SizedBox(height: 16),
        Text('سلتك فارغة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text('ابدأ بالتسوق وأضف منتجات', style: TextStyle(color: context.shopColors.textSecondary)),
      ]),
    );
  }
}
