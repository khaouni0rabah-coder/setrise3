// Aurora v4 §1 + §7 — semantic tokens only. No literal hex outside this file.
import 'package:flutter/material.dart';

@immutable
class AvPalette {
  final Color background, surface, surfaceVariant, divider, primary, onPrimary,
      secondary, like, success, warning, error, info,
      textPrimary, textSecondary, textDisabled;
  final bool dark;
  const AvPalette({
    required this.background, required this.surface, required this.surfaceVariant,
    required this.divider, required this.primary, required this.onPrimary,
    required this.secondary, required this.like, required this.success,
    required this.warning, required this.error, required this.info,
    required this.textPrimary, required this.textSecondary,
    required this.textDisabled, required this.dark,
  });

  static const AvPalette darkPalette = AvPalette(
    background: Color(0xFF0B0F14), surface: Color(0xFF131922),
    surfaceVariant: Color(0xFF1A2230), divider: Color(0xFF2A3443),
    primary: Color(0xFFE4E6EB), onPrimary: Color(0xFF14161B),
    secondary: Color(0xFF4CC9F0), like: Color(0xFFFF4D6D),
    success: Color(0xFF2ECC71), warning: Color(0xFFF4B400),
    error: Color(0xFFEB4D4B), info: Color(0xFF4CC9F0),
    textPrimary: Color(0xFFFFFFFF), textSecondary: Color(0xFFAAB2C5),
    textDisabled: Color(0xFF565D6B), dark: true,
  );

  static const AvPalette lightPalette = AvPalette(
    background: Color(0xFFF7F8FA), surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFFFFFFF), divider: Color(0xFFE4E7EC),
    primary: Color(0xFF53565F), onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF0FA3D9), like: Color(0xFFE63950),
    success: Color(0xFF1E9A56), warning: Color(0xFFC98A00),
    error: Color(0xFFD93F3F), info: Color(0xFF0FA3D9),
    textPrimary: Color(0xFF10131A), textSecondary: Color(0xFF5C6370),
    textDisabled: Color(0xFFB0B5BF), dark: false,
  );
}

class AvColors {
  AvColors._();
  static AvPalette of(BuildContext c) => Theme.of(c).brightness == Brightness.dark
      ? AvPalette.darkPalette
      : AvPalette.lightPalette;

  /// §7.2 Tone 1 = .03 · Tone 2 = .05 · Tone 3 = .08 (Dark only).
  static Color tone(Color base, double pct, {required bool dark}) =>
      dark ? Color.alphaBlend(Colors.white.withOpacity(pct), base) : base;

  static Color pressed(Color on) => on.withOpacity(0.08);
  static Color hover(Color on) => on.withOpacity(0.04);
  static Color focusRing(Color primary) => primary.withOpacity(0.10);
  static const double disabledContent = 0.38;
  static const double disabledContainer = 0.12;

  static Color hairline(AvPalette c) => c.divider.withOpacity(0.60);
}
