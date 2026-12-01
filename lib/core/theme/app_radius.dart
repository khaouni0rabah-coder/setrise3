/// Aurora UI v4.0 — Radius (spec section 6.4, 8, 18).
///
/// Squircle corners (ContinuousRectangleBorder) apply to cards with radius
/// >= 18px: Story, Video overlay elements, Person, Shop. NOT to buttons
/// (true Stadium shape instead) or elements under 12px radius
/// (badges, pills).
library;

import 'package:flutter/material.dart';

/// Aurora radius tokens.
class AuroraRadius {
  AuroraRadius._();

  /// Story card radius (squircle).
  static const double radiusCard = 22;

  /// Person card radius (squircle).
  static const double radiusCardLarge = 24;

  /// Shop card radius (squircle).
  static const double radiusShop = 18;

  /// Chips/badges — already effectively Stadium-shaped at small sizes.
  static const double radiusPill = 999;

  /// Stadium (pill) button radius: always exactly half the button's
  /// height. At the standard 52px button height, radius = 26px.
  /// Replaces the old fixed `radiusButton` (18px) token.
  static double stadiumRadius(double height) => height / 2;

  /// Squircle border for cards (radius >= 18px). Uses Flutter's built-in
  /// [ContinuousRectangleBorder] as the squircle approximation.
  static ShapeBorder squircleBorder(double radius) =>
      ContinuousRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      );

  /// Fallback when ContinuousRectangleBorder is unavailable: plain
  /// [RoundedRectangleBorder] at the same radius.
  static ShapeBorder roundedBorder(double radius) =>
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      );

  /// Legacy aliases (kept for compat with StudioRadius).
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = radiusPill;
}
