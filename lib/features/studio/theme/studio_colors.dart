/// Studio theme tokens — remapped to Aurora UI v4.0 (spec section 1).
///
/// Aurora is the single source of truth for every value in this file:
/// see lib/core/theme/app_colors.dart. The class and field names are kept
/// unchanged so the 15 files that import [StudioColors] keep compiling.
///
/// CONTRAST WARNING (Aurora spec section 1): the old `accent` was pink
/// #FF2D55 used with WHITE text. Aurora's accent is silver #E4E6EB —
/// silver with white text FAILS contrast. Every site that used
/// `StudioColors.accent` as a background with a white foreground was
/// changed to use `AuroraColors.dark.onPrimary` (#14161B) as the
/// foreground instead (see lib/features/studio/widgets/studio_button.dart).
/// Where `accent` is text/icon on a dark background, silver is fine.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class StudioColors {
  StudioColors._();

  /// Aurora background #0B0F14 (was #000000).
  static const Color canvas = AuroraColors.dark.background;

  /// Aurora surface #131922 (was #0A0A0B).
  static const Color surface = AuroraColors.dark.surface;

  /// Aurora surfaceVariant #1A2230 (was #161618).
  static const Color surfaceRaised = AuroraColors.dark.surfaceVariant;

  /// Aurora divider #2A3443 (was #2A2A2E).
  static const Color separator = AuroraColors.dark.divider;

  /// Aurora textPrimary #FFFFFF (was #FAFAFA).
  static const Color textPrimary = AuroraColors.dark.textPrimary;

  /// Aurora textSecondary #AAB2C5 (was #B0B0B5).
  static const Color textSecondary = AuroraColors.dark.textSecondary;

  /// Aurora textDisabled #565D6B (was #6E6E73).
  static const Color textTertiary = AuroraColors.dark.textDisabled;

  /// Aurora primary — broken white/silver #E4E6EB (was pink #FF2D55).
  /// The purple originally used for primary was removed from Aurora.
  /// See the contrast warning at the top of this file before using this
  /// as a background: pair it with [onAccent] (#14161B), never white.
  static const Color accent = AuroraColors.dark.primary;

  /// Foreground to use on top of [accent] (silver): near-black #14161B.
  /// Aurora onPrimary in Dark mode.
  static const Color onAccent = AuroraColors.dark.onPrimary;

  /// Aurora secondary #4CC9F0 (was purple #A855F7).
  static const Color accentSecondary = AuroraColors.dark.secondary;

  /// Aurora success #2ECC71 (was #34C759).
  static const Color accentTertiary = AuroraColors.dark.success;

  /// Aurora warning #F4B400 (was #FF9500).
  static const Color warning = AuroraColors.dark.warning;

  /// Aurora error #EB4D4B (was #FF453A).
  static const Color error = AuroraColors.dark.error;

  /// Aurora like #FF4D6D — heart ONLY, never reuse elsewhere.
  static const Color like = AuroraColors.dark.like;

  /// Aurora info == secondary #4CC9F0.
  static const Color info = AuroraColors.dark.info;

  /// Aurora success #2ECC71.
  static const Color success = AuroraColors.dark.success;

  // ─── Timeline track colors ──────────────────────────────────────────
  // Timeline track colors — mapped to the nearest Aurora token
  // (purple sticker -> secondary: purple is removed by Aurora).
  // They still identify track types in the editor timeline.
  static const Color trackVideo = AuroraColors.dark.secondary;
  static const Color trackAudio = AuroraColors.dark.success;
  static const Color trackText = AuroraColors.dark.warning;
  static const Color trackSticker = AuroraColors.dark.secondary;
  static const Color trackEffect = AuroraColors.dark.like;
  static const Color trackImage = AuroraColors.dark.secondary;

  /// Unviewed story ring gradient: primary -> secondary, 135 degrees
  /// (spec section 9.1). Was pink -> purple -> blue.
  static const List<Color> accentGradient = [
    AuroraColors.dark.primary,
    AuroraColors.dark.secondary,
  ];

  /// Story ring gradient (unviewed): primary -> secondary.
  static const List<Color> storyGradient = [
    AuroraColors.dark.primary,
    AuroraColors.dark.secondary,
  ];

  /// Live story ring gradient: success -> info, 135 degrees
  /// (spec section 9.1).
  static const List<Color> liveStoryGradient = [
    AuroraColors.dark.success,
    AuroraColors.dark.secondary,
  ];

  /// Tonal elevation helper (spec section 7.2) — delegates to Aurora.
  static Color surfaceTone(Color baseColor, double percent) =>
      AuroraColors.surfaceTone(baseColor, percent);
}

class StudioSpacing {
  StudioSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Aurora 8pt-grid aliases (spec section 18).
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space48 = 48;
}

class StudioRadius {
  StudioRadius._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  /// Aurora card radii (squircle, spec section 6.4).
  static const double radiusCard = 22;
  static const double radiusCardLarge = 24;
  static const double radiusShop = 18;
  static const double radiusPill = 999;

  /// Stadium (pill) button radius: always exactly half the button's
  /// height (spec section 8). Replaces the old fixed 18px button radius.
  static double stadiumRadius(double height) => height / 2;

  /// @deprecated Use [stadiumRadius] instead. The old fixed 18px button
  /// radius contradicts Aurora's Stadium rule (radius = height / 2).
  @Deprecated('Use stadiumRadius(height) instead — Aurora Stadium rule')
  static const double button = 18;
}
