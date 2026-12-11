import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/models.dart';

class ReplyBar extends StatelessWidget {
  final Message replyTo;
  final VoidCallback onCancel;

  const ReplyBar({super.key, required this.replyTo, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return AnimatedContainer(
      duration: reduceMotion ? Duration.zero : AuroraMotion.standard,
      curve: AuroraMotion.standardCurve,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 9, 10, 9),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.divider.withOpacity(0.8)),
          bottom: BorderSide(color: colors.divider.withOpacity(0.8)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 34,
            decoration: BoxDecoration(
              color: colors.secondary,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'الرد على رسالة',
                  style: AuroraTextStyles.caption.copyWith(
                    color: colors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  replyTo.text ?? replyTo.fileName ?? 'وسائط',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraTextStyles.bodyMedium.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'إلغاء الرد',
            visualDensity: VisualDensity.compact,
            onPressed: onCancel,
            icon: Icon(Icons.close_rounded,
                color: colors.textSecondary, size: 19),
          ),
        ],
      ),
    );
  }
}
