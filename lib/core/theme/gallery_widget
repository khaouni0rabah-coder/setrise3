/// Aurora UI v4.0 — Gallery Component (spec section 10).
///
/// A single reusable multi-image carousel, used in three places: feed
/// posts with multiple photos, shop product photos (detail view), and
/// chat image attachments — defined once to avoid three divergent
/// implementations.
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'app_effects.dart';
import 'app_motion.dart';
import 'app_physics.dart';
import 'app_radius.dart';
import 'app_text_styles.dart';

/// Where the gallery is used — drives the small contextual differences
/// (spec section 10.3).
enum AuroraGalleryContext {
  /// Feed post — the base spec.
  feed,

  /// Shop product photos (detail view): adds a thumbnail strip below.
  shop,

  /// Chat image attachments: max-height capped at 240px, counter-pill
  /// indicator regardless of image count.
  chat,
}

/// Aurora Gallery: horizontal drag with BouncingScrollPhysics + spring
/// settle (same scroll-physics family as the rest of Aurora), not a plain
/// PageView.
///
/// - Dots: 6px per dot, 6px gap, active full opacity (white on image),
///   inactive 40%.
/// - Beyond 6 images: a "2 / 9" counter pill (overline style, same
///   treatment as the Story name pill) in the top-right corner instead
///   of individual dots.
/// - Aspect ratio locks to the first image's aspect ratio; subsequent
///   images are center-cropped to match.
/// - Image failure: same broken-image treatment as the error states,
///   but never blocks swiping past it.
/// - Zoom: double-tap or pinch to zoom on the current image only;
///   resets when swiping to the next image.
class AuroraGallery extends StatefulWidget {
  const AuroraGallery({
    super.key,
    required this.images,
    this.context = AuroraGalleryContext.feed,
    this.aspectRatio,
    this.maxHeight,
    this.onPageChanged,
    this.showIndicator = true,
    this.controller,
    this.physics,
  });

  /// Image providers, in order. At least one.
  final List<ImageProvider> images;

  final AuroraGalleryContext context;

  /// Locks the gallery to this aspect ratio. When null, the first
  /// image's aspect ratio is used.
  final double? aspectRatio;

  /// Maximum height (chat attachments cap at 240px).
  final double? maxHeight;
  final ValueChanged<int>? onPageChanged;
  final bool showIndicator;

  /// External page controller (e.g. the Person Card drives photo
  /// browsing by tap zones so the horizontal drag stays the card
  /// swipe). When null, the gallery owns its own controller.
  final PageController? controller;

  /// Scroll physics override. Defaults to
  /// [AuroraBouncingScrollPhysics]. The Person Card passes
  /// [NeverScrollableScrollPhysics] so the card swipe owns the
  /// horizontal drag and photos flip by tap instead.
  final ScrollPhysics? physics;

  @override
  State<AuroraGallery> createState() => _AuroraGalleryState();
}

class _AuroraGalleryState extends State<AuroraGallery> {
  late final PageController _controller;
  bool _ownsController = true;
  int _index = 0;
  double? _firstImageAspectRatio;
  ImageStream? _firstImageStream;
  ImageStreamListener? _firstImageListener;
  final TransformationController _zoomController = TransformationController();

  double get _maxHeight {
    if (widget.maxHeight != null) return widget.maxHeight!;
    if (widget.context == AuroraGalleryContext.chat) return 240;
    return double.infinity;
  }

