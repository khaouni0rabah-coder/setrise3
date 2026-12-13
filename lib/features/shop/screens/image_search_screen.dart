import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class ImageSearchScreen extends StatelessWidget {
  const ImageSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            GestureDetector(
              onTap: () => FeatureNotice.unavailable(context, 'image search screen'),
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(20)),
                child: Icon(Icons.image_search, size: 64, color: context.shopColors.brandViolet),
              ),
            ),
            const SizedBox(height: 20),
            Text('ارفع صورة للبحث عن منتج مشابه', style: TextStyle(color: context.shopColors.textSecondary)),
          ]),
        ),
      ),
    );
  }
}
