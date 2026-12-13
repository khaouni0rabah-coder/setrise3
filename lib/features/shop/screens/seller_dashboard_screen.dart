import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/order_model.dart';
import '../data/mock_orders.dart';
import '../widgets/order_card.dart';

class SellerDashboardScreen extends StatelessWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = mockOrders;
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTopBar(context),
              const SizedBox(height: 12),
              Text(
                'بيانات تجريبية للعرض فقط؛ لا توجد طلبات أو إيرادات فعلية متصلة.',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.shopColors.textSecondary, fontSize: 11),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildStat(context, 'الطلبات', '${orders.length}'),
                  const SizedBox(width: 16),
                  _buildStat(context, 'الإيرادات', '—'),
                ],
              ),
              const SizedBox(height: 20),
              Text('آخر الطلبات', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800)),
              Expanded(
                child: ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (_, i) => OrderCard(order: orders[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('لوحة البائع', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);

  Widget _buildStat(BuildContext context, String label, String value) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Text(value, style: TextStyle(color: context.shopColors.brandViolet, fontSize: 28, fontWeight: FontWeight.w900)),
        Text(label, style: TextStyle(color: context.shopColors.textSecondary)),
      ]),
    ),
  );
}
