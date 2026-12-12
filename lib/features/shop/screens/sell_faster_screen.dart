import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SellFasterScreen extends StatelessWidget {
  const SellFasterScreen({super.key});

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
              _buildTip(context, 'صور واضحة', 'استخدم صورًا عالية الجودة لمنتجك.'),
              _buildTip(context, 'وصف دقيق', 'اكتب وصفًا مفصلاً يجيب على أسئلة المشتري.'),
              _buildTip(context, 'سعر منافس', 'حدد سعرًا معقولاً مقارنة بالمنتجات المشابهة.'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTip(BuildContext context, String title, String description) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(color: context.shopColors.brandViolet, fontWeight: FontWeight.w700)),
      Text(description, style: TextStyle(color: context.shopColors.textSecondary)),
    ]),
  );

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('نصائح للبيع', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
