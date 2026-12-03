/// Date (dating) colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';


class DateColors {
  DateColors._();
  static const Color bg = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color text = Color(0xFFFFFFFF);
  static const Color text2 = Color(0xFFAAB2C5);

  /// Aurora like #FF4D6D (was pink #FF2D55).
  static const Color accent = Color(0xFFFF4D6D);

  /// Aurora success #2ECC71 (was green #34C759).
  static const Color like = Color(0xFF2ECC71);

  /// Aurora error #EB4D4B (was red #FF3B30).
  static const Color nope = Color(0xFFEB4D4B);

  /// Aurora secondary #4CC9F0 (was blue #007AFF).
  static const Color superLike = Color(0xFF4CC9F0);

  static const Color border = Color(0xFF2A3443);
}
