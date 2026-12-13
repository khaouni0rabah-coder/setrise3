import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class BundlesScreen extends StatelessWidget {
  const BundlesScreen({super.key});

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
                itemCount: 4,
                itemBuilder: (_, i) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(['📱+🎧', '👟+👕', '⌚+📷', '💻+🖱️'][i], style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('حزمة ${i+1}', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w700)),
                        Text('وفر 15%', style: TextStyle(color: context.shopColors.success)),
                      ]),
                      const Spacer(),
                      Text('\$${99 + i*50}', style: TextStyle(color: context.shopColors.brandViolet, fontSize: 18, fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => FeatureNotice.unavailable(context, 'bundles screen'),
                      child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(12)), child: Center(child: Text('أضف للسلة', style: TextStyle(color: context.shopColors.onBrandViolet)))),
                    ),
                  ]),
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
      Text('الحزم', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
