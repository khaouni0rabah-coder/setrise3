/// Aurora UI v4.0 — Effects (spec sections 5, 6, 7, 15.3).
///
/// Content-adaptive color engine (Vero / Apple Music-style), tonal
/// elevation, state layers, glass scope, and skeleton loading.
///
/// NOTE: the extraction library named in the spec is DISCONTINUED on
/// pub.dev (verified 2026-12-01), so extraction is implemented locally
/// with dart:ui pixel sampling inside a compute() isolate instead.
library;

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

/// Content-adaptive color engine (spec section 5).
///
/// Reads the dominant color of the content and lets a whisper of it tint
/// the overlay — never a flat black gradient behind every photo/video.
///
/// Hard rule: content color is never used for text, never at full
/// opacity, and never replaces a semantic token.
class AuroraContentColor {
  AuroraContentColor._();

  /// In-memory cache by asset id. Persisted to disk cache for
  /// previously-seen content by the caller (asset id -> ARGB int).
  static final Map<String, Color> _cache = {};

  /// Fallback when extraction fails / is pending / asset is solid-color:
  /// flat rgba(0,0,0,0.75) gradient — never blocks render.
  static const Color fallback = Color.fromRGBO(0, 0, 0, 0.75);

  /// Extracts the clamped dominant color for [assetId] from raw image
  /// bytes ([imageBytes], e.g. a decoded thumbnail). Runs off the main
  /// isolate via compute() — never drops a scroll frame. Extraction
  /// happens once per media asset, on first decode — never per frame or
  /// per scroll.
  ///
  /// Returns the clamped color, or [fallback] on any failure.
  static Future<Color> extract({
    required String assetId,
    required Uint8List imageBytes,
  }) async {
    final cached = _cache[assetId];
    if (cached != null) return cached;
    try {
      final color = await compute(_extractInIsolate, imageBytes);
      final clamped = clamp(color);
      _cache[assetId] = clamped;
      return clamped;
    } catch (_) {
      return fallback;
    }
  }

  /// Extracts color directly from an ImageProvider after Flutter has
  /// decoded it. This connects Aurora's existing content-color engine to
  /// real NetworkImage / AssetImage cards without requiring callers to
  /// manually download or pass raw image bytes.
  ///
  /// A tiny 48x48 thumbnail is rasterized before encoding, so large photos
  /// are never copied as full-resolution PNGs for color sampling. Results
  /// are cached by the provider's resolved cache key and shared in-flight.
  static Future<Color> extractFromImageProvider({
    required ImageProvider provider,
    required ImageConfiguration configuration,
    String? assetId,
  }) async {
    try {
      final key = await provider.obtainKey(configuration);
      final cacheId = assetId ?? '${key.runtimeType}:$key';
      final cachedColor = _cache[cacheId];
      if (cachedColor != null) return cachedColor;

      final pending = _providerPending[cacheId];
      if (pending != null) return pending;

      final future = _extractProviderColor(
        assetId: cacheId,
        provider: provider,
        configuration: configuration,
      );
      _providerPending[cacheId] = future;
      try {
        final color = await future;
        if (color != fallback) _cache[cacheId] = color;
        return color;
      } finally {
        _providerPending.remove(cacheId);
      }
    } catch (_) {
      return fallback;
    }
  }

  static final Map<String, Future<Color>> _providerPending = {};

