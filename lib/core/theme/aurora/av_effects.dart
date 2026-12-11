// Compatibility facade for Av* widgets.
// Elevation, glass and content-adaptive tint are delegated to Aurora's
// central effects implementation; no parallel color engine is kept here.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_effects.dart';
import 'av_colors.dart';

class AvContentColor {
  AvContentColor._();

  static final ValueNotifier<int> revision = ValueNotifier(0);

  static Color? of(String assetId) => AuroraContentColor.cached(assetId);

  static Future<void> extract(String assetId, ImageProvider provider) async {
    final color = await AuroraContentColor.extractFromImageProvider(
      provider: provider,
      configuration: const ImageConfiguration(),
      assetId: assetId,
    );
    if (color != AuroraContentColor.fallback) revision.value++;
  }
}

class AvFx {
  AvFx._();

  static List<BoxShadow> elevation1(AvPalette c) =>
      AuroraElevation.elevation1;

  static List<BoxShadow> elevation2(AvPalette c) =>
      AuroraElevation.elevation2;

  static Widget _glass(
    double blur,
    Color fill,
    BorderRadius radius,
    Widget child,
  ) => ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(color: fill, borderRadius: radius),
            child: child,
          ),
        ),
      );

  static Widget navGlass(AvPalette c, Widget child) => _glass(
        AuroraGlass.navBlur,
        c.surface.withOpacity(AuroraGlass.navFillOpacity),
        BorderRadius.circular(26),
        child,
      );

  static Widget sheetGlass(AvPalette c, Widget child) => _glass(
        AuroraGlass.sheetBlur,
        AvColors.tone(c.surface, AuroraEffects.tone3, dark: c.dark)
            .withOpacity(AuroraGlass.sheetFillOpacity),
        const BorderRadius.vertical(top: Radius.circular(26)),
        child,
      );

  static Widget pillGlass(AvPalette c, Widget child) => _glass(
        AuroraGlass.pillBlur,
        c.background.withOpacity(AuroraGlass.pillFillOpacity),
        BorderRadius.circular(999),
        child,
      );

  /// Content tint comes from the central Aurora cache. Until the actual
  /// image provider has completed extraction, keep the documented fallback.
  static LinearGradient mediaScrim(String assetId, {double bottom = 0.85}) {
    final tint = AvContentColor.of(assetId);
    return tint == null
        ? AuroraContentColor.fallbackBottomGradient
        : LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withOpacity(bottom),
              tint.withOpacity(0.35),
              Colors.transparent,
            ],
            stops: const [0.0, 0.30, 0.90],
          );
  }

  static Color likeBurst(AvPalette c, String assetId) {
    final tint = AvContentColor.of(assetId);
    return tint == null
        ? c.like
        : AuroraContentColor.likeBurst(c.like, tint);
  }

  /// Placeholder art uses a restrained, brand-consistent Violet/Cyan pair.
  static LinearGradient mediaArt(String seed) {
    final shift = (seed.hashCode.abs() % 18).toDouble();
    final violet = HSLColor.fromColor(AuroraColors.dark.brandViolet)
        .withLightness((0.22 + shift / 300).clamp(0.18, 0.28))
        .toColor();
    final cyan = HSLColor.fromColor(AuroraColors.dark.secondary)
        .withLightness((0.16 + shift / 360).clamp(0.14, 0.22))
        .toColor();
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [violet, Color.lerp(violet, cyan, 0.52)!],
    );
  }

  static LinearGradient ringUnviewed(AvPalette c) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [c.brandViolet, c.secondary],
      );

  static LinearGradient ringLive(AvPalette c) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [c.success, c.info],
      );

  static double pulse(double t, {double from = 1, double to = 1.4}) =>
      from + (to - from) * (0.5 + 0.5 * math.sin(t * 2 * math.pi));
}
