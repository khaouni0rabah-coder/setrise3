import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ShoppingListsScreen extends StatelessWidget {
  const ShoppingListsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildListCard(context, 'تجهيزات العيد', 8),
                  _buildListCard(context, 'مستلزمات المكتب', 5),
                  _buildListCard(context, 'هدايا العائلة', 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard(BuildContext context, String name, int count) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
    child: Row(children: [
      Icon(Icons.list_alt, color: context.shopColors.brandViolet),
      const SizedBox(width: 12),
      Expanded(child: Text(name, style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600))),
      Text('$count منتجات', style: TextStyle(color: context.shopColors.textSecondary)),
      Icon(Icons.chevron_right, color: context.shopColors.textSecondary),
    ]),
  );

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
      const SizedBox(width: 12),
      Text('قوائم التسوق', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
