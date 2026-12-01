/// News colors — Aurora UI v4.0 alias (Aurora LIGHT tokens).
///
/// This feature was the only light-themed one in the repo, so it maps to
/// Aurora Light (lib/core/theme/app_colors.dart) instead of Dark.
/// Aurora is the single source of truth. Field names are kept so existing
/// call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class NewsColors {
  NewsColors._();

  /// Aurora Light background #F7F8FA (was pure white).
  static const Color background = AuroraColors.light.background;
  static const Color surface = AuroraColors.light.surface;
  static const Color cardBackground = AuroraColors.light.surface;

  static const Color textPrimary = AuroraColors.light.textPrimary;
  static const Color textSecondary = AuroraColors.light.textSecondary;
  static const Color textHint = AuroraColors.light.textDisabled;

  static const Color border = AuroraColors.light.divider;
  static const Color divider = AuroraColors.light.divider;

  /// Aurora Light like #E63950 (was red #FF3B30).
  static const Color likeActive = AuroraColors.light.like;

  /// Aurora Light warning #C98A00 (was orange #FF9500).
  static const Color upvoteActive = AuroraColors.light.warning;

  /// Aurora Light warning #C98A00 (was yellow #FFD60A).
  static const Color saveActive = AuroraColors.light.warning;

  /// Aurora Light secondary #0FA3D9 (was blue #007AFF).
  static const Color accent = AuroraColors.light.secondary;

  static const Color repost = AuroraColors.light.success;
}
