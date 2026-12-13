import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class QnaScreen extends StatelessWidget {
  final String productId;
  const QnaScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shopColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'أسئلة وأجوبة تجريبية — لم يرد عليها بائع فعلي.',
                  style: TextStyle(color: context.shopColors.textSecondary, fontSize: 11),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ListTile(leading: Icon(Icons.question_answer, color: context.shopColors.brandViolet), title: Text('هل يدعم الشحن الدولي؟', style: TextStyle(color: context.shopColors.textPrimary)), subtitle: Text('نعم، الشحن متاح لكل الدول.', style: TextStyle(color: context.shopColors.textSecondary))),
                  ListTile(leading: Icon(Icons.question_answer, color: context.shopColors.brandViolet), title: Text('ما هي مدة الضمان؟', style: TextStyle(color: context.shopColors.textPrimary)), subtitle: Text('سنة كاملة ضد عيوب التصنيع.', style: TextStyle(color: context.shopColors.textSecondary))),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: TextField(style: TextStyle(color: context.shopColors.textPrimary), decoration: InputDecoration(hintText: 'اسأل عن هذا المنتج...', hintStyle: TextStyle(color: context.shopColors.textSecondary.withOpacity(0.5)), filled: true, fillColor: context.shopColors.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)))),
                const SizedBox(width: 10),
                GestureDetector(onTap: () => FeatureNotice.unavailable(context, 'qna screen'), child: Container(width: 48, height: 48, decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)), child: Icon(Icons.send, color: context.shopColors.onBrandViolet))),
              ]),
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
      Text('الأسئلة والأجوبة', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