  static Future<Color> _extractProviderColor({
    required String assetId,
    required ImageProvider provider,
    required ImageConfiguration configuration,
  }) async {
    final imageCompleter = Completer<ui.Image>();
    final stream = provider.resolve(configuration);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, bool synchronousCall) {
        if (!imageCompleter.isCompleted) {
          imageCompleter.complete(info.image.clone());
        }
      },
      onError: (Object error, StackTrace? stackTrace) {
        if (!imageCompleter.isCompleted) {
          imageCompleter.completeError(error, stackTrace);
        }
      },
    );
    stream.addListener(listener);

    ui.Image? sourceImage;
    ui.Picture? picture;
    ui.Image? thumbnail;
    try {
      sourceImage = await imageCompleter.future.timeout(
        const Duration(seconds: 12),
      );
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawImageRect(
        sourceImage,
        ui.Rect.fromLTWH(
          0,
          0,
          sourceImage.width.toDouble(),
          sourceImage.height.toDouble(),
        ),
        const ui.Rect.fromLTWH(0, 0, 48, 48),
        ui.Paint()..filterQuality = ui.FilterQuality.low,
      );
      picture = recorder.endRecording();
      thumbnail = await picture.toImage(48, 48);
      final png = await thumbnail.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (png == null) return fallback;
      return extract(
        assetId: assetId,
        imageBytes: png.buffer.asUint8List(),
      );
    } catch (_) {
      return fallback;
    } finally {
      stream.removeListener(listener);
      thumbnail?.dispose();
      picture?.dispose();
      sourceImage?.dispose();
    }
  }

  /// Synchronous cache lookup. Returns null when not extracted yet —
  /// callers must render the [fallback] gradient meanwhile.
  static Color? cached(String assetId) => _cache[assetId];

  /// Pre-seeds the cache (e.g. from a persisted disk cache).
  static void seed(String assetId, Color color) {
    _cache[assetId] = clamp(color);
  }

  /// Clears the in-memory cache.
  static void clearCache() => _cache.clear();

  /// Tames the extracted color (spec section 5.2) so it stays "pure",
  /// not loud: Lightness clamped to 10–18% (white text stays legible),
  /// Saturation max 45% (no neon/candy), Hue untouched (the hue is what
  /// makes each piece of content feel distinct).
  static Color clamp(Color color) {
    final hsl = HSLColor.fromColor(color);
    final clamped = hsl.withLightness(
      hsl.lightness.clamp(0.10, 0.18).toDouble(),
    ).withSaturation(
      hsl.saturation > 0.45 ? 0.45 : hsl.saturation,
    );
    return clamped.toColor();
  }

  /// Video/Story/Person bottom gradient (spec section 5.3):
  /// rgba(0,0,0,0.85) at bottom, blending toward
  /// rgba(clampedColor, 0.35) near 70% height, fading out at 90%.
  static LinearGradient bottomGradient(Color clampedColor) =>
      LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        stops: const [0.0, 0.7, 0.9],
        colors: [
          const Color.fromRGBO(0, 0, 0, 0.85),
          clampedColor.withOpacity(0.35),
          clampedColor.withOpacity(0.0),
        ],
      );

  /// Plain fallback bottom gradient (extraction pending/failed).
  static const LinearGradient fallbackBottomGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    stops: [0.0, 0.55],
    colors: [
      Color.fromRGBO(0, 0, 0, 0.75),
      Color.fromRGBO(0, 0, 0, 0.0),
    ],
  );

  /// Profile-ring glow (video card avatar): soft 6–8% opacity ambient
  /// glow (8px blur) in the clamped content color.
  static BoxShadow avatarGlow(Color clampedColor) => BoxShadow(
        color: clampedColor.withOpacity(0.07),
        blurRadius: 8,
        spreadRadius: 2,
      );

  /// Like-button burst (double-tap): 70% like-red + 30% clamped color.
  static Color likeBurst(Color likeRed, Color clampedColor) =>
      Color.lerp(likeRed, clampedColor, 0.30)!;

  /// Shop card top edge: 2px hairline in the product photo's clamped
  /// dominant color at 40% opacity.
  static Border shopTopEdge(Color clampedColor) => Border(
        top: BorderSide(color: clampedColor.withOpacity(0.40), width: 2),
      );
}

