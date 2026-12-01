/// Post colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class PostColors {
  PostColors._();
  static const Color background = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color textPrimary = AuroraColors.dark.textPrimary;
  static const Color textSecondary = AuroraColors.dark.textSecondary;

  /// Aurora secondary #4CC9F0 (was purple #6C63FF).
  static const Color accent = AuroraColors.dark.secondary;

  static const Color red = AuroraColors.dark.error;
}
