import 'dart:async';

import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import 'product_art.dart';

/// عدّاد تنازلي حقيقي مشتق من flashEndsAt للمنتج — يعلن الانتهاء مرة
/// واحدة فقط، ويوقف مؤقته عند الانتهاء أو الإغلاق. لا ندّعي ندرة
/// مُختلقة: نعرض المخزون الفعلي المتبقي كما هو في الخدمة.
class FlashCountdown extends StatefulWidget {
  const FlashCountdown({
    super.key,
    required this.endsAt,
    this.compact = true,
    this.onExpired,
  });

  final DateTime endsAt;
  final bool compact;
  final VoidCallback? onExpired;

  @override
  State<FlashCountdown> createState() => _FlashCountdownState();
}

class _FlashCountdownState extends State<FlashCountdown> {
  Timer? _timer;
  Duration _remaining = Duration.zero;
  bool _notified = false;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(FlashCountdown old) {
    super.didUpdateWidget(old);
    if (old.endsAt != widget.endsAt) {
      _notified = false;
      _sync();
    }
  }

  void _sync() {
    _timer?.cancel();
    _remaining = widget.endsAt.difference(DateTime.now());
    if (_remaining <= Duration.zero) {
      _expire();
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final r = widget.endsAt.difference(DateTime.now());
    if (r <= Duration.zero) {
      setState(() => _remaining = Duration.zero);
      _expire();
    } else {
      setState(() => _remaining = r);
    }
  }

  void _expire() {
    _timer?.cancel();
    if (!_notified) {
      _notified = true;
      widget.onExpired?.call();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formatted {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = _remaining.inHours;
    final m = _remaining.inMinutes % 60;
    final s = _remaining.inSeconds % 60;
    return '${two(h)}:${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final expired = _remaining <= Duration.zero;

    if (expired) {
      return Text(
        'انتهى العرض',
        style: text.labelSmall!
            .copyWith(color: p.inkTertiary, fontWeight: FontWeight.w700),
      );
    }

    if (widget.compact) {
      return Semantics(
        label: 'ينتهي العرض خلال $_formatted',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: p.dealSoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_rounded, size: 13, color: p.deal),
              const SizedBox(width: 3),
              Text(
                _formatted,
                style: text.labelSmall!.copyWith(
                  color: p.deal,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget cell(String value) => Container(
          width: 32,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.ink,
            borderRadius: BorderRadius.circular(7),
          ),
          child: AnimatedSwitcher(
            duration: ShopMotion.d(context, ShopMotion.micro),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              value,
              key: ValueKey(value),
              style: text.labelSmall!.copyWith(
                color: p.canvas,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        );

    final parts = _formatted.split(':');
    return Semantics(
      label: 'ينتهي العرض خلال $_formatted',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          cell(parts[0]),
          _colon(p),
          cell(parts[1]),
          _colon(p),
          cell(parts[2]),
        ],
      ),
    );
  }

  Widget _colon(ShopPalette p) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Text(':',
            style: TextStyle(
                color: p.inkTertiary, fontWeight: FontWeight.w800)),
      );
}

/// بطاقة عرض خاطف للشريط الأفقي.
/// كتلة النص مضغوطة عمدًا (3 صفوف ≤ 96px عند مقياس 1.0) لتطابق
/// ارتفاع الشريط في الرئيسية وشاشة التفاصيل — السعر الحالي والمقارنة
/// في صف واحد، والعدّاد والمخزون في صف واحد. لا تجاوز تخطيط.
class FlashDealCard extends StatelessWidget {
  const FlashDealCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onExpired,
    this.width = 150,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onExpired;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final was = product.compareAtPrice;

    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  SizedBox(
                    width: width,
                    height: width,
                    child: ProductArt(product: product, radius: 16),
                  ),
                  if (product.hasDiscount)
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.deal,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (product.isFlashDeal) ...[
                              const Icon(Icons.bolt_rounded,
                                  size: 11, color: Colors.white),
                              const SizedBox(width: 1),
                            ],
                            Text(
                              product.discountLabel,
                              style: text.labelSmall!.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall!.copyWith(color: p.ink),
              ),
              const SizedBox(height: 4),
              // صف السعر: الحالي + المقارنة مشطوبة جنبًا لجنب — سطر واحد.
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      ShopFormat.price(product.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall!.copyWith(
                        color: p.priceColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (was != null && was > product.price) ...[
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        ShopFormat.price(was),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelSmall!.copyWith(
                          color: p.inkTertiary,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: p.inkTertiary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              // صف الحالة: عدّاد (إن وجد) + مخزون/مبيعات — سطر واحد.
              Row(
                children: [
                  if (product.flashEndsAt != null)
                    FlashCountdown(
                      endsAt: product.flashEndsAt!,
                      onExpired: onExpired,
                    ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      product.lowStock
                          ? 'بقي ${product.stock}'
                          : 'بيع ${ShopFormat.compact(product.soldCount)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall!.copyWith(
                        color: product.lowStock ? p.warning : p.inkTertiary,
                        fontWeight: product.lowStock
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// شريط العروض الخاطفة للرئيسية: ترويسة + عدّاد أقرب انتهاء + قائمة أفقية.
class FlashDealsRail extends StatelessWidget {
  const FlashDealsRail({
    super.key,
    required this.products,
    required this.onProductTap,
    this.onSeeAll,
    this.onDealExpired,
  });

  final List<Product> products;
  final void Function(Product product) onProductTap;
  final VoidCallback? onSeeAll;
  final VoidCallback? onDealExpired;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    DateTime? soonest;
    for (final product in products) {
      final end = product.flashEndsAt;
      if (end == null) continue;
      if (soonest == null || end.isBefore(soonest)) soonest = end;
    }

    // منطقة النص تتوسع مع تكبير الخط — والبطاقة مضغوطة لتناسبها.
    final textZone = MediaQuery.textScalerOf(context).scale(96);
    final railHeight = 150 + 12 + textZone;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
          child: Row(
            children: [
              Icon(Icons.bolt_rounded, color: p.deal, size: 22),
              const SizedBox(width: 4),
              Text(
                'عروض خاطفة',
                style: text.titleSmall!.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 10),
              if (soonest != null) FlashCountdown(endsAt: soonest),
              const Spacer(),
              if (onSeeAll != null)
                TextButton(
                  onPressed: onSeeAll,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('الكل'),
                      Icon(
                        rtl
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        size: 18,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: railHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => FlashDealCard(
              product: products[i],
              onTap: () => onProductTap(products[i]),
              onExpired: onDealExpired,
            ),
          ),
        ),
      ],
    );
  }
}
