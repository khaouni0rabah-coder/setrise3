/// Aurora UI v4.0 — Semantic color roles not covered by [ColorScheme].
///
/// [ColorScheme] carries primary/secondary/error/surface roles, but Aurora
/// also defines dedicated semantic roles (spec section 1) that must stay
/// stable across the whole app:
///
///   * like    — the like heart ONLY (never error, never discounts).
///   * success — confirmations, online status, successful actions.
///   * warning — alerts, star ratings, discount badges.
///   * info    — informational messages.
///
/// Exposing them through a [ThemeExtension] (instead of reading the static
/// [AuroraColors] constants inside widgets) keeps every consumer bound to
/// the ACTIVE theme, so the upcoming Theme Studio palettes flow through
/// without touching widget code.
library;

import 'package:flutter/material.dart';

import 'app_colors.dart';

@immutable
class AuroraSemanticColors extends ThemeExtension<AuroraSemanticColors> {
  const AuroraSemanticColors({
    required this.like,
    required this.success,
    required this.warning,
    required this.info,
  });

  /// Builds the role set from an existing Aurora token set — the single
  /// source of truth. No hex value is ever re-declared here.
  AuroraSemanticColors.fromTokens(AuroraColorTokens tokens)
      : like = tokens.like,
        success = tokens.success,
        warning = tokens.warning,
        info = tokens.info;

  /// Like heart ONLY — never reuse for error/discount/warning.
  final Color like;

  /// Confirmations, online status, successful actions.
  final Color success;

  /// Alerts, star ratings, discount badges.
  final Color warning;

  /// Informational messages.
  final Color info;

  /// Default Aurora Dark role set (derived, not re-declared).
  static final AuroraSemanticColors dark =
      AuroraSemanticColors.fromTokens(AuroraColors.dark);

  /// Default Aurora Light role set (derived, not re-declared).
  static final AuroraSemanticColors light =
      AuroraSemanticColors.fromTokens(AuroraColors.light);

  /// Reads the roles from the ACTIVE theme.
  ///
  /// Falls back to the stock Aurora roles for the current brightness when
  /// the extension is not registered (e.g. widget tests pumping a plain
  /// [ThemeData]). Consumers therefore never crash on a missing extension.
  static AuroraSemanticColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AuroraSemanticColors>() ??
        AuroraSemanticColors.fromTokens(AuroraColors.of(theme.brightness));
  }

  @override
  AuroraSemanticColors copyWith({
    Color? like,
    Color? success,
    Color? warning,
    Color? info,
  }) {
    return AuroraSemanticColors(
      like: like ?? this.like,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
    );
  }

  @override
  AuroraSemanticColors lerp(
      ThemeExtension<AuroraSemanticColors>? other, double t) {
    if (other is! AuroraSemanticColors) return this;
    return AuroraSemanticColors(
      like: Color.lerp(like, other.like, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}
