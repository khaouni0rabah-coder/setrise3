import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class NotificationShopScreen extends StatelessWidget {
  const NotificationShopScreen({super.key});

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
                  ListTile(leading: Icon(Icons.notifications, color: context.shopColors.brandViolet), title: Text('تخفيضات جديدة!', style: TextStyle(color: context.shopColors.textPrimary)), subtitle: Text('خصم 50% على الإلكترونيات', style: TextStyle(color: context.shopColors.textSecondary))),
                  ListTile(leading: Icon(Icons.local_offer, color: context.shopColors.success), title: Text('شحن مجاني', style: TextStyle(color: context.shopColors.textPrimary)), subtitle: Text('للطلبات فوق 100 دج', style: TextStyle(color: context.shopColors.textSecondary))),
                ],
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
      Text('الإشعارات', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
