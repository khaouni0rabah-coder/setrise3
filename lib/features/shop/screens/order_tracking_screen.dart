import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/order_model.dart';

class OrderTrackingScreen extends StatelessWidget {
  final OrderModel order;
  const OrderTrackingScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTopBar(context),
              const SizedBox(height: 20),
              _buildStatusCard(context),
              if (order.trackingNumber != null) ...[
                const SizedBox(height: 20),
                _buildSection(context, 'رقم التتبع', order.trackingNumber!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('تتبع الطلب', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);

  Widget _buildStatusCard(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(16)),
    child: Column(children: [
      Text(order.productName, style: TextStyle(color: context.shopColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      Text('الحالة: ${order.status.name}', style: TextStyle(color: context.shopColors.brandViolet)),
    ]),
  );

  Widget _buildSection(BuildContext context, String title, String content) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(color: context.shopColors.textSecondary)),
      const SizedBox(height: 6),
      Text(content, style: TextStyle(color: context.shopColors.textPrimary)),
    ]),
  );
}
