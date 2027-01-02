import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../services/cart_service.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/cart_controls.dart';
import '../widgets/flash_deal_widgets.dart';
import '../widgets/price_tag.dart';
import '../widgets/product_art.dart';
import '../widgets/rating_stars.dart';
import '../widgets/reviews_widgets.dart';
import '../widgets/shop_feedback.dart';
import '../widgets/shop_shimmer.dart';
import '../widgets/variant_sheet.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';

/// تفاصيل المنتج: معرض فن المنتج، سعر/خصم/عدّاد خاطف، خيارات،
/// شحن وثقة، وصف ومواصفات، تقييمات كاملة، ومشابهات — وشريط شراء
/// ثابت: مفضلة + إضافة + "اشترِ الآن".
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.product,
  });

  final String productId;
  final Product? product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late ShopServices _s;
  Product? _product;
  bool _loading = true;
  String? _error;
  int _gen = 0;
  bool _started = false;
  bool _descExpanded = false;
  int _galleryIndex = 0;
  final _galleryCtrl = PageController();
  final _reviewsKey = GlobalKey();
  late Future<List<Product>> _relatedFuture;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _s = ShopScope.of(context);
    if (!_started) {
      _started = true;
      _load();
      _relatedFuture = _s.shop.related(widget.productId);
    }
  }

  @override
  void dispose() {
    _gen++;
    _galleryCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final gen = ++_gen;
    setState(() {
      _loading = _product == null;
      _error = null;
    });
    try {
      final fresh = await _s.shop.product(widget.productId);
      if (!mounted || gen != _gen) return;
      setState(() {
        _product = fresh ?? _product;
        _error = fresh == null ? 'هذا المنتج لم يعد متوفرًا.' : null;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || gen != _gen) return;
      setState(() {
        _loading = false;
        _error = 'تعذر تحميل المنتج. أعد المحاولة.';
      });
    }
  }

  void _toastResult(AddResult result) {
    switch (result) {
      case AddResult.added:
      case AddResult.merged:
        ShopToast.show(context, 'أضيفت إلى السلة',
            tone: ShopToastTone.success,
            actionLabel: 'عرض السلة',
            onAction: () => Navigator.push(
                context, ShopMotion.route(const CartScreen())));
      case AddResult.cappedAtStock:
        ShopToast.show(context, 'أضفنا الحد المتاح من المخزون فقط',
            tone: ShopToastTone.warning);
      case AddResult.outOfStock:
        ShopToast.show(context, 'نفدت الكمية من هذا المنتج',
            tone: ShopToastTone.danger);
    }
  }

  Future<void> _openSheet({bool buyNow = false}) async {
    final product = _product;
    if (product == null) return;
    final result = await VariantSheet.show(
      context,
      product: product,
      cart: _s.cart,
      buyNow: buyNow,
    );
    if (!mounted || result == null) return;
    if (buyNow) {
      if (result != AddResult.outOfStock) {
        Navigator.push(context, ShopMotion.route(const CheckoutScreen()));
      } else {
        _toastResult(result);
      }
    } else {
      _toastResult(result);
    }
  }

  void _addDirect() {
    final product = _product!;
    if (product.variantGroups.isNotEmpty) {
      _openSheet();
      return;
    }
    _toastResult(_s.cart.add(product));
  }

  void _buyNow() {
    final product = _product!;
    if (product.outOfStock) return;
    if (product.variantGroups.isNotEmpty) {
      _openSheet(buyNow: true);
      return;
    }
    _s.cart.setAllSelected(false);
    final result = _s.cart.add(product);
    if (result != AddResult.outOfStock && mounted) {
      Navigator.push(context, ShopMotion.route(const CheckoutScreen()));
    }
  }

  void _scrollToReviews() {
    final ctx = _reviewsKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: ShopMotion.slow,
          curve: ShopMotion.emphasized,
          alignment: 0.08);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;

    if (_product == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'رجوع',
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: _loading
            ? ShopShimmer(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    SkeletonBox(
                        height: MediaQuery.sizeOf(context).width - 32,
                        radius: 20),
                    const SizedBox(height: 16),
                    const SkeletonBox(width: 140, height: 26),
                    const SizedBox(height: 12),
                    const SkeletonBox(height: 16),
                    const SizedBox(height: 8),
                    const FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 0.6,
                      child: SkeletonBox(height: 16),
                    ),
                  ],
                ),
              )
            : ShopErrorState(
                message: _error ?? 'حدث خطأ غير متوقع', onRetry: _load),
      );
    }

    final product = _product!;
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final galleryH = width.clamp(280.0, 440.0);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final flashActive = product.isFlashDeal &&
        product.flashEndsAt != null &&
        product.flashEndsAt!.isAfter(DateTime.now());

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: galleryH,
            backgroundColor: p.surface,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: Material(
                color: p.surface.withOpacity(0.92),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'رجوع',
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back_rounded, size: 22),
                ),
              ),
            ),
            actions: [
              CartActionButton(
                cart: _s.cart,
                onTap: () => Navigator.push(
                    context, ShopMotion.route(const CartScreen())),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Semantics(
                label:
                    'معرض المنتج: صورة ${_galleryIndex + 1} من ${product.galleryCount}',
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: PageView.builder(
                        controller: _galleryCtrl,
                        itemCount: product.galleryCount,
                        onPageChanged: (i) =>
                            setState(() => _galleryIndex = i),
                        itemBuilder: (_, i) =>
                            ProductArt(product: product, index: i),
                      ),
                    ),
                    if (product.hasDiscount)
                      PositionedDirectional(
                        bottom: 14,
                        start: 16,
                        child: DiscountChip(
                          percent: product.discountPercent,
                          solid: true,
                          flash: product.isFlashDeal,
                        ),
                      ),
                    PositionedDirectional(
                      bottom: 14,
                      end: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.scrim.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${_galleryIndex + 1}/${product.galleryCount}',
                          style: text.labelSmall!.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0;
                              i < product.galleryCount;
                              i++) ...[
                            if (i > 0) const SizedBox(width: 5),
                            AnimatedContainer(
                              duration: ShopMotion.d(
                                  context, ShopMotion.fast),
                              width: i == _galleryIndex ? 16 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: i == _galleryIndex
                                    ? p.brand
                                    : p.ink.withOpacity(0.25),
                                borderRadius:
                                    BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: PriceTag(
                          price: product.price,
                          compareAt: product.compareAtPrice,
                          size: PriceSize.lg,
                        ),
                      ),
                      if (product.lowStock)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: p.warningSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.local_fire_department_rounded,
                                  size: 14, color: p.warning),
                              const SizedBox(width: 4),
                              Text('بقي ${product.stock} فقط',
                                  style: text.labelSmall!.copyWith(
                                      color: p.warning,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (flashActive) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.bolt_rounded, size: 20, color: p.deal),
                        const SizedBox(width: 4),
                        Text('عرض خاطف',
                            style: text.labelMedium!.copyWith(
                                color: p.deal,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(width: 10),
                        FlashCountdown(
                          endsAt: product.flashEndsAt!,
                          compact: false,
                          onExpired: _load,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(product.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleLarge!
                          .copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _scrollToReviews,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          child: Row(
                            children: [
                              RatingStars(
                                  rating: product.rating, size: 15),
                              const SizedBox(width: 6),
                              Text(product.rating.toStringAsFixed(1),
                                  style: text.labelMedium!.copyWith(
                                      color: p.ink,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(width: 4),
                              Text(
                                '(${ShopFormat.compact(product.reviewCount)} تقييم)',
                                style: text.labelSmall!.copyWith(
                                  decoration:
                                      TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.sell_outlined,
                          size: 14, color: p.inkTertiary),
                      const SizedBox(width: 4),
                      Text(
                          'بيع ${ShopFormat.compact(product.soldCount)}',
                          style: text.labelSmall),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.trustSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.storefront_rounded,
                            size: 14, color: p.trust),
                        const SizedBox(width: 5),
                        Text('ماركة ${product.brand}',
                            style: text.labelSmall!.copyWith(
                                color: p.trust,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (product.variantGroups.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _openSheet(),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.outline),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.tune_rounded, size: 20, color: p.brand),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text('الخيارات',
                                  style: text.labelSmall),
                              const SizedBox(height: 2),
                              Text(
                                product.variantGroups
                                    .map((g) =>
                                        '${g.name}: ${g.options.first.label}')
                                    .join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleSmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          rtl
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          color: p.inkTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _TrustChip(
                    icon: Icons.local_shipping_rounded,
                    label: product.freeShipping
                        ? 'شحن مجاني'
                        : 'شحن ${ShopFormat.price(ShopConstants.flatShipping)}',
                    color: p.successDeep,
                    soft: p.successSoft,
                  ),
                  _TrustChip(
                    icon: Icons.payments_rounded,
                    label: product.codAvailable
                        ? 'دفع عند الاستلام'
                        : 'الدفع عند الاستلام غير متاح',
                    color: product.codAvailable
                        ? p.trust
                        : p.inkTertiary,
                    soft: product.codAvailable
                        ? p.trustSoft
                        : p.surfaceAlt,
                  ),
                  _TrustChip(
                    icon: Icons.schedule_rounded,
                    label: 'يُشحن خلال ${product.shipsInDays} أيام',
                    color: p.info,
                    soft: p.infoSoft,
                  ),
                  _TrustChip(
                    icon: Icons.assignment_return_rounded,
                    label: 'إرجاع مجاني خلال 15 يومًا',
                    color: p.inkSecondary,
                    soft: p.surfaceAlt,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ShopSectionHeader('الوصف',
                      icon: Icons.description_outlined),
                  Text(
                    product.description,
                    maxLines: _descExpanded ? null : 4,
                    overflow: _descExpanded
                        ? TextOverflow.clip
                        : TextOverflow.ellipsis,
                    style: text.bodyMedium!.copyWith(height: 1.7),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: () => setState(
                          () => _descExpanded = !_descExpanded),
                      child: Text(
                          _descExpanded ? 'عرض أقل' : 'قراءة المزيد'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (product.specs.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      for (final e in product.specs.entries)
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(e.key,
                                    style: text.bodySmall),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  e.value,
                                  textAlign: TextAlign.end,
                                  style: text.bodyMedium!.copyWith(
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            key: _reviewsKey,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: ReviewsSection(
                productId: widget.productId,
                service: _s.shop,
                onProductChanged: () => setState(() {
                  _product =
                      _s.shop.byIdSync(widget.productId) ?? _product;
                }),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: _RelatedRail(
                future: _relatedFuture,
                onOpen: (related) => Navigator.pushReplacement(
                  context,
                  ShopMotion.route(ProductDetailScreen(
                      product: related, productId: related.id)),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
      bottomNavigationBar: _bottomBar(p, product),
    );
  }

  Widget _bottomBar(ShopPalette p, Product product) {
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              ListenableBuilder(
                listenable: _s.shop,
                builder: (context, _) {
                  final saved = _s.shop.isWishlisted(product.id);
                  return Semantics(
                    button: true,
                    toggled: saved,
                    label: saved
                        ? 'إزالة من المفضلة'
                        : 'إضافة إلى المفضلة',
                    child: ExcludeSemantics(
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          ShopHaptics.threshold();
                          _s.shop.toggleWishlist(product.id);
                        },
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: ShopMotion.d(
                                  context, ShopMotion.micro),
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                      scale: animation, child: child),
                              child: Icon(
                                saved
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                key: ValueKey(saved),
                                size: 24,
                                color:
                                    saved ? p.deal : p.inkSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 6),
              AddToCartButton(
                product: product,
                cart: _s.cart,
                compact: true,
                onNeedVariant: (_) => _openSheet(),
                onResult: _toastResult,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ShopBusyButton(
                  label: 'اشترِ الآن',
                  icon: Icons.bolt_rounded,
                  onPressed: product.outOfStock ? null : _buyNow,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustChip extends StatelessWidget {
  const _TrustChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.soft,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _RelatedRail extends StatelessWidget {
  const _RelatedRail({required this.future, required this.onOpen});

  final Future<List<Product>> future;
  final void Function(Product) onOpen;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return FutureBuilder<List<Product>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SizedBox(
            height: 220,
            child: ShopShimmer(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 4,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: 12),
                itemBuilder: (_, __) =>
                    const SkeletonBox(width: 150, height: 200, radius: 16),
              ),
            ),
          );
        }
        final items = snapshot.data ?? const <Product>[];
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: ShopSectionHeader('منتجات مشابهة',
                  icon: Icons.auto_awesome_rounded),
            ),
            SizedBox(
              height: 150 + 12 + scaler.scale(96),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: 12),
                itemBuilder: (_, i) => FlashDealCard(
                  product: items[i],
                  onTap: () => onOpen(items[i]),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
