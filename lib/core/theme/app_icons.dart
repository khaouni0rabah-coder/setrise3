/// Aurora UI v4.0 — Icons (spec section 4).
///
/// One family only: outline stroke 2px, never mixing
/// Material/Cupertino/custom on the same screen. Active state: same shape,
/// filled — no size/position shift. Custom icons (Shine, Rise, Drop)
/// reserved exclusively for SetRize-specific interactions — never replace
/// general icons (search, back, settings).
library;

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Aurora icon tokens.
class AuroraIcons {
  AuroraIcons._();

  /// Outline stroke width for the single icon family.
  static const double strokeWidth = 2;

  /// Standard icon size.
  static const double size = 24;

  /// Bottom navigation icons.
  static const double navSize = 26;

  /// Small in-card icons.
  static const double smallSize = 18;

  /// Sectioned List Row icons.
  static const double listRowSize = 22;

  /// Story status badge.
  static const double storyBadgeSize = 14;

  /// Video card action icons.
  static const double videoActionSize = 30;

  /// Comment like heart.
  static const double commentLikeSize = 12;

  /// Minimum tappable area regardless of visual icon size
  /// (spec section 15.1).
  static const double minTouchTarget = 44;

  /// Minimum gap between two adjacent 44px hit areas.
  static const double minTouchGap = 8;
}

/// Builds an Aurora icon with the filled active state: same shape,
/// filled — no size/position shift.
class AuroraIcon extends StatelessWidget {
  const AuroraIcon({
    super.key,
    required this.icon,
    this.activeIcon,
    this.isActive = false,
    this.size = AuroraIcons.size,
    this.color,
  });

  final IconData icon;

  /// Filled variant shown when [isActive]. Defaults to [icon].
  final IconData? activeIcon;
  final bool isActive;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Icon(
      isActive ? (activeIcon ?? icon) : icon,
      size: size,
      // Active icons use the SetRise violet brand; inactive icons remain
      // neutral. No decorative background is added around the glyph.
      color: color ??
          (isActive ? colors.brandViolet : colors.textSecondary),
    );
  }
}
