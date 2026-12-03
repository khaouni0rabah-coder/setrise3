/// SetRize colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';


class SetColors {
  SetColors._();
  static const Color background = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFAAB2C5);
  static const Color border = Color(0xFF2A3443);

  /// Aurora secondary #4CC9F0 (was purple #6C63FF).
  static const Color accent = Color(0xFF4CC9F0);

  static const Color neonGreen = Color(0xFF2ECC71);
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  /// Aurora surfaceVariant #1A2230 (was #2C2C2E).
  static const Color grey = Color(0xFF1A2230);

  static const Color grey2 = Color(0xFFAAB2C5);
}
