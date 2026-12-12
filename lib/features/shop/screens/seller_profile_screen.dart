import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SellerProfileScreen extends StatelessWidget {
  final String sellerName;
  final double rating;
  final int productCount;
  final int followers;

  const SellerProfileScreen({
    super.key,
    required this.sellerName,
    required this.rating,
    required this.productCount,
    required this.followers,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            const SizedBox(height: 20),
            CircleAvatar(radius: 50, backgroundColor: context.shopColors.surface, child: Icon(Icons.store, size: 50, color: context.shopColors.brandViolet)),
            const SizedBox(height: 12),
            Text(sellerName, style: TextStyle(color: context.shopColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.star, color: context.shopColors.warning, size: 18),
              const SizedBox(width: 4),
              Text('$rating', style: TextStyle(color: context.shopColors.textPrimary)),
              const SizedBox(width: 16),
              Text('$productCount منتج', style: TextStyle(color: context.shopColors.textSecondary)),
              const SizedBox(width: 16),
              Text('$followers متابع', style: TextStyle(color: context.shopColors.textSecondary)),
            ]),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _buildActionButton(context, 'متابعة', Icons.person_add, () {}),
              const SizedBox(width: 16),
              _buildActionButton(context, 'مراسلة', Icons.message, () {}),
            ]),
            const SizedBox(height: 20),
            Divider(color: context.shopColors.divider),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.75),
                itemCount: productCount,
                itemBuilder: (_, i) => Container(
                  decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(12)),
                  child: Center(child: Text('منتج ${i+1}', style: TextStyle(color: context.shopColors.textPrimary))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, String label, IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(icon, color: context.shopColors.onBrandViolet, size: 16),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w600)),
      ]),
    ),
  );

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    ]),
  );
}
