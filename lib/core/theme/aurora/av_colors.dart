// Compatibility facade for older Av* widgets.
// AuroraColorTokens remains the single semantic color source of truth.
import 'package:flutter/material.dart';

import '../app_colors.dart';

@immutable
class AvPalette {
  final Color background, surface, surfaceVariant, divider, primary, onPrimary;
  final Color secondary, brandViolet, onBrandViolet, social, like, success, warning, error, onError, onWarning, info;
  final Color textPrimary, textSecondary, textDisabled;
  final bool dark;

  const AvPalette({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.divider,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.brandViolet,
    required this.onBrandViolet,
    required this.social,
    required this.like,
    required this.success,
    required this.warning,
    required this.error,
    required this.onError,
    required this.onWarning,
    required this.info,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.dark,
  });

  factory AvPalette.fromAurora(
    AuroraColorTokens tokens, {
    required bool dark,
  }) {
    return AvPalette(
      background: tokens.background,
      surface: tokens.surface,
      surfaceVariant: tokens.surfaceVariant,
      divider: tokens.divider,
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      secondary: tokens.secondary,
      brandViolet: tokens.brandViolet,
      onBrandViolet: tokens.onBrandViolet,
      social: tokens.social,
      like: tokens.like,
      success: tokens.success,
      warning: tokens.warning,
      error: tokens.error,
      onError: tokens.onError,
      onWarning: tokens.onWarning,
      info: tokens.info,
      textPrimary: tokens.textPrimary,
      textSecondary: tokens.textSecondary,
      textDisabled: tokens.textDisabled,
      dark: dark,
    );
  }

  static final AvPalette darkPalette =
      AvPalette.fromAurora(AuroraColors.dark, dark: true);
  static final AvPalette lightPalette =
      AvPalette.fromAurora(AuroraColors.light, dark: false);
}

/// Backwards-compatible helpers used by Av* feature widgets. All values
/// resolve through the same Aurora v4 semantic tokens as the rest of app.
class AvColors {
  AvColors._();

  static AvPalette of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return AvPalette.fromAurora(
      AuroraColors.of(brightness),
      dark: brightness == Brightness.dark,
    );
  }

  static Color tone(Color base, double pct, {required bool dark}) =>
      dark ? AuroraColors.surfaceTone(base, pct) : base;

  static Color pressed(Color on) =>
      on.withOpacity(AuroraColors.pressedOverlay);
  static Color hover(Color on) => on.withOpacity(AuroraColors.hoverOverlay);
  static Color focusRing(Color primary) =>
      primary.withOpacity(AuroraColors.focusedRing);
  static const double disabledContent = AuroraColors.disabledContentOpacity;
  static const double disabledContainer =
      AuroraColors.disabledContainerOpacity;

  static Color hairline(AvPalette colors) =>
      colors.divider.withOpacity(0.60);
}