  bool get _useCounterPill =>
      widget.context == AuroraGalleryContext.chat || widget.images.length > 6;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? PageController();
    _listenToFirstImage();
  }

  @override
  void didUpdateWidget(covariant AuroraGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images.isEmpty ||
        widget.images.isEmpty ||
        oldWidget.images.first != widget.images.first) {
      _removeFirstImageListener();
      _firstImageAspectRatio = null;
      _listenToFirstImage();
    }
  }

  void _listenToFirstImage() {
    if (widget.images.isEmpty || widget.aspectRatio != null) return;
    final stream = widget.images.first.resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener((info, synchronousCall) {
      final image = info.image;
      if (image.height == 0) return;
      final ratio = image.width / image.height;
      if (mounted && _firstImageAspectRatio != ratio) {
        setState(() => _firstImageAspectRatio = ratio);
      }
    });
    _firstImageStream = stream;
    _firstImageListener = listener;
    stream.addListener(listener);
  }

  void _removeFirstImageListener() {
    final stream = _firstImageStream;
    final listener = _firstImageListener;
    if (stream != null && listener != null) {
      stream.removeListener(listener);
    }
    _firstImageStream = null;
    _firstImageListener = null;
  }

  void _toggleDoubleTapZoom(Size size) {
    if (_zoomController.value.getMaxScaleOnAxis() > 1.01) {
      _zoomController.value = Matrix4.identity();
      return;
    }
    const scale = 2.0;
    _zoomController.value = Matrix4.identity()
      ..translateByDouble(
        size.width * (1 - scale) / 2,
        size.height * (1 - scale) / 2,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  void dispose() {
    _removeFirstImageListener();
    if (_ownsController) _controller.dispose();
    _zoomController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    // Zoom resets when swiping to the next image.
    _zoomController.value = Matrix4.identity();
    setState(() => _index = index);
    widget.onPageChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final gallery = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: _maxHeight),
      child: AspectRatio(
        aspectRatio: widget.aspectRatio ?? _firstImageAspectRatio ?? 1,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _controller,
                physics: widget.physics ?? const AuroraBouncingScrollPhysics(),
                onPageChanged: _onPageChanged,
                itemCount: widget.images.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onDoubleTap: () => _toggleDoubleTapZoom(
                      Size(constraints.maxWidth, constraints.maxHeight),
                    ),
                    child: InteractiveViewer(
                      transformationController: index == _index
                          ? _zoomController
                          : null,
                      minScale: 1,
                      maxScale: 4,
                      panEnabled: index == _index,
                      scaleEnabled: index == _index,
                      child: Image(
                        image: widget.images[index],
                        fit: BoxFit.cover,
                        // Image placeholder -> loaded crossfade: 200ms linear.
                        frameBuilder:
                            (context, child, frame, wasSynchronouslyLoaded) {
                              if (wasSynchronouslyLoaded) return child;
                              return AnimatedOpacity(
                                opacity: frame == null ? 0 : 1,
                                duration: AuroraMotion.imageCrossfade,
                                curve: Curves.linear,
                                child: child,
                              );
                            },
                        errorBuilder: (context, error, stackTrace) =>
                            _brokenImage(context),
                      ),
                    ),
                  );
                },
              ),
              if (widget.showIndicator && widget.images.length > 1)
                _useCounterPill
                    ? Positioned(
                        top: 8,
                        right: 8,
                        child: _CounterPill(
                          current: _index + 1,
                          total: widget.images.length,
                        ),
                      )
                    : Positioned(
                        left: 0,
                        right: 0,
                        bottom: 8,
                        child: _DotRow(
                          count: widget.images.length,
                          current: _index,
                        ),
                      ),
            ],
          ),
        ),
      ),
    );

    if (widget.context != AuroraGalleryContext.shop) return gallery;

    // Shop detail: thumbnail strip below the main gallery
    // (44px thumbnails, 8px gap, current highlighted with a 2px
    // primary border).
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        gallery,
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.images.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final selected = index == _index;
              return GestureDetector(
                onTap: () => _controller.animateToPage(
                  index,
                  duration: AuroraMotion.standard,
                  curve: AuroraMotion.standardCurve,
                ),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: selected
                        ? Border.all(color: primary, width: 2)
                        : null,
                    image: DecorationImage(
                      image: widget.images[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Image failure inside a gallery: same broken-image treatment as the
  /// error states (spec section 17), but never blocks swiping past it.
  Widget _brokenImage(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: 32,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DotRow extends StatelessWidget {
  const _DotRow({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        return Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(i == current ? 1.0 : 0.40),
          ),
        );
      }),
    );
  }
}

class _CounterPill extends StatelessWidget {
  const _CounterPill({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AuroraRadius.radiusPill),
      child: BackdropFilter(
        // Small pills: 6px blur, rgba(background, 0.55).
        filter: ui.ImageFilter.blur(
          sigmaX: AuroraGlass.pillBlur,
          sigmaY: AuroraGlass.pillBlur,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.surface.withOpacity(AuroraGlass.pillFillOpacity),
            borderRadius: BorderRadius.circular(AuroraRadius.radiusPill),
          ),
          child: Text(
            '$current / $total',
            style: AuroraTextStyles.overline.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
