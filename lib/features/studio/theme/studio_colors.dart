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
/// changed to use `Color(0xFF14161B)` (#14161B) as the
/// foreground instead (see lib/features/studio/widgets/studio_button.dart).
/// Where `accent` is text/icon on a dark background, silver is fine.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class StudioColors {
  StudioColors._();

  /// Aurora background #0B0F14 (was #000000).
  static const Color canvas = Color(0xFF0B0F14);

  /// Aurora surface #131922 (was #0A0A0B).
  static const Color surface = Color(0xFF131922);

  /// Aurora surfaceVariant #1A2230 (was #161618).
  static const Color surfaceRaised = Color(0xFF1A2230);

  /// Aurora divider #2A3443 (was #2A2A2E).
  static const Color separator = Color(0xFF2A3443);

  /// Aurora textPrimary #FFFFFF (was #FAFAFA).
  static const Color textPrimary = Color(0xFFFFFFFF);

  /// Aurora textSecondary #AAB2C5 (was #B0B0B5).
  static const Color textSecondary = Color(0xFFAAB2C5);

  /// Aurora textDisabled #565D6B (was #6E6E73).
  static const Color textTertiary = Color(0xFF565D6B);

  /// Aurora primary — broken white/silver #E4E6EB (was pink #FF2D55).
  /// The purple originally used for primary was removed from Aurora.
  /// See the contrast warning at the top of this file before using this
  /// as a background: pair it with [onAccent] (#14161B), never white.
  static const Color accent = Color(0xFFE4E6EB);

  /// Foreground to use on top of [accent] (silver): near-black #14161B.
  /// Aurora onPrimary in Dark mode.
  static const Color onAccent = Color(0xFF14161B);

  /// Aurora secondary #4CC9F0 (was purple #A855F7).
  static const Color accentSecondary = Color(0xFF4CC9F0);

  /// Aurora success #2ECC71 (was #34C759).
  static const Color accentTertiary = Color(0xFF2ECC71);

  /// Aurora warning #F4B400 (was #FF9500).
  static const Color warning = Color(0xFFF4B400);

  /// Aurora error #EB4D4B (was #FF453A).
  static const Color error = Color(0xFFEB4D4B);

  /// Aurora like #FF4D6D — heart ONLY, never reuse elsewhere.
  static const Color like = Color(0xFFFF4D6D);

  /// Aurora info == secondary #4CC9F0.
  static const Color info = Color(0xFF4CC9F0);

  /// Aurora success #2ECC71.
  static const Color success = Color(0xFF2ECC71);

  // ─── Timeline track colors ──────────────────────────────────────────
  // Timeline track colors — mapped to the nearest Aurora token
  // (purple sticker -> secondary: purple is removed by Aurora).
  // They still identify track types in the editor timeline.
  static const Color trackVideo = Color(0xFF4CC9F0);
  static const Color trackAudio = Color(0xFF2ECC71);
  static const Color trackText = Color(0xFFF4B400);
  static const Color trackSticker = Color(0xFF4CC9F0);
  static const Color trackEffect = Color(0xFFFF4D6D);
  static const Color trackImage = Color(0xFF4CC9F0);

  /// Unviewed story ring gradient: primary -> secondary, 135 degrees
  /// (spec section 9.1). Was pink -> purple -> blue.
  static const List<Color> accentGradient = [
    Color(0xFFE4E6EB),
    Color(0xFF4CC9F0),
  ];

  /// Story ring gradient (unviewed): primary -> secondary.
  static const List<Color> storyGradient = [
    Color(0xFFE4E6EB),
    Color(0xFF4CC9F0),
  ];

  /// Live story ring gradient: success -> info, 135 degrees
  /// (spec section 9.1).
  static const List<Color> liveStoryGradient = [
    Color(0xFF2ECC71),
    Color(0xFF4CC9F0),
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
