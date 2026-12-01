/// Aurora UI v4.0 — Semantic Color System (spec section 1).
///
/// Rule: code never reads a literal hex value — it reads a role
/// (e.g. [AuroraColors.dark.primary]). The purple originally used for
/// primary was removed (it clashed with the palette) and replaced with a
/// broken white/silver.
///
/// Dark is the default mode. Light is a separate constant set — never
/// derived from Dark.
library;

import 'package:flutter/material.dart';

/// All Aurora semantic tokens for one brightness.
class AuroraColorTokens {
  const AuroraColorTokens({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.divider,
    required this.primary,
    required this.secondary,
    required this.like,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.onPrimary,
  });

  /// Base screen background.
  final Color background;

  /// Top/bottom bars, sheets.
  final Color surface;

  /// Cards, slightly elevated elements.
  final Color surfaceVariant;

  /// Separators, subtle borders.
  final Color divider;

  /// Primary buttons, active state, links. Broken white/silver in Dark,
  /// muted graphite-silver in Light.
  final Color primary;

  /// Secondary accents, highlighted icons.
  final Color secondary;

  /// Like heart ONLY — never reuse elsewhere.
  final Color like;

  /// Confirmations, online status, successful actions.
  final Color success;

  /// Alerts, star ratings, discount badges.
  final Color warning;

  /// Errors, destructive actions.
  final Color error;

  /// Same as [secondary] — informational messages.
  final Color info;

  /// Primary text.
  final Color textPrimary;

  /// Secondary text, dates, muted captions.
  final Color textSecondary;

  /// Disabled text.
  final Color textDisabled;

  /// Text/icon on top of primary. Near-black in Dark (primary is light),
  /// white in Light (primary is dark enough).
  final Color onPrimary;
}

/// Aurora color system — Dark (default) + Light (spec section 1).
class AuroraColors {
  AuroraColors._();

  /// Aurora Dark (default mode).
  static const AuroraColorTokens dark = AuroraColorTokens(
    background: Color(0xFF0B0F14),
    surface: Color(0xFF131922),
    surfaceVariant: Color(0xFF1A2230),
    divider: Color(0xFF2A3443),
    primary: Color(0xFFE4E6EB),
    secondary: Color(0xFF4CC9F0),
    like: Color(0xFFFF4D6D),
    success: Color(0xFF2ECC71),
    warning: Color(0xFFF4B400),
    error: Color(0xFFEB4D4B),
    info: Color(0xFF4CC9F0),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFAAB2C5),
    textDisabled: Color(0xFF565D6B),
    onPrimary: Color(0xFF14161B),
  );

  /// Aurora Light.
  ///
  /// Note: [AuroraColorTokens.surfaceVariant] is white in Light, so cards
  /// need a 1px [#E4E7EC] hairline border — white-on-white has no natural
  /// contrast (see [AuroraEffects.hairlineCardBorder]).
  static const AuroraColorTokens light = AuroraColorTokens(
    background: Color(0xFFF7F8FA),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFFFFFFF),
    divider: Color(0xFFE4E7EC),
    primary: Color(0xFF53565F),
    secondary: Color(0xFF0FA3D9),
    like: Color(0xFFE63950),
    success: Color(0xFF1E9A56),
    warning: Color(0xFFC98A00),
    error: Color(0xFFD93F3F),
    info: Color(0xFF0FA3D9),
    textPrimary: Color(0xFF10131A),
    textSecondary: Color(0xFF5C6370),
    textDisabled: Color(0xFFB0B5BF),
    onPrimary: Color(0xFFFFFFFF),
  );

  /// Returns the token set for [brightness].
  static AuroraColorTokens of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// Returns the token set for the brightness of the current [Theme].
  /// Use this in build methods (non-const expressions) so screens follow
  /// the active Dark / Light mode. In const expressions (static const
  /// fields, const constructors, model defaults) use [dark] / [light]
  /// directly — a const expression cannot read the Theme.
  static AuroraColorTokens ofContext(BuildContext context) =>
      of(Theme.of(context).brightness);

  /// Tonal elevation helper (spec section 7.2): blends white into
  /// [baseColor] at [percent] (0.0–1.0). Stays entirely inside Aurora's
  /// neutrals — never introduces an accent color into a surface tint.
  ///
  /// Tones (Dark only): Tone 1 = 0.03, Tone 2 = 0.05, Tone 3 = 0.08.
  static Color surfaceTone(Color baseColor, double percent) {
    assert(percent >= 0 && percent <= 1);
    return Color.fromRGBO(
      (baseColor.red + (255 - baseColor.red) * percent).round(),
      (baseColor.green + (255 - baseColor.green) * percent).round(),
      (baseColor.blue + (255 - baseColor.blue) * percent).round(),
      1,
    );
  }

  /// State-layer overlay opacity (spec section 7.3).
  static const double hoverOverlay = 0.04;
  static const double pressedOverlay = 0.08;
  static const double focusedRing = 0.10;

  /// Disabled content is drawn at 38% opacity; a disabled container at
  /// 12% opacity of its base color (spec section 7.3).
  static const double disabledContentOpacity = 0.38;
  static const double disabledContainerOpacity = 0.12;
}
