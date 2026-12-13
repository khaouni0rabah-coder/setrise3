import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class DisputeScreen extends StatelessWidget {
  const DisputeScreen({super.key});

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
                  Text('فتح نزاع', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Text('يرجى وصف المشكلة وسيتم مراجعتها من قبل فريق الدعم.', style: TextStyle(color: context.shopColors.textSecondary)),
                  const SizedBox(height: 12),
                  TextField(maxLines: 4, style: TextStyle(color: context.shopColors.textPrimary), decoration: InputDecoration(hintText: 'اشرح المشكلة...', hintStyle: TextStyle(color: context.shopColors.textSecondary.withOpacity(0.5)), filled: true, fillColor: context.shopColors.background, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))),
                ]),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => FeatureNotice.unavailable(context, 'dispute screen'),
                child: Container(
                  width: double.infinity, height: 52,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text('إرسال', style: TextStyle(color: context.shopColors.onBrandViolet, fontWeight: FontWeight.w800))),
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
    Text('نظام النزاعات', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
