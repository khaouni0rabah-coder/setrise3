import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_coupons.dart';

class PromoCodesScreen extends StatelessWidget {
  const PromoCodesScreen({super.key});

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
                itemCount: mockCoupons.length,
                itemBuilder: (_, i) {
                  final c = mockCoupons[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c['active'] == true ? context.shopColors.brandViolet.withOpacity(0.1) : context.shopColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.shopColors.divider),
                    ),
                    child: Row(children: [
                      Icon(Icons.card_giftcard, color: context.shopColors.brandViolet),
                      const SizedBox(width: 12),
                      Expanded(child: Text(c['code'] as String, style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600))),
                      Text('خصم ${c['discount']}%', style: TextStyle(color: context.shopColors.brandViolet)),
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
      Text('أكواد الخصم', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
