/// News colors — Aurora UI v4.0 alias (Aurora LIGHT tokens).
///
/// This feature was the only light-themed one in the repo, so it maps to
/// Aurora Light (lib/core/theme/app_colors.dart) instead of Dark.
/// Aurora is the single source of truth. Field names are kept so existing
/// call sites keep compiling.
library;

import 'package:flutter/material.dart';


class NewsColors {
  NewsColors._();

  /// Aurora Light background #F7F8FA (was pure white).
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF10131A);
  static const Color textSecondary = Color(0xFF5C6370);
  static const Color textHint = Color(0xFFB0B5BF);

  static const Color border = Color(0xFFE4E7EC);
  static const Color divider = Color(0xFFE4E7EC);

  /// Aurora Light like #E63950 (was red #FF3B30).
  static const Color likeActive = Color(0xFFE63950);

  /// Aurora Light warning #C98A00 (was orange #FF9500).
  static const Color upvoteActive = Color(0xFFC98A00);

  /// Aurora Light warning #C98A00 (was yellow #FFD60A).
  static const Color saveActive = Color(0xFFC98A00);

  /// Aurora Light secondary #0FA3D9 (was blue #007AFF).
  static const Color accent = Color(0xFF0FA3D9);

  static const Color repost = Color(0xFF1E9A56);
}
