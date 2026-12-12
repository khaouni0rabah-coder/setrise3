import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class EmptyWishlist extends StatelessWidget {
  const EmptyWishlist({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.favorite_border, color: context.shopColors.textSecondary, size: 64),
        const SizedBox(height: 16),
        Text('قائمة الأمنيات فارغة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text('أضف منتجات إلى قائمتك المفضلة', style: TextStyle(color: context.shopColors.textSecondary)),
      ]),
    );
  }
}
