/// Studio ThemeData — rebuilt on Aurora UI v4.0.
///
/// [StudioTheme.dark] keeps its public API and now returns
/// [AuroraTheme.dark]; [StudioTheme.light] is new. Inter replaces the
/// previously declared custom font everywhere (its font files were
/// never in assets/fonts/ — see pubspec.yaml).
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'studio_colors.dart';

export 'studio_colors.dart';

class StudioTheme {
  StudioTheme._();

  /// Aurora Dark ThemeData.
  static ThemeData dark() => AuroraTheme.dark();

  /// Aurora Light ThemeData.
  static ThemeData light() => AuroraTheme.light();

  /// @deprecated Use [AuroraTheme.dark] / [AuroraTheme.light] directly.
  /// Kept for compat with older call sites.
  @Deprecated('Use AuroraTheme.dark() instead')
  static ThemeData buildDark() => AuroraTheme.dark();
}
