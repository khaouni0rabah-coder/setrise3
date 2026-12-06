// Aurora v4 §2 type · §6.3 rhythm · §8 radius/Stadium · §15 metrics.
import 'package:flutter/material.dart';

class AvText {
  AvText._();
  static const String family = 'Inter';
  static TextStyle _d(double s, FontWeight w, double h, double em) => TextStyle(
      fontFamily: family, fontSize: s, fontWeight: w, height: h, letterSpacing: s * em);

  static TextStyle get displayLarge => _d(28, FontWeight.w700, 1.2, -0.02);
  static TextStyle get titleLarge => _d(20, FontWeight.w600, 1.25, -0.01);
  static TextStyle get titleMedium => _d(17, FontWeight.w600, 1.3, 0);
  static TextStyle get bodyLarge => _d(16, FontWeight.w400, 1.45, 0);
  static TextStyle get bodyMedium => _d(14, FontWeight.w400, 1.4, 0);
  static TextStyle get caption => _d(13, FontWeight.w500, 1.35, 0.01);
  static TextStyle get overline => _d(11, FontWeight.w500, 1.3, 0.06);
  static TextStyle get button => _d(15, FontWeight.w600, 1.0, 0.01);
  static TextStyle get username => _d(14, FontWeight.w600, 1.3, 0);
  static TextStyle get price => _d(16, FontWeight.w700, 1.2, 0);
  static TextStyle get priceStrike => _d(13, FontWeight.w400, 1.2, 0);
  static TextStyle get personName => _d(22, FontWeight.w700, 1.2, 0);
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
