/// Post colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';


class PostColors {
  PostColors._();
  static const Color background = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFAAB2C5);

  /// Aurora secondary #4CC9F0 (was purple #6C63FF).
  static const Color accent = Color(0xFF4CC9F0);

  static const Color red = Color(0xFFEB4D4B);
}
