// Aurora v4 §5 content-adaptive engine · §6 purity/elevation/glass · §7 tone.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'av_colors.dart';

class _Sample {
  final Uint8List bytes;
  final int width, height;
  _Sample(this.bytes, this.width, this.height);
}

double? _dominantHue(_Sample s) {
  final bins = List<double>.filled(36, 0);
  final step = math.max(4, (s.width * s.height) ~/ 4000) * 4;
  for (var i = 0; i + 3 < s.bytes.length; i += step) {
    final r = s.bytes[i] / 255.0, g = s.bytes[i + 1] / 255.0, b = s.bytes[i + 2] / 255.0;
    final mx = math.max(r, math.max(g, b)), mn = math.min(r, math.min(g, b));
    final d = mx - mn;
    if (d < 0.06 || mx < 0.08) continue;
    double h;
    if (mx == r) {
      h = ((g - b) / d) % 6;
    } else if (mx == g) {
      h = (b - r) / d + 2;
    } else {
      h = (r - g) / d + 4;
    }
    h = (h * 60) % 360;
    if (h < 0) h += 360;
    bins[(h / 10).floor() % 36] += d * mx;
  }
  var best = -1;
  var bestV = 0.0;
  for (var i = 0; i < bins.length; i++) {
    if (bins[i] > bestV) { bestV = bins[i]; best = i; }
  }
  if (best < 0 || bestV <= 0) return null;
  return best * 10.0 + 5.0;
}

/// §5.1 once per asset · off the main isolate · in-memory cache · never blocks.
class AvContentColor {
  AvContentColor._();
  static final Map<String, Color> _cache = {};
  static final Set<String> _pending = {};
  static final ValueNotifier<int> revision = ValueNotifier(0);

  static Color? of(String id) => _cache[id];

  static Future<void> extract(String id, ImageProvider provider) async {
    if (_cache.containsKey(id) || _pending.contains(id)) return;
    _pending.add(id);
    try {
      final stream = provider.resolve(const ImageConfiguration());
      final done = Completer<ui.Image>();
      late ImageStreamListener listener;
      listener = ImageStreamListener((img, _) {
        if (!done.isCompleted) done.complete(img.image);
        stream.removeListener(listener);
      }, onError: (e, st) {
        if (!done.isCompleted) done.completeError(e);
        stream.removeListener(listener);
      });
      stream.addListener(listener);
      final image = await done.future.timeout(const Duration(seconds: 4));
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) return;
      final hue = await compute(_dominantHue,
          _Sample(data.buffer.asUint8List(), image.width, image.height));
      if (hue == null) return;
      // §5.2 clamp: L 10–18%, S ≤ 45%, hue untouched.
      _cache[id] = HSLColor.fromAHSL(1, hue, 0.42, 0.14).toColor();
      revision.value++;
    } catch (_) {
      // §5.1 fallback stays flat — extraction never blocks render.
    } finally {
      _pending.remove(id);
    }
  }
}

class AvFx {
  AvFx._();

  static List<BoxShadow> elevation1(AvPalette c) => [
        BoxShadow(color: Colors.black.withOpacity(c.dark ? 0.28 : 0.10),
            blurRadius: 24, offset: const Offset(0, 8)),
      ];

  static List<BoxShadow> elevation2(AvPalette c) => [
        BoxShadow(color: Colors.black.withOpacity(c.dark ? 0.35 : 0.14),
            blurRadius: 32, offset: const Offset(0, -4)),
      ];

  /// §6.6 — glass exists in exactly three surfaces.
  static Widget _glass(double blur, Color fill, BorderRadius radius, Widget child) =>
      ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
              decoration: BoxDecoration(color: fill, borderRadius: radius), child: child),
        ),
      );

  static Widget navGlass(AvPalette c, Widget child) =>
      _glass(16, c.surface.withOpacity(0.70), BorderRadius.circular(26), child);

  static Widget sheetGlass(AvPalette c, Widget child) => _glass(
      24,
      AvColors.tone(c.surface, 0.08, dark: c.dark).withOpacity(0.75),
      const BorderRadius.vertical(top: Radius.circular(26)),
      child);

  static Widget pillGlass(AvPalette c, Widget child) =>
      _glass(6, c.background.withOpacity(0.55), BorderRadius.circular(999), child);

  /// §5.3 bottom gradient; flat fallback until a tint is cached.
  static LinearGradient mediaScrim(String assetId, {double bottom = 0.85}) {
    final tint = AvContentColor.of(assetId);
    return LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: tint == null
          ? [Colors.black.withOpacity(0.75), Colors.black.withOpacity(0.35), Colors.transparent]
          : [Colors.black.withOpacity(bottom), tint.withOpacity(0.35), Colors.transparent],
      stops: const [0.0, 0.30, 0.90],
    );
  }

  /// §5.3 like burst = 70% like + 30% content color.
  static Color likeBurst(AvPalette c, String assetId) {
    final tint = AvContentColor.of(assetId);
    return tint == null ? c.like : Color.lerp(c.like, tint, 0.30)!;
  }

  /// Generated media (offline-first): stable two-hue art from a seed.
  static LinearGradient mediaArt(String seed) {
    final h = (seed.hashCode.abs() % 360).toDouble();
    return LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
      HSLColor.fromAHSL(1, h, 0.38, 0.22).toColor(),
      HSLColor.fromAHSL(1, (h + 48) % 360, 0.30, 0.11).toColor(),
    ]);
  }

  static LinearGradient ringUnviewed(AvPalette c) => LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.primary, c.secondary]);

  static LinearGradient ringLive(AvPalette c) => LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.success, c.info]);

  static double pulse(double t, {double from = 1, double to = 1.4}) =>
      from + (to - from) * (0.5 + 0.5 * math.sin(t * 2 * math.pi));
}
