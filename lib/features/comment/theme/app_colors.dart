/// Comment colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';


class CommentColors {
  CommentColors._();

  static const Color background = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color inputBackground = Color(0xFF1A2230);
  static const Color bottomSheet = Color(0xFF131922);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFAAB2C5);
  static const Color textHint = Color(0xFF565D6B);

  static const Color border = Color(0xFF2A3443);
  static const Color divider = Color(0xFF2A3443);

  /// Aurora like #FF4D6D — heart ONLY (was Colors.red).
  static const Color likeActive = Color(0xFFFF4D6D);

  /// Aurora warning #F4B400 (was orange #FF9500).
  static const Color upvoteActive = Color(0xFFF4B400);

  /// Aurora warning #F4B400 (was yellow #FFD60A).
  static const Color saveActive = Color(0xFFF4B400);

  static const Color deleteRed = Color(0xFFEB4D4B);
}
