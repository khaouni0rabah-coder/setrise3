/// Aurora UI v4.0 — Theme (spec sections 1, 2, 7, 8, 15.5, 18).
///
/// Switching rule: bind to MediaQuery.platformBrightnessOf(context) by
/// default, with a manual Settings toggle (Dark / Light / System) stored
/// in SharedPreferences under [AuroraThemeModeNotifier.storageKey].
/// Define both as separate constants — never derive one from the other.
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';
import 'app_effects.dart';
import 'app_icons.dart';
import 'app_motion.dart';
import 'app_radius.dart';
import 'app_text_styles.dart';

/// Aurora theme-mode state, persisted in SharedPreferences.
///
/// Default is System (follows MediaQuery.platformBrightnessOf).
/// The Appearance section of Settings (spec section 13.4) writes here.
class AuroraThemeModeNotifier extends StateNotifier<ThemeMode> {
  AuroraThemeModeNotifier() : super(ThemeMode.system) {
    _load();
  }

  /// SharedPreferences key for the saved theme mode.
  static const String storageKey = 'aurora_theme_mode';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(storageKey);
      state = switch (saved) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      };
    } catch (_) {
      state = ThemeMode.system;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        storageKey,
        switch (mode) {
          ThemeMode.dark => 'dark',
          ThemeMode.light => 'light',
          ThemeMode.system => 'system',
        },
      );
    } catch (_) {
      // Persist failure is non-fatal: the in-memory mode still applies.
    }
  }
}

/// Riverpod provider for the Aurora theme mode (default: System).
final auroraThemeModeProvider =
    StateNotifierProvider<AuroraThemeModeNotifier, ThemeMode>(
  (ref) => AuroraThemeModeNotifier(),
);

/// Resolves the effective brightness for [mode] (System follows the
/// platform brightness).
Brightness auroraEffectiveBrightness(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.dark => Brightness.dark,
    ThemeMode.light => Brightness.light,
    ThemeMode.system =>
      ui.PlatformDispatcher.instance.platformBrightness,
  };
}

/// Aurora ThemeData factory. Dark and Light are separate constants —
/// never derive one from the other.
class AuroraTheme {
  AuroraTheme._();

  /// Aurora Dark (default mode).
  static ThemeData dark() => _build(Brightness.dark);