/// State mixin that automatically resolves the dominant color of the
/// card's actual ImageProvider. A supplied [auroraContentColorOverride]
/// always wins; otherwise the cached/extracted color updates the card with
/// a small implicit transition. It never changes text or semantic colors.
mixin AuroraAdaptiveContentMixin<T extends StatefulWidget> on State<T> {
  ImageProvider? get auroraContentImageProvider;
  Color? get auroraContentColorOverride => null;

  Color? _auroraResolvedColor;
  ImageProvider? _auroraLastProvider;
  Color? _auroraLastOverride;
  int _auroraRequest = 0;
  bool _auroraHasResolvedProvider = false;

  Color? get auroraAdaptiveContentColor =>
      auroraContentColorOverride ?? _auroraResolvedColor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAuroraContentColor();
  }

  @override
  void didUpdateWidget(covariant T oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAuroraContentColor();
  }

  void _syncAuroraContentColor() {
    final override = auroraContentColorOverride;
    final provider = auroraContentImageProvider;

    if (override != _auroraLastOverride) {
      _auroraLastOverride = override;
      _auroraRequest++;
      if (override != null) {
        _auroraResolvedColor = override;
        _auroraLastProvider = provider;
        _auroraHasResolvedProvider = true;
        return;
      }
      _auroraResolvedColor = null;
      _auroraLastProvider = null;
      _auroraHasResolvedProvider = false;
    }

    if (override != null) return;
    if (_auroraHasResolvedProvider && provider == _auroraLastProvider) {
      return;
    }

    _auroraLastProvider = provider;
    _auroraHasResolvedProvider = true;
    final request = ++_auroraRequest;
    if (provider == null) {
      _auroraResolvedColor = null;
      return;
    }

    final configuration = createLocalImageConfiguration(context);
    AuroraContentColor.extractFromImageProvider(
      provider: provider,
      configuration: configuration,
    ).then((color) {
      if (!mounted || request != _auroraRequest ||
          auroraContentColorOverride != null) {
        return;
      }
      if (_auroraResolvedColor == color) return;
      setState(() => _auroraResolvedColor = color);
    });
  }
}

/// Runs inside compute(): decodes [bytes], samples a grid of pixels and
/// returns the average color. Any failure throws and the caller falls
/// back to [AuroraContentColor.fallback].
Future<Color> _extractInIsolate(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: 48,
    targetHeight: 48,
  );
  final frame = await codec.getNextFrame();
  final image = frame.image;
  final byteData = await image.toByteData(
    format: ui.ImageByteFormat.rawRgba,
  );
  if (byteData == null) throw StateError('Could not read pixels');
  final pixels = byteData.buffer.asUint8List();
  var r = 0, g = 0, b = 0, n = 0;
  // Sample every 4th pixel to keep the isolate pass cheap.
  for (var i = 0; i + 3 < pixels.length; i += 16) {
    final a = pixels[i + 3];
    if (a < 128) continue; // skip near-transparent pixels
    r += pixels[i];
    g += pixels[i + 1];
    b += pixels[i + 2];
    n++;
  }
  image.dispose();
  if (n == 0) throw StateError('No opaque pixels');
  return Color.fromRGBO(r ~/ n, g ~/ n, b ~/ n, 1);
}

/// Elevation & shadow tokens (spec section 6.2).
///
/// In Aurora Dark, shadows alone barely register against a near-black
/// background, so they are paired with tonal elevation (section 7).
/// In Aurora Light, shadows work as-is.
class AuroraElevation {
  AuroraElevation._();

  /// elevation0: none — hairline cards, flat surfaces.
  static const List<BoxShadow> elevation0 = [];

  /// elevation1: 0px 8px 24px rgba(0,0,0,0.28), blur 24 —
  /// Story/Video/Person floating cards (paired with Tone 2).
  static const List<BoxShadow> elevation1 = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.28),
      offset: Offset(0, 8),
      blurRadius: 24,
    ),
  ];

  /// elevation2: 0px -4px 32px rgba(0,0,0,0.35), blur 32 —
  /// bottom sheets, modals (paired with Tone 3).
  static const List<BoxShadow> elevation2 = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.35),
      offset: Offset(0, -4),
      blurRadius: 32,
    ),
  ];
}

/// Hairline card variant (spec section 6.1): applies to Shop grid, Chat
/// list, Settings rows, Sectioned List Row — dense list contexts.
/// Background = surface token (not surfaceVariant), 1px divider @ 60%
/// border, no shadow in Dark mode (tonal elevation is used instead).
class AuroraHairline {
  AuroraHairline._();

  static BoxDecoration cardDecoration({
    required Color surface,
    required Color divider,
    BorderRadiusGeometry? borderRadius,
  }) =>
      BoxDecoration(
        color: surface,
        borderRadius: borderRadius,
        border: Border.all(color: divider.withOpacity(0.60), width: 1),
      );

  /// Light-mode card border: surfaceVariant is white, so cards need a
  /// 1px #E4E7EC hairline border for contrast.
  static BoxDecoration lightCardDecoration({
    required Color divider,
    BorderRadiusGeometry? borderRadius,
  }) =>
      BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius,
        border: Border.all(color: divider, width: 1),
      );
}

