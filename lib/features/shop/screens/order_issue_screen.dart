import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class OrderIssueScreen extends StatelessWidget {
  const OrderIssueScreen({super.key});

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
              _buildOption(context, 'لم يتم التسليم'),
              _buildOption(context, 'منتج تالف'),
              _buildOption(context, 'منتج خاطئ'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption(BuildContext context, String label) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
    child: Row(children: [
      Text(label, style: TextStyle(color: context.shopColors.textPrimary)),
      const Spacer(),
      Icon(Icons.chevron_right, color: context.shopColors.textSecondary),
    ]),
  );

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('مشكلة في الطلب', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
