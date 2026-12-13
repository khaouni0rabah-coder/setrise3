import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:setrise/core/widgets/feature_notice.dart';

import '../theme/app_colors.dart';

/// Preview control. Real caption generation requires a configured AI service.
class AICaptionButton extends StatelessWidget {
  const AICaptionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        HapticFeedback.selectionClick();
        FeatureNotice.unavailable(context, 'توليد الوصف بالذكاء الاصطناعي');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              PostColors.accent.withOpacity(0.8),
              Colors.purpleAccent.withOpacity(0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: PostColors.accent.withOpacity(0.3),
              blurRadius: 12,
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            SizedBox(width: 6),
            Text(
              'AI Caption · قريباً',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
