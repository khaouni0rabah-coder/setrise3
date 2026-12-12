import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_followed_stores.dart';

class FollowedStoresScreen extends StatelessWidget {
  const FollowedStoresScreen({super.key});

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
                itemCount: mockFollowedStores.length,
                itemBuilder: (_, i) {
                  final store = mockFollowedStores[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
                    child: Row(children: [
                      CircleAvatar(backgroundColor: context.shopColors.brandViolet.withOpacity(0.1), child: Icon(Icons.store, color: context.shopColors.brandViolet)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(store['name']!, style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w700)),
                        Text('${store['products']} منتج', style: TextStyle(color: context.shopColors.textSecondary)),
                      ])),
                      Icon(Icons.chevron_right, color: context.shopColors.textSecondary),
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
      Text('المتاجر المتابعة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
