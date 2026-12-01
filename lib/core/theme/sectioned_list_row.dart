/// Aurora UI v4.0 — Sectioned List Row (spec section 13).
///
/// A reusable list-row component for two contexts that need grouped,
/// scannable navigation: the Settings screen and the Content Studio's
/// Library/Projects browser. Built entirely from Aurora's own tokens.
library;

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// One row in a sectioned list (spec section 13.1).
///
/// Row height 56px; leading icon 22px outline, textSecondary for a
/// neutral/utility row (destructive rows use error instead); label
/// bodyLarge (16px Regular) textPrimary; trailing chevron (12px,
/// textSecondary), toggle switch, or caption-style value right-aligned;
/// horizontal padding 16px; icon-to-label gap 12px.
///
/// Press state: 8% onSurface overlay across the full row width.
/// Touch target: the full 56px row height satisfies the 44px minimum.
class SectionedListRow extends StatelessWidget {
  const SectionedListRow({
    super.key,
    required this.label,
    this.icon,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.highlighted = false,
    this.subtitle,
  });

  /// Row label.
  final String label;

  /// Leading 22px outline icon. Null renders no icon.
  final IconData? icon;

  /// Trailing element: a chevron, a toggle, or a caption value.
  /// Use [SectionedListRow.chevron] for the standard chevron.
  final Widget? trailing;

  /// Tapping a row with a chevron pushes a new screen (Standard motion,
  /// 220ms); tapping a row with a toggle flips it in place.
  final VoidCallback? onTap;

  /// Destructive rows (Log Out, Delete Account): icon and label both
  /// use the error color instead of textSecondary/textPrimary.
  final bool destructive;

  /// Pinned/highlighted item: background = surfaceVariant (not surface)
  /// for the row only, no border.
  final bool highlighted;

  /// Optional second line under the label (caption, textSecondary).
  final String? subtitle;

  /// Standard trailing chevron: 12px, textSecondary.
  static Widget chevron(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    return Icon(
      Icons.chevron_right,
      size: 12,
      color: colors.textSecondary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    final iconColor = destructive ? colors.error : colors.textSecondary;
    final labelColor = destructive ? colors.error : colors.textPrimary;

    return Material(
      color: highlighted ? colors.surfaceVariant : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        // Press state: 8% onSurface overlay across the full row width.
        splashColor: colors.textPrimary.withOpacity(
          AuroraColors.pressedOverlay,
        ),
        highlightColor: colors.textPrimary.withOpacity(
          AuroraColors.pressedOverlay,
        ),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 22, color: iconColor),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AuroraTextStyles.bodyLarge.copyWith(
                        color: labelColor,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: AuroraTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

/// Section header (spec section 13.2): caption style (13px Medium),
/// textSecondary, uppercase tracking (0.06em). Padding 16px horizontal,
/// 12px top, 6px bottom — tighter bottom gap so the header reads as
/// attached to its section, not floating between two.
class SectionedListHeader extends StatelessWidget {
  const SectionedListHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Text(
        title.toUpperCase(),
        style: AuroraTextStyles.caption.copyWith(
          color: colors.textSecondary,
          letterSpacing: 0.06 * 13,
        ),
      ),
    );
  }
}

/// A group of rows under one header (spec section 13.2).
///
/// No divider between rows — background alone (surface) plus the 56px
/// row height provides enough separation. Gap between sections 24px.
class SectionedListSection extends StatelessWidget {
  const SectionedListSection({
    super.key,
    required this.title,
    required this.rows,
  });

  final String title;
  final List<SectionedListRow> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionedListHeader(title: title),
        ...rows,
        const SizedBox(height: AuroraSpacing.space24),
      ],
    );
  }
}
