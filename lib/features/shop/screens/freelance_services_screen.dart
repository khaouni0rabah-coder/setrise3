import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';
import '../data/mock_freelance_services.dart';

class FreelanceServicesScreen extends StatelessWidget {
  const FreelanceServicesScreen({super.key});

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
                itemCount: mockFreelanceServices.length,
                itemBuilder: (_, i) {
                  final service = mockFreelanceServices[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      CircleAvatar(backgroundColor: context.shopColors.brandViolet.withOpacity(0.1), child: Text(service['icon']!, style: const TextStyle(fontSize: 22))),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(service['name']!, style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w700)),
                        Text(service['category']!, style: TextStyle(color: context.shopColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text('\$${service['price']}', style: TextStyle(color: context.shopColors.brandViolet, fontWeight: FontWeight.w600)),
                      ])),
                      GestureDetector(
                        onTap: () => FeatureNotice.unavailable(context, 'freelance services screen'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(12)),
                          child: Text('اطلب', style: TextStyle(color: context.shopColors.onBrandViolet)),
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
      Text('خدمات الفريلانس', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
