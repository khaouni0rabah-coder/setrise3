/// Aurora UI v4.0 — Spacing (spec section 18).
///
/// 8pt grid. Dense areas (comments, chat list, forms, Sectioned List Row)
/// use 16px; airy feed/browse screens (shop grid, profile grid) use
/// 20–24px as a deliberate exception (spec section 6.3).
library;

/// Aurora spacing tokens.
class AuroraSpacing {
  AuroraSpacing._();

  /// Spec section 18 aliases (8pt grid).
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space48 = 48;

  /// Dense contexts: comments, chat list, forms, Sectioned List Row.
  static const double dense = 16;

  /// Airy contexts: feed/browse screens (shop grid, profile grid).
  static const double airy = 24;

  /// Legacy t-shirt aliases (kept for compat with StudioSpacing).
  static const double xs = space4;
  static const double sm = space8;
  static const double md = space12;
  static const double lg = space16;
  static const double xl = space24;
  static const double xxl = space32;
  static const double xxxl = space48;
}
