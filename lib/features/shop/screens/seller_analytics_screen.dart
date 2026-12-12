import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SellerAnalyticsScreen extends StatelessWidget {
  const SellerAnalyticsScreen({super.key});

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
              Row(children: [
                _stat(context, 'مبيعات اليوم', '\$450'),
                const SizedBox(width: 16),
                _stat(context, 'الزوار', '1.2K'),
              ]),
              const SizedBox(height: 20),
              Container(
                height: 200,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('المبيعات اليومية', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [30, 80, 45, 90, 100, 60, 120].map((v) => Expanded(
                    child: Container(
                      height: v.toDouble(),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(4)),
                    ),
                  )).toList()),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Text(value, style: TextStyle(color: context.shopColors.brandViolet, fontSize: 28, fontWeight: FontWeight.w900)),
        Text(label, style: TextStyle(color: context.shopColors.textSecondary)),
      ]),
    ),
  );

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('تحليلات', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
