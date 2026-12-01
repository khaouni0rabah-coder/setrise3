/// Share colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class SharColors {
  SharColors._();

  static const Color background = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color surfaceLight = AuroraColors.dark.surfaceVariant;
  static const Color textPrimary = AuroraColors.dark.textPrimary;
  static const Color textSecondary = AuroraColors.dark.textSecondary;
  static const Color textHint = AuroraColors.dark.textDisabled;
  static const Color border = AuroraColors.dark.divider;
  static const Color divider = AuroraColors.dark.divider;
  static const Color success = AuroraColors.dark.success;
  static const Color red = AuroraColors.dark.error;
}
