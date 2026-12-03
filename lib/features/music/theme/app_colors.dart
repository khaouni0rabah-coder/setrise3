/// Music colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class MusicColors {
  MusicColors._();
  static const Color bg = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color text = Color(0xFFFFFFFF);
  static const Color text2 = Color(0xFFAAB2C5);

  /// Aurora secondary #4CC9F0 (was purple #6C63FF).
  static const Color accent = Color(0xFF4CC9F0);

  /// Aurora like #FF4D6D — heart ONLY (was pink #FF2D55).
  static const Color like = Color(0xFFFF4D6D);

  static const Color border = Color(0xFF2A3443);
}
