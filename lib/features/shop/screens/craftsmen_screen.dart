import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';
import '../data/mock_craftsmen.dart';

class CraftsmenScreen extends StatelessWidget {
  const CraftsmenScreen({super.key});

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
                itemCount: mockCraftsmen.length,
                itemBuilder: (_, i) {
                  final craftsman = mockCraftsmen[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      CircleAvatar(backgroundColor: context.shopColors.brandViolet.withOpacity(0.1), child: Text(craftsman['icon']!, style: const TextStyle(fontSize: 22))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(craftsman['name']!, style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w700)),
                        Text('حرفي في ${craftsman['craft']}', style: TextStyle(color: context.shopColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text('التقييم: ${craftsman['rating']}', style: TextStyle(color: context.shopColors.warning)),
                      ])),
                      GestureDetector(
                        onTap: () => FeatureNotice.unavailable(context, 'craftsmen screen'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(12)),
                          child: Text('تواصل', style: TextStyle(color: context.shopColors.onBrandViolet)),
                        ),
                      ),
                    ]),
                  );
                },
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
      Text('الحرفيين', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
