/// Date (dating) colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class DateColors {
  DateColors._();
  static const Color bg = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color text = AuroraColors.dark.textPrimary;
  static const Color text2 = AuroraColors.dark.textSecondary;

  /// Aurora like #FF4D6D (was pink #FF2D55).
  static const Color accent = AuroraColors.dark.like;

  /// Aurora success #2ECC71 (was green #34C759).
  static const Color like = AuroraColors.dark.success;

  /// Aurora error #EB4D4B (was red #FF3B30).
  static const Color nope = AuroraColors.dark.error;

  /// Aurora secondary #4CC9F0 (was blue #007AFF).
  static const Color superLike = AuroraColors.dark.secondary;

  static const Color border = AuroraColors.dark.divider;
}