  /// Aurora Light.
  static ThemeData light() => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final tokens = AuroraColors.of(brightness);
    final isDark = brightness == Brightness.dark;
    final textTheme = AuroraTextStyles.textTheme(brightness);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      secondary: tokens.secondary,
      onSecondary: tokens.onPrimary,
      tertiary: tokens.brandViolet,
      onTertiary: tokens.onBrandViolet,
      error: tokens.error,
      onError: tokens.onError,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.surfaceVariant,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.divider,
      outlineVariant: tokens.divider,
    );

    // Buttons: true Stadium shape — radius = height / 2 (spec 8).
    // Standard 52px button -> 26px radius.
    final stadiumButtonStyle = ButtonStyle(
      shape: WidgetStateProperty.all(const StadiumBorder()),
      minimumSize: WidgetStateProperty.all(const Size(0, 52)),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 24),
      ),
      textStyle: WidgetStateProperty.all(AuroraTextStyles.button),
      animationDuration: AuroraMotion.micro,
      // Keep interaction feedback consistent across Material buttons.
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return null;
        if (states.contains(WidgetState.pressed)) {
          return tokens.onPrimary
              .withOpacity(AuroraColors.pressedOverlay);
        }
        if (states.contains(WidgetState.focused)) {
          return tokens.primary.withOpacity(AuroraColors.focusedRing);
        }
        if (states.contains(WidgetState.hovered)) {
          return tokens.primary.withOpacity(AuroraColors.hoverOverlay);
        }
        return null;
      }),
    );

    final primaryButtonBackground =
        WidgetStateProperty.resolveWith<Color>((states) {
      if (states.contains(WidgetState.disabled)) {
        return tokens.primary.withOpacity(
          AuroraColors.disabledContainerOpacity,
        );
      }
      return tokens.primary;
    });
    final primaryButtonForeground =
        WidgetStateProperty.resolveWith<Color>((states) {
      if (states.contains(WidgetState.disabled)) {
        return tokens.textDisabled;
      }
      return tokens.onPrimary;
    });
    final subtleButtonOverlay =
        WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.disabled)) return null;
      if (states.contains(WidgetState.pressed)) {
        return tokens.primary.withOpacity(AuroraColors.pressedOverlay);
      }
      if (states.contains(WidgetState.focused)) {
        return tokens.primary.withOpacity(AuroraColors.focusedRing);
      }
      if (states.contains(WidgetState.hovered)) {
        return tokens.primary.withOpacity(AuroraColors.hoverOverlay);
      }
      return null;
    });

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.background,
      canvasColor: tokens.surface,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: textTheme,
      fontFamily: 'Inter',
      iconTheme: IconThemeData(
        size: AuroraIcons.size,
        color: tokens.textPrimary,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          // Icon actions stay visually clean: no permanent pill/circle
          // fill. Only the state overlay appears while interacting.
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          foregroundColor: WidgetStateProperty.all(tokens.textPrimary),
          shape: WidgetStateProperty.all(const CircleBorder()),
          minimumSize: WidgetStateProperty.all(const Size(48, 48)),
          padding: WidgetStateProperty.all(const EdgeInsets.all(12)),
          animationDuration: AuroraMotion.micro,
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return null;
            if (states.contains(WidgetState.pressed)) {
              return tokens.secondary.withOpacity(
                AuroraColors.pressedOverlay,
              );
            }
            if (states.contains(WidgetState.focused)) {
              return tokens.secondary.withOpacity(
                AuroraColors.focusedRing,
              );
            }
            if (states.contains(WidgetState.hovered)) {
              return tokens.secondary.withOpacity(
                AuroraColors.hoverOverlay,
              );
            }
            return null;
          }),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.surface,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AuroraTextStyles.titleLarge.copyWith(
          color: tokens.textPrimary,
        ),
      ),
      // Bottom sheets / modals: Tone 3 tint in Dark (+8% white overlay)
      // paired with elevation2's shadow; 24px blur glass in the widget.
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark
            ? AuroraColors.surfaceTone(tokens.surface, AuroraEffects.tone3)
            : tokens.surface,
        modalBackgroundColor: isDark
            ? AuroraColors.surfaceTone(tokens.surface, AuroraEffects.tone3)
            : tokens.surface,
        modalElevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AuroraRadius.xl),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.divider,
        thickness: 1,
        space: 1,
      ),
      dividerColor: tokens.divider,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: stadiumButtonStyle.copyWith(
          backgroundColor: primaryButtonBackground,
          foregroundColor: primaryButtonForeground,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: stadiumButtonStyle.copyWith(
          backgroundColor: primaryButtonBackground,
          foregroundColor: primaryButtonForeground,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: stadiumButtonStyle.copyWith(
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.disabled)
                ? tokens.textDisabled
                : tokens.primary;
          }),
          overlayColor: subtleButtonOverlay,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: stadiumButtonStyle.copyWith(
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return BorderSide(
                color: tokens.divider.withOpacity(
                  AuroraColors.disabledContainerOpacity,
                ),
                width: 1,
              );
            }
            if (states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered)) {
              return BorderSide(color: tokens.primary, width: 1.2);
            }
            return BorderSide(color: tokens.divider, width: 1);
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.disabled)
                ? tokens.textDisabled
                : tokens.textPrimary;
          }),
          overlayColor: subtleButtonOverlay,
        ),
      ),
      // Inputs: rounded rectangles (NOT Stadium), 1.5px borders,
      // focused primary + 10% ring (spec 7.3, 15.5).
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceVariant,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: AuroraEffects.inputBorder(tokens.divider),
        enabledBorder: AuroraEffects.inputBorder(tokens.divider),
        focusedBorder: AuroraEffects.inputFocusedBorder(tokens.primary),
        errorBorder: AuroraEffects.inputErrorBorder(tokens.error),
        focusedErrorBorder: AuroraEffects.inputErrorBorder(tokens.error),
        hintStyle: AuroraTextStyles.bodyMedium.copyWith(
          color: tokens.textDisabled,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.surfaceVariant,
        selectedColor: tokens.primary,
        labelStyle: AuroraTextStyles.caption.copyWith(
          color: tokens.textPrimary,
        ),
        side: BorderSide(color: tokens.divider, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AuroraRadius.radiusPill),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: tokens.primary,
        inactiveTrackColor: tokens.divider,
        thumbColor: tokens.textPrimary,
        overlayColor: tokens.primary.withOpacity(0.16),
        trackHeight: 3,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.onPrimary;
          }
          return tokens.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.primary;
          }
          return tokens.divider;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.surfaceVariant,
        contentTextStyle: AuroraTextStyles.bodyMedium.copyWith(
          color: tokens.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AuroraRadius.md),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: tokens.surface.withOpacity(0.70),
        selectedItemColor: tokens.primary,
        unselectedItemColor: tokens.textSecondary,
        selectedLabelStyle: AuroraTextStyles.caption,
        unselectedLabelStyle: AuroraTextStyles.caption,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark
            ? AuroraColors.surfaceTone(tokens.surface, AuroraEffects.tone3)
            : tokens.surface,
        titleTextStyle: AuroraTextStyles.titleLarge.copyWith(
          color: tokens.textPrimary,
        ),
        contentTextStyle: AuroraTextStyles.bodyMedium.copyWith(
          color: tokens.textSecondary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AuroraRadius.xl),
        ),
      ),
    );
  }
}
