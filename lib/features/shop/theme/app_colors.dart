/// Shop colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ShopColors {
  ShopColors._();
  static const Color bg = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color text = AuroraColors.dark.textPrimary;
  static const Color text2 = AuroraColors.dark.textSecondary;

  /// Aurora warning #F4B400 (was orange #FF9500).
  static const Color accent = AuroraColors.dark.warning;

  static const Color red = AuroraColors.dark.error;
  static const Color green = AuroraColors.dark.success;
  static const Color border = AuroraColors.dark.divider;

  /// Aurora warning #F4B400 (was gold #FFD60A).
  static const Color gold = AuroraColors.dark.warning;
}
