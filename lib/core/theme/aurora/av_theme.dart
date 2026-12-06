// Aurora v4 §1.2 + §18 — dark and light defined separately, never derived.
import 'package:flutter/material.dart';

import 'av_colors.dart';
import 'av_type_metrics.dart';

class AvTheme {
  AvTheme._();

  static ThemeData dark() => _build(AvPalette.darkPalette, Brightness.dark);
  static ThemeData light() => _build(AvPalette.lightPalette, Brightness.light);

  static ThemeData _build(AvPalette c, Brightness b) {
    final scheme = (b == Brightness.dark ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
      brightness: b,
      primary: c.primary, onPrimary: c.onPrimary,
      secondary: c.secondary, onSecondary: c.onPrimary,
      surface: c.surface, onSurface: c.textPrimary,
      error: c.error, onError: Colors.white,
      outline: c.divider,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      fontFamily: AvText.family,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dividerColor: c.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AvText.titleLarge.copyWith(color: c.textPrimary),
        iconTheme: IconThemeData(color: c.textPrimary, size: AvSize.icon),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.surfaceVariant,
        contentTextStyle: AvText.bodyMedium.copyWith(color: c.textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: TextTheme(
        displayLarge: AvText.displayLarge.copyWith(color: c.textPrimary),
        titleLarge: AvText.titleLarge.copyWith(color: c.textPrimary),
        titleMedium: AvText.titleMedium.copyWith(color: c.textPrimary),
        bodyLarge: AvText.bodyLarge.copyWith(color: c.textPrimary),
        bodyMedium: AvText.bodyMedium.copyWith(color: c.textPrimary),
        labelSmall: AvText.overline.copyWith(color: c.textSecondary),
      ),
    );
  }
}
