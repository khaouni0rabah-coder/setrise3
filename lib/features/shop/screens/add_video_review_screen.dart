import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';

class AddVideoReviewScreen extends StatelessWidget {
  const AddVideoReviewScreen({super.key});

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
              const Spacer(),
              Icon(Icons.videocam, size: 80, color: context.shopColors.brandViolet),
              const SizedBox(height: 16),
              Text('سجل فيديو لتقييم المنتج', style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600)),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => FeatureNotice.unavailable(context, 'add video review screen'),
                child: Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(color: context.shopColors.brandViolet, shape: BoxShape.circle),
                  child: Icon(Icons.fiber_manual_record, color: context.shopColors.error, size: 32),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Row(children: [
    GestureDetector(onTap: () => Navigator.pop(context), child: Icon(Icons.arrow_back, color: context.shopColors.textPrimary)),
    const SizedBox(width: 12),
    Text('تقييم بالفيديو', style: TextStyle(color: context.shopColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
  ]);
}
