/// Profile colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ProfileColors {
  ProfileColors._();
  static const Color background = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color textPrimary = AuroraColors.dark.textPrimary;
  static const Color textSecondary = AuroraColors.dark.textSecondary;
  static const Color textHint = AuroraColors.dark.textDisabled;
  static const Color border = AuroraColors.dark.divider;

  /// Aurora secondary #4CC9F0 (was purple #6C63FF).
  static const Color accent = AuroraColors.dark.secondary;

  /// Aurora error #EB4D4B (was red #FF3B30).
  static const Color live = AuroraColors.dark.error;

  /// Aurora warning #F4B400 (was orange #FF9500).
  static const Color shop = AuroraColors.dark.warning;

  static const Color music = AuroraColors.dark.success;

  /// Aurora secondary #4CC9F0 (was blue #007AFF).
  static const Color news = AuroraColors.dark.secondary;
}
