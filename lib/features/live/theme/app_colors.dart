/// Live colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

class LiveColors {
  LiveColors._();

  // Keep these as compile-time constants: hundreds of Live widgets use them
  // from const constructors. Values mirror AuroraColors.dark tokens.
  static const Color bg = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color text = Color(0xFFFFFFFF);
  static const Color text2 = Color(0xFFAAB2C5);

  /// Aurora like #FF4D6D (was pink #FF2D55).
  static const Color accent = Color(0xFFFF4D6D);

  /// Aurora warning #F4B400 (was gold #FFD60A).
  static const Color gold = Color(0xFFF4B400);

  /// Aurora secondary #4CC9F0 (was cyan #00BCD4).
  static const Color diamond = Color(0xFF4CC9F0);

  static const Color border = Color(0xFF2A3443);
  static const Color online = Color(0xFF2ECC71);
}
