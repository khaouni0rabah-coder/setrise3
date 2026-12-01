/// Music colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class MusicColors {
  MusicColors._();
  static const Color bg = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color text = AuroraColors.dark.textPrimary;
  static const Color text2 = AuroraColors.dark.textSecondary;

  /// Aurora secondary #4CC9F0 (was purple #6C63FF).
  static const Color accent = AuroraColors.dark.secondary;

  /// Aurora like #FF4D6D — heart ONLY (was pink #FF2D55).
  static const Color like = AuroraColors.dark.like;

  static const Color border = AuroraColors.dark.divider;
}
