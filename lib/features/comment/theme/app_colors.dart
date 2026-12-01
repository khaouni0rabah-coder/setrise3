/// Comment colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class CommentColors {
  CommentColors._();

  static const Color background = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color inputBackground = AuroraColors.dark.surfaceVariant;
  static const Color bottomSheet = AuroraColors.dark.surface;

  static const Color textPrimary = AuroraColors.dark.textPrimary;
  static const Color textSecondary = AuroraColors.dark.textSecondary;
  static const Color textHint = AuroraColors.dark.textDisabled;

  static const Color border = AuroraColors.dark.divider;
  static const Color divider = AuroraColors.dark.divider;

  /// Aurora like #FF4D6D — heart ONLY (was Colors.red).
  static const Color likeActive = AuroraColors.dark.like;

  /// Aurora warning #F4B400 (was orange #FF9500).
  static const Color upvoteActive = AuroraColors.dark.warning;

  /// Aurora warning #F4B400 (was yellow #FFD60A).
  static const Color saveActive = AuroraColors.dark.warning;

  static const Color deleteRed = AuroraColors.dark.error;
}
