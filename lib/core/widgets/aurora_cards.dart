/// Aurora UI v4.0 — Card widgets (spec section 9).
///
/// Barrel export for the four Aurora cards plus the small shared
/// helpers they all use. Each card lives in its own file.
library;

export 'person_card.dart';
export 'shop_card.dart';
export 'story_card.dart';
export 'video_card.dart';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Shared card helpers (spec sections 9, 17).
class AuroraFormatters {
  AuroraFormatters._();

  /// Counter formatting (spec section 9.2):
  /// 1,200 -> "1.2K"; 15,000 -> "15K"; 1,200,000 -> "1.2M".
  /// Values under 1,000 are shown as-is.
  static String formatCount(int value) {
    if (value < 1000) return '$value';
    if (value < 1000000) {
      final k = value / 1000;
      final text = k.truncateToDouble() == k
          ? k.toInt().toString()
          : k.toStringAsFixed(1);
      return '${text}K';
    }
    final m = value / 1000000;
    final text = m.truncateToDouble() == m
        ? m.toInt().toString()
        : m.toStringAsFixed(1);
    return '${text}M';
  }
}

/// Image/video load failure (spec section 17): surfaceVariant
/// background + static broken-image icon @32px, textSecondary.
/// Used by every card when its media fails to load.
class AuroraBrokenImage extends StatelessWidget {
  const AuroraBrokenImage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Container(
      color: colors.surfaceVariant,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 32,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}
