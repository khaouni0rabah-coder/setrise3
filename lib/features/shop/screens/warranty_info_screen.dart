import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class WarrantyInfoScreen extends StatelessWidget {
  const WarrantyInfoScreen({super.key});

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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('سياسة الضمان', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800)),
                  SizedBox(height: 10),
                  Text('- ضمان سنة ضد عيوب التصنيع.', style: TextStyle(color: context.shopColors.textSecondary)),
                  Text('- الضمان لا يشمل سوء الاستخدام.', style: TextStyle(color: context.shopColors.textSecondary)),
                ]),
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
    Text('الضمان', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
