/// SetRize colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class SetColors {
  SetColors._();
  static const Color background = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color textPrimary = AuroraColors.dark.textPrimary;
  static const Color textSecondary = AuroraColors.dark.textSecondary;
  static const Color border = AuroraColors.dark.divider;

  /// Aurora secondary #4CC9F0 (was purple #6C63FF).
  static const Color accent = AuroraColors.dark.secondary;

  static const Color neonGreen = AuroraColors.dark.success;
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  /// Aurora surfaceVariant #1A2230 (was #2C2C2E).
  static const Color grey = AuroraColors.dark.surfaceVariant;

  static const Color grey2 = AuroraColors.dark.textSecondary;
}
