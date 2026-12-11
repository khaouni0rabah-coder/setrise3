/// Aurora UI v4.0 — Typography (spec section 2).
///
/// Typeface: **Inter** only, all weights from the same family. Never mix
/// typefaces. Loaded at runtime via google_fonts (no bundled font files —
/// the custom font files previously declared in pubspec were never in
/// assets/).
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Aurora text roles (spec section 2).
class AuroraTextStyles {
  AuroraTextStyles._();

  /// Base Inter text theme for a brightness, with Aurora text colors
  /// applied. Used by [AuroraTheme] to build ThemeData.textTheme.
  static TextTheme textTheme(Brightness brightness) {
    // Text colors always come from the active semantic Aurora palette.
    // This prevents Typography from drifting away from Dark/Light tokens.
    final colors = AuroraColors.of(brightness);
    final base = GoogleFonts.interTextTheme().copyWith(
      displayLarge: _base(colors.textPrimary),
      displayMedium: _base(colors.textPrimary),
      displaySmall: _base(colors.textPrimary),
      headlineLarge: _base(colors.textPrimary),
      headlineMedium: _base(colors.textPrimary),
      headlineSmall: _base(colors.textPrimary),
      titleLarge: _base(colors.textPrimary),
      titleMedium: _base(colors.textPrimary),
      titleSmall: _base(colors.textPrimary),
      bodyLarge: _base(colors.textPrimary),
      bodyMedium: _base(colors.textPrimary),
      bodySmall: _base(colors.textSecondary),
      labelLarge: _base(colors.textPrimary),
      labelMedium: _base(colors.textPrimary),
      labelSmall: _base(colors.textSecondary),
    );
    return base.copyWith(
      // Aurora role sizes override the Material defaults.
      displayLarge: displayLarge.copyWith(color: colors.textPrimary),
      titleLarge: titleLarge.copyWith(color: colors.textPrimary),
      titleMedium: titleMedium.copyWith(color: colors.textPrimary),
      bodyLarge: bodyLarge.copyWith(color: colors.textPrimary),
      bodyMedium: bodyMedium.copyWith(color: colors.textPrimary),
      labelLarge: button.copyWith(color: colors.textPrimary),
      labelMedium: caption.copyWith(color: colors.textSecondary),
      labelSmall: overline.copyWith(color: colors.textSecondary),
      bodySmall: caption.copyWith(color: colors.textSecondary),
    );
  }

  static TextStyle _base(Color color) =>
      GoogleFonts.inter(color: color);

  /// Brand emphasis for SetRise names and selected creator labels.
  /// Uses the semantic violet token, never a sampled media color.
  static TextStyle brand(BuildContext context, TextStyle base) =>
      base.copyWith(color: AuroraColors.ofContext(context).brandViolet);

  /// Interactive text for links and actionable inline labels.
  static TextStyle interactive(BuildContext context, TextStyle base) =>
      base.copyWith(color: AuroraColors.ofContext(context).secondary);

  /// Social accent for expressive social labels (not status/errors).
  static TextStyle social(BuildContext context, TextStyle base) =>
      base.copyWith(color: AuroraColors.ofContext(context).social);

  /// Main screen title, app name. 28px Bold, 1.2, -0.02em.
  static final TextStyle displayLarge = GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.02 * 28,
  );

  /// Screen headers, section names. 20px SemiBold, 1.25, -0.01em.
  static final TextStyle titleLarge = GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: -0.01 * 20,
  );

  /// Card titles. 17px SemiBold, 1.3.
  static final TextStyle titleMedium = GoogleFonts.inter(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Primary text, product descriptions. 16px Regular, 1.45.
  static final TextStyle bodyLarge = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  /// Comment text, messages. 14px Regular, 1.4.
  static final TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  /// Timestamps, counters, secondary text, section headers.
  /// 13px Medium, 1.35, 0.01em.
  static final TextStyle caption = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.35,
    letterSpacing: 0.01 * 13,
  );

  /// UPPERCASE, small tags/badges. 11px Medium, 1.3, 0.06em.
  static final TextStyle overline = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.06 * 11,
  );

  /// Button labels. 15px SemiBold, 1.0, 0.01em.
  static final TextStyle button = GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.0,
    letterSpacing: 0.01 * 15,
  );

  /// Username, wherever it appears (spec section 14).
  /// 14px SemiBold, 1.3. Over a photo/video, always white.
  static final TextStyle username = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Current price on shop card. 16px Bold, 1.2.
  static final TextStyle price = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// Original price, line-through. 13px Regular, 1.2.
  static final TextStyle priceStrike = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.2,
    decoration: TextDecoration.lineThrough,
  );
}