/// Glassmorphism scope (spec section 6.6) — Liquid Glass, deliberately
/// limited to exactly three surfaces. No other surface in Aurora uses
/// blur — not cards, not the feed background, not buttons, not the
/// Sectioned List Row.
class AuroraGlass {
  AuroraGlass._();

  /// Bottom navigation bar: 16px blur, surface @ 70% opacity.
  static const double navBlur = 16;
  static const double navFillOpacity = 0.70;

  /// Bottom sheets / modals: 24px blur, surface @ 75% opacity, layered
  /// with elevation2's shadow and Tone 3 tint in Dark mode.
  static const double sheetBlur = 24;
  static const double sheetFillOpacity = 0.75;

  /// Small pills (Story name pill, Gallery counter pill): 6px blur,
  /// rgba(background, 0.55).
  static const double pillBlur = 6;
  static const double pillFillOpacity = 0.55;
}

/// Tonal elevation + state layers (spec section 7).
class AuroraEffects {
  AuroraEffects._();

  /// Tonal elevation levels (Aurora Dark only).
  static const double tone1 = 0.03; // pressed hairline rows
  static const double tone2 = 0.05; // Story/Video/Person floating cards
  static const double tone3 = 0.08; // bottom sheets and modals

  /// Returns [base] lifted to [tone] (0.03 / 0.05 / 0.08) via
  /// [AuroraColors.surfaceTone].
  static Color tone(Color base, double tone) =>
      AuroraColors.surfaceTone(base, tone);

  /// Pressed state overlay: 8% onSurface or onPrimary.
  static Color pressedOverlay(Color onColor) =>
      onColor.withOpacity(AuroraColors.pressedOverlay);

  /// Hover state overlay (future web/desktop): 4%.
  static Color hoverOverlay(Color onColor) =>
      onColor.withOpacity(AuroraColors.hoverOverlay);

  /// Focused state: 10% primary ring layered over the existing 1.5px
  /// border, not a replacement for it.
  static BoxDecoration focusedRingDecoration({
    required Color primary,
    required BorderRadiusGeometry borderRadius,
  }) =>
      BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(
          color: primary.withOpacity(AuroraColors.focusedRing),
          width: 4,
        ),
      );

  /// Input borders (spec section 15.5).
  static InputBorder inputBorder(Color divider) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: divider, width: 1.5),
      );

  static InputBorder inputFocusedBorder(Color primary) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary, width: 1.5),
      );

  static InputBorder inputErrorBorder(Color error) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: error, width: 1.5),
      );
}

/// Skeleton / shimmer loading state (spec section 15.3).
///
/// Base color surfaceVariant, 45-degree highlight sweep
/// opacity 0.05 -> 0.15 -> 0.05, 1200ms linear, infinite.
/// Shape matches the exact radius of the real component.
class AuroraSkeleton extends StatefulWidget {
  const AuroraSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  final double width;
  final double height;
  final BorderRadiusGeometry borderRadius;

  @override
  State<AuroraSkeleton> createState() => _AuroraSkeletonState();
}

class _AuroraSkeletonState extends State<AuroraSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncShimmer();
  }

  void _syncShimmer() {
    if (MediaQuery.of(context).disableAnimations) {
      if (_controller.isAnimating) _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surfaceVariant =
        Theme.of(context).colorScheme.surfaceContainerHighest;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: surfaceVariant,
            borderRadius: widget.borderRadius,
            gradient: LinearGradient(
              begin: Alignment(-1.0 + _controller.value * 2, -1),
              end: Alignment(1.0 + _controller.value * 2, 1),
              colors: [
                Colors.white.withOpacity(0.05),
                Colors.white.withOpacity(0.15),
                Colors.white.withOpacity(0.05),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

/// Haptic feedback map (spec section 15.4) with cross-platform fallback:
/// use light/medium/heavy impact if the platform exposes it, otherwise
/// fail silently — never substitute a sound or visual shake.
class AuroraHaptics {
  AuroraHaptics._();

  /// Tab switch / bottom nav select: selection click (lightest).
  static void selection() {
    try {
      // ignore: deprecated_member_use
      HapticFeedback.selectionClick();
    } catch (_) {}
  }

  /// Toggle a setting, like a comment: light impact.
  static void light() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  /// Add to cart, confirm, send a message: medium impact.
  static void medium() {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  /// Match found, purchase success, milestone: heavy impact.
  static void heavy() {
    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
  }
}
