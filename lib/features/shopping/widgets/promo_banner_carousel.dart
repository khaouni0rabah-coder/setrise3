import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/catalog_models.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';

/// كاروسيل عروض: تقدم تلقائي مؤقّت (يتوقف عند اللمس، عند خلفية التطبيق،
/// وتحت تقليل الحركة)، نسخ كوبون حقيقي إلى الحافظة بحالة "تم النسخ"،
/// ومؤشرات نقاط متحركة. النص يجلس على لون التدرج الداكن (جهة البداية)
/// لضمان التباين في RTL/LTR.
class PromoBannerCarousel extends StatefulWidget {
  const PromoBannerCarousel({
    super.key,
    required this.banners,
    this.onTap,
    this.height = 156,
    this.autoPlay = true,
  });

  final List<PromoBanner> banners;
  final void Function(PromoBanner banner)? onTap;
  final double height;
  final bool autoPlay;

  @override
  State<PromoBannerCarousel> createState() => _PromoBannerCarouselState();
}

class _PromoBannerCarouselState extends State<PromoBannerCarousel>
    with WidgetsBindingObserver {
  late final PageController _controller =
      PageController(viewportFraction: 0.92);
  int _index = 0;
  Timer? _auto;
  Timer? _resume;
  Timer? _copyReset;
  String? _copiedId;
  bool _reduced = false;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = ShopMotion.reduced(context);
    _startAuto();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (_active) {
      _startAuto();
    } else {
      _auto?.cancel();
    }
  }

  void _startAuto() {
    _auto?.cancel();
    if (!widget.autoPlay ||
        _reduced ||
        !_active ||
        widget.banners.length < 2) {
      return;
    }
    _auto = Timer.periodic(const Duration(milliseconds: 4500), (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_index + 1) % widget.banners.length;
      _controller.animateToPage(
        next,
        duration: ShopMotion.slow,
        curve: ShopMotion.emphasized,
      );
    });
  }

  void _pause() {
    _auto?.cancel();
    _resume?.cancel();
  }

  void _scheduleResume() {
    _resume?.cancel();
    _resume = Timer(const Duration(milliseconds: 2200), _startAuto);
  }

  Future<void> _copy(PromoBanner banner) async {
    if (banner.code == null) return;
    await Clipboard.setData(ClipboardData(text: banner.code!));
    if (!mounted) return;
    ShopHaptics.confirm();
    setState(() => _copiedId = banner.id);
    _copyReset?.cancel();
    _copyReset = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _copiedId = null);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _auto?.cancel();
    _resume?.cancel();
    _copyReset?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    final p = context.shop;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: Listener(
            onPointerDown: (_) => _pause(),
            onPointerUp: (_) => _scheduleResume(),
            onPointerCancel: (_) => _scheduleResume(),
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.banners.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => _BannerCard(
                banner: widget.banners[i],
                copied: _copiedId == widget.banners[i].id,
                onCopy: () => _copy(widget.banners[i]),
                onTap: () => widget.onTap?.call(widget.banners[i]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.banners.length; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              AnimatedContainer(
                duration: ShopMotion.d(context, ShopMotion.fast),
                curve: ShopMotion.enter,
                width: i == _index ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _index
                      ? p.brand
                      : p.inkTertiary.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.banner,
    required this.copied,
    required this.onCopy,
    required this.onTap,
  });

  final PromoBanner banner;
  final bool copied;
  final VoidCallback onCopy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final gradient = switch (banner.kind) {
      BannerKind.deal => p.dealGradient,
      BannerKind.coupon => p.couponGradient,
      BannerKind.cod => p.trustGradient,
    };

    final String pillLabel;
    final IconData pillIcon;
    if (banner.kind == BannerKind.coupon && banner.code != null) {
      pillLabel = copied ? 'تم النسخ ✓' : 'انسخ الكود: ${banner.code}';
      pillIcon = copied ? Icons.check_rounded : Icons.copy_rounded;
    } else if (banner.kind == BannerKind.deal) {
      pillLabel = 'تسوّق الآن';
      pillIcon =
          rtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded;
    } else {
      pillLabel = 'كيف يعمل؟';
      pillIcon = Icons.help_outline_rounded;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Material(
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(gradient: gradient),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                PositionedDirectional(
                  top: -30,
                  end: -20,
                  child: _circle(110, Colors.white.withOpacity(0.07)),
                ),
                PositionedDirectional(
                  bottom: -40,
                  start: 30,
                  child: _circle(120, Colors.white.withOpacity(0.05)),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              banner.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium!.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Expanded(
                              child: Text(
                                banner.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall!.copyWith(
                                  color: Colors.white.withOpacity(0.92),
                                  height: 1.4,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Semantics(
                              button: true,
                              label: pillLabel,
                              child: ExcludeSemantics(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: banner.kind == BannerKind.coupon
                                      ? onCopy
                                      : onTap,
                                  child: AnimatedContainer(
                                    duration: ShopMotion.d(
                                        context, ShopMotion.fast),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: copied
                                          ? Colors.white
                                          : Colors.white.withOpacity(0.18),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(pillIcon,
                                            size: 14,
                                            color: copied
                                                ? p.successDeep
                                                : Colors.white),
                                        const SizedBox(width: 6),
                                        Text(
                                          pillLabel,
                                          style:
                                              text.labelSmall!.copyWith(
                                            color: copied
                                                ? p.successDeep
                                                : Colors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(banner.icon, size: 32, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
