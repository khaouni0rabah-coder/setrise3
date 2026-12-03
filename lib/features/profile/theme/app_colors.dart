/// Profile colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';


class ProfileColors {
  ProfileColors._();
  static const Color background = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFAAB2C5);
  static const Color textHint = Color(0xFF565D6B);
  static const Color border = Color(0xFF2A3443);

  /// Aurora secondary #4CC9F0 (was purple #6C63FF).
  static const Color accent = Color(0xFF4CC9F0);

  /// Aurora error #EB4D4B (was red #FF3B30).
  static const Color live = Color(0xFFEB4D4B);

  /// Aurora warning #F4B400 (was orange #FF9500).
  static const Color shop = Color(0xFFF4B400);

  static const Color music = Color(0xFF2ECC71);

  /// Aurora secondary #4CC9F0 (was blue #007AFF).
  static const Color news = Color(0xFF4CC9F0);
}
