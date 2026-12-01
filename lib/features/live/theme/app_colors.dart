/// Live colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class LiveColors {
  LiveColors._();
  static const Color bg = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color text = AuroraColors.dark.textPrimary;
  static const Color text2 = AuroraColors.dark.textSecondary;

  /// Aurora like #FF4D6D (was pink #FF2D55).
  static const Color accent = AuroraColors.dark.like;

  /// Aurora warning #F4B400 (was gold #FFD60A).
  static const Color gold = AuroraColors.dark.warning;

  /// Aurora secondary #4CC9F0 (was cyan #00BCD4).
  static const Color diamond = AuroraColors.dark.secondary;

  static const Color border = AuroraColors.dark.divider;
  static const Color online = AuroraColors.dark.success;
}
