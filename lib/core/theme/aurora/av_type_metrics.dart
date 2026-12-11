// Compatibility aliases for the older Av* Date widgets.
// Typography values are sourced from AuroraTextStyles; layout metrics
// stay here because existing screens use the AvSpace/AvRadius/AvSize API.
import 'package:flutter/material.dart';

import '../app_text_styles.dart';

class AvText {
  AvText._();
  static const String family = 'Inter';

  static TextStyle get displayLarge => AuroraTextStyles.displayLarge;
  static TextStyle get titleLarge => AuroraTextStyles.titleLarge;
  static TextStyle get titleMedium => AuroraTextStyles.titleMedium;
  static TextStyle get bodyLarge => AuroraTextStyles.bodyLarge;
  static TextStyle get bodyMedium => AuroraTextStyles.bodyMedium;
  static TextStyle get caption => AuroraTextStyles.caption;
  static TextStyle get overline => AuroraTextStyles.overline;
  static TextStyle get button => AuroraTextStyles.button;
  static TextStyle get username => AuroraTextStyles.username;
  static TextStyle get price => AuroraTextStyles.price;
  static TextStyle get priceStrike => AuroraTextStyles.priceStrike;
  static TextStyle get personName => AuroraTextStyles.displayLarge.copyWith(fontSize: 22);
}

class AvSpace {
  AvSpace._();
  static const double s4 = 4, s8 = 8, s12 = 12, s16 = 16, s20 = 20, s24 = 24,
      s32 = 32, s48 = 48, dense = 16, airy = 24;
}

class AvRadius {
  AvRadius._();
  static const double card = 22, cardLarge = 24, shop = 18, bubble = 18,
      bubbleTail = 4, pill = 999, input = 14;
  static double stadium(double height) => height / 2;
  static BorderRadius r([double v = card]) => BorderRadius.circular(v);
}

class AvSize {
  AvSize._();
  static const double touch = 44, icon = 24, iconNav = 26, iconSmall = 18,
      iconRow = 22, button = 52, rowSettings = 56, rowChat = 72,
      avatarChat = 52, avatarThread = 24, storyW = 104, storyH = 150,
      ring = 3, send = 40, handleH = 4, handleW = 36, chatMediaCap = 240;
}
