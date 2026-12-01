/// Studio theme provider — now backed by Aurora UI v4.0.
///
/// [studioThemeProvider] keeps its name and its [ThemeData] type for
/// compat: it resolves the Aurora ThemeData for the current theme mode
/// (Dark / Light / System, persisted in SharedPreferences under
/// `aurora_theme_mode`; default System).
///
/// [studioThemeModeProvider] exposes the mode itself so screens (e.g.
/// Settings > Appearance) can read and change it.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';

export '../../../core/theme/app_theme.dart'
    show auroraThemeModeProvider, AuroraThemeModeNotifier;

/// Theme mode (Dark / Light / System). Default: System.
final studioThemeModeProvider = auroraThemeModeProvider;

/// Aurora ThemeData for the current theme mode.
final studioThemeProvider = Provider<ThemeData>((ref) {
  final mode = ref.watch(auroraThemeModeProvider);
  return switch (auroraEffectiveBrightness(mode)) {
    Brightness.dark => AuroraTheme.dark(),
    Brightness.light => AuroraTheme.light(),
  };
});
