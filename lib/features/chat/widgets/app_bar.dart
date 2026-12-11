import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_text_styles.dart';

/// Compact Aurora chat header. Existing navigation and action callbacks
/// are intentionally passed through without alteration.
class ChatAppBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final VoidCallback? onSearchTap;
  final VoidCallback? onTitleTap;

  const ChatAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.onSearchTap,
    this.onTitleTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 4),
          ],
          Expanded(
            child: GestureDetector(
              onTap: onTitleTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : AuroraMotion.standard,
                    switchInCurve: AuroraMotion.standardCurve,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Text(
                      title,
                      key: ValueKey<String>(title),
                      style: AuroraTextStyles.titleLarge.copyWith(
                        color: colors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (subtitle != null)
                    AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : AuroraMotion.micro,
                      child: Text(
                        subtitle!,
                        key: ValueKey<String>(subtitle!),
                        style: AuroraTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (onSearchTap != null)
            IconButton(
              tooltip: 'Search chat',
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              icon: Icon(Icons.search_rounded, color: colors.secondary, size: 23),
              onPressed: onSearchTap,
            ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}
