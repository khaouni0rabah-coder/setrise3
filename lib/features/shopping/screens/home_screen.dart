import 'package:flutter/material.dart';

import '../controllers/shop_controller.dart';
import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../services/cart_service.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/cart_controls.dart';
import '../widgets/category_rail.dart';
import '../widgets/flash_deal_widgets.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_banner_carousel.dart';
import '../widgets/shop_feedback.dart';
import '../widgets/shop_search_bar.dart';
import '../widgets/variant_sheet.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

/// الرئيسية: بحث حي باقتراحات، فئات، بانرات، عروض خاطفة، فرز/فلاتر،
/// وشبكة منتجات كسولة بترقيم لانهائي محروس + سحب للتحديث.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenCart, this.reselectSignal});

  final VoidCallback? onOpenCart;
  final Listenable? reselectSignal;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ShopServices _s;
  late final ShopController _controller;
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();
  final _gridAnchorKey = GlobalKey();
  bool _started = false;

  @override
  void initState() {
    super.initState();
    widget.reselectSignal?.addListener(_onReselect);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _s = ShopScope.of(context);
    if (!_started) {
      _started = true;
      _controller = ShopController(_s.shop);
    }
  }

  @override
  void dispose() {
    widget.reselectSignal?.removeListener(_onReselect);
    _controller.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onReselect() {
    if (_scroll.hasClients) {
      _scroll.animateTo(0,
          duration: ShopMotion.standard, curve: ShopMotion.enter);
    }
  }

  void _openProduct(Product product) {
    Navigator.push(
      context,
      ShopMotion.route(
          ProductDetailScreen(product: product, productId: product.id)),
    );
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

  Future<void> _needVariant(Product product) async {
    final result = await VariantSheet.show(context,
        product: product, cart: _s.cart);
    if (result != null && mounted) _toastResult(result);
  }

  void _scrollToGrid() {
    final ctx = _gridAnchorKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: ShopMotion.slow,
          curve: ShopMotion.emphasized,
          alignment: 0.1);
    }
  }

  void _bannerTap(PromoBanner banner) {
    switch (banner.kind) {
      case BannerKind.deal:
        _controller.setFilters(
            _controller.filters.copyWith(dealsOnly: true));
        _scrollToGrid();
      case BannerKind.coupon:
        if (banner.code == null) return;
        final res = _s.cart.applyCoupon(banner.code!);
        _couponToast(res, banner.code!);
      case BannerKind.cod:
        ShopSheet.show(context, child: const _CodInfoSheet());
    }
  }

  void _couponToast(CouponResult res, String code) {
    switch (res) {
      case CouponResult.applied:
        ShopToast.show(context, 'تم تطبيق الكوبون $code على سلتك',
            tone: ShopToastTone.success,
            actionLabel: 'عرض السلة',
            onAction: () => Navigator.push(
                context, ShopMotion.route(const CartScreen())));
      case CouponResult.notFound:
        ShopToast.show(context, 'الكود غير صحيح',
            tone: ShopToastTone.danger);
      case CouponResult.expired:
        ShopToast.show(context, 'انتهت صلاحية هذا الكوبون',
            tone: ShopToastTone.warning);
      case CouponResult.belowMinimum:
        ShopToast.show(context,
            'أضف المزيد للسلة للوصول للحد الأدنى لهذا الكوبون',
            tone: ShopToastTone.warning);
      case CouponResult.emptyCart:
        ShopToast.show(context, 'حدد منتجات في السلة أولًا',
            tone: ShopToastTone.warning);
    }
  }

  void _openFilters() {
    _FiltersSheet.show(context, _controller);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: p.brand,
          backgroundColor: p.surface,
          onRefresh: _controller.refresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n is ScrollStartNotification) {
                _controller.hideSuggestions();
              }
              if (n is ScrollUpdateNotification &&
                  n.metrics.extentAfter < 700) {
                _controller.loadMore(); // الحراسة داخل المتحكم
              }
              return false;
            },
            child: CustomScrollView(
              controller: _scroll,
              slivers: [
                _header(p),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: ListenableBuilder(
                      listenable: _controller,
                      builder: (context, _) => ShopSearchBar(
                        controller: _searchCtrl,
                        focusNode: _searchFocus,
                        filterCount: _controller.filters.activeCount,
                        suggestions: _controller.suggestions,
                        showSuggestions: _controller.suggestionsVisible,
                        onChanged: _controller.search,
                        onSubmitted: (v) {
                          _controller.submitSearch(v);
                          _searchFocus.unfocus();
                        },
                        onClear: () {
                          _searchCtrl.clear();
                          _controller.clearSearch();
                        },
                        onFilterTap: _openFilters,
                        onSuggestionTap: (s) {
                          _searchCtrl.text = s;
                          _controller.submitSearch(s);
                          _searchFocus.unfocus();
                        },
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => CategoryRail(
                      categories: _controller.categories,
                      selectedId: _controller.categoryId,
                      onSelected: _controller.setCategory,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: PromoBannerCarousel(
                    banners: _s.shop.banners,
                    onTap: _bannerTap,
                  ),
                ),
                SliverToBoxAdapter(
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) {
                      if (_controller.flashDeals.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: FlashDealsRail(
                          products: _controller.flashDeals,
                          onProductTap: _openProduct,
                          onSeeAll: () {
                            _controller.setFilters(_controller.filters
                                .copyWith(dealsOnly: true));
                            _controller.setSort(SortOption.discount);
                            _scrollToGrid();
                          },
                        ),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  key: _gridAnchorKey,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: ListenableBuilder(
                      listenable: _controller,
                      builder: (context, _) => _sortRow(p),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => _activeChips(p),
                  ),
                ),
                _gridSliver(p),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(ShopPalette p) {
    return SliverAppBar(
      pinned: true,
      toolbarHeight: 60,
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: p.ctaGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.storefront_rounded,
                size: 18, color: p.onBrand),
          ),
          const SizedBox(width: 8),
          Text('سوق SetRise',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium!
                  .copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'تبديل المظهر',
          onPressed: () {
            final next = Theme.of(context).brightness == Brightness.dark
                ? ThemeMode.light
                : ThemeMode.dark;
            _s.themeMode.value = next;
            ShopHaptics.select();
          },
          icon: AnimatedSwitcher(
            duration: ShopMotion.d(context, ShopMotion.fast),
            transitionBuilder: (child, animation) => RotationTransition(
              turns: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              key: ValueKey(Theme.of(context).brightness),
              size: 22,
            ),
          ),
        ),
        CartActionButton(
          cart: _s.cart,
          onTap: widget.onOpenCart ??
              () => Navigator.push(
                  context, ShopMotion.route(const CartScreen())),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _sortRow(ShopPalette p) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        PopupMenuButton<SortOption>(
          tooltip: 'ترتيب المنتجات',
          onSelected: _controller.setSort,
          itemBuilder: (_) => [
            for (final s in SortOption.values)
              PopupMenuItem(
                value: s,
                child: Row(
                  children: [
                    Icon(s.icon,
                        size: 18,
                        color: s == _controller.sort
                            ? p.brand
                            : p.inkSecondary),
                    const SizedBox(width: 10),
                    Text(s.label),
                    const Spacer(),
                    if (s == _controller.sort)
                      Icon(Icons.check_rounded, size: 16, color: p.brand),
                  ],
                ),
              ),
          ],
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_controller.sort.icon, size: 16, color: p.brand),
                const SizedBox(width: 6),
                Text(_controller.sort.label,
                    style: text.labelMedium!.copyWith(color: p.ink)),
                Icon(Icons.arrow_drop_down_rounded,
                    size: 18, color: p.inkTertiary),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: _openFilters,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _controller.filters.isActive
                  ? p.brandSoft
                  : p.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: _controller.filters.isActive
                      ? p.brand
                      : p.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.tune_rounded,
                    size: 16,
                    color: _controller.filters.isActive
                        ? p.brandDeep
                        : p.inkSecondary),
                const SizedBox(width: 6),
                Text(
                  _controller.filters.isActive
                      ? 'الفلاتر (${_controller.filters.activeCount})'
                      : 'الفلاتر',
                  style: text.labelMedium!.copyWith(
                    color: _controller.filters.isActive
                        ? p.brandDeep
                        : p.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        Text('${ShopFormat.compact(_controller.total)} منتج',
            style: text.labelSmall),
      ],
    );
  }

  Widget _activeChips(ShopPalette p) {
    final f = _controller.filters;
    if (!f.isActive) return const SizedBox.shrink();
    final chips = <Widget>[];

    void add(String label, VoidCallback onRemove) {
      chips.add(InputChip(
        label: Text(label),
        onDeleted: onRemove,
        deleteIconColor: p.deal,
      ));
    }

    if (f.freeShippingOnly) {
      add('شحن مجاني', () {
        _controller
            .setFilters(f.copyWith(freeShippingOnly: false));
      });
    }
    if (f.codOnly) {
      add('دفع عند الاستلام', () {
        _controller.setFilters(f.copyWith(codOnly: false));
      });
    }
    if (f.dealsOnly) {
      add('عروض وخصومات', () {
        _controller.setFilters(f.copyWith(dealsOnly: false));
      });
    }
    if (f.minRating != null) {
      add('${f.minRating}+ نجوم', () {
        _controller.setFilters(f.copyWith(clearRating: true));
      });
    }
    if (f.priceMin != null || f.priceMax != null) {
      add(
        'السعر ${f.priceMin?.round() ?? 0}–${f.priceMax?.round() ?? 'الأقصى'}',
        () => _controller.setFilters(f.copyWith(clearPrice: true)),
      );
    }
    chips.add(ActionChip(
      avatar: Icon(Icons.clear_all_rounded, size: 16, color: p.deal),
      label: const Text('مسح الكل'),
      onPressed: _controller.clearFilters,
    ));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Wrap(spacing: 8, runSpacing: 6, children: chips),
    );
  }

  Widget _gridSliver(ShopPalette p) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return _gridShell(
            p,
            itemCount: 6,
            itemBuilder: (_, __) => const ProductCardSkeleton(),
          );
        }
        if (_controller.hasError && _controller.items.isEmpty) {
          return SliverToBoxAdapter(
            child: ShopErrorState(
              message: _controller.error!,
              onRetry: _controller.retry,
            ),
          );
        }
        if (_controller.isEmptyResult) {
          return SliverToBoxAdapter(
            child: ShopEmptyState(
              icon: Icons.search_off_rounded,
              title: 'لا توجد نتائج',
              message: 'جرّب كلمات بحث أخرى أو أزل بعض الفلاتر.',
              actionLabel: _controller.filters.isActive
                  ? 'مسح الفلاتر'
                  : 'مسح البحث',
              onAction: _controller.filters.isActive
                  ? _controller.clearFilters
                  : () {
                      _searchCtrl.clear();
                      _controller.clearSearch();
                    },
            ),
          );
        }

        final items = _controller.items;
        return SliverMainAxisGroup(
          slivers: [
            _gridShell(
              p,
              itemCount: items.length,
              itemBuilder: (_, i) => ProductCard(
                key: ValueKey(items[i].id),
                product: items[i],
                shop: _s.shop,
                cart: _s.cart,
                onTap: () => _openProduct(items[i]),
                onNeedVariant: _needVariant,
                onAdded: _toastResult,
              ),
            ),
            SliverToBoxAdapter(child: _footer(p)),
          ],
        );
      },
    );
  }

  /// ارتفاع البلاطة = صورة مربعة + كتلة نصية تتوسع مع تكبير الخط —
  /// لا قص للنصوص العربية عند TextScale كبير.
  Widget _gridShell(
    ShopPalette p, {
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
  }) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final cols = width >= 1000 ? 4 : (width >= 680 ? 3 : 2);
          const spacing = 12.0;
          final tileW = (width - spacing * (cols - 1)) / cols;
          final scaler = MediaQuery.textScalerOf(context);
          final infoH = scaler.scale(62) + 81;

          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              mainAxisExtent: tileW + infoH,
            ),
            delegate: SliverChildBuilderDelegate(
              itemBuilder,
              childCount: itemCount,
            ),
          );
        },
      ),
    );
  }

  Widget _footer(ShopPalette p) {
    final text = Theme.of(context).textTheme;
    if (_controller.isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text('جارٍ تحميل المزيد…', style: text.labelMedium),
          ],
        ),
      );
    }
    if (_controller.hasError && _controller.items.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, size: 18, color: p.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(_controller.error!,
                  style: text.labelSmall!.copyWith(color: p.warning)),
            ),
            TextButton(
              onPressed: _controller.retry,
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      );
    }
    if (!_controller.hasMore && _controller.items.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'وصلت إلى النهاية · ${ShopFormat.compact(_controller.total)} منتج',
          textAlign: TextAlign.center,
          style: text.labelSmall,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

/// شيت الفلاتر: مسودة محلية، تطبيق دفعة واحدة، إعادة تعيين كاملة.
abstract final class _FiltersSheet {
  static void show(BuildContext context, ShopController controller) {
    var draft = controller.filters;
    var range = RangeValues(
      draft.priceMin ?? 0,
      draft.priceMax ?? 500,
    );

    ShopSheet.show(
      context,
      child: StatefulBuilder(
        builder: (context, setSheet) {
          final p = context.shop;
          final text = Theme.of(context).textTheme;
          final maxH = MediaQuery.sizeOf(context).height * 0.85;

          Widget switchTile({
            required IconData icon,
            required Color color,
            required String title,
            required bool value,
            required ValueChanged<bool> onChanged,
          }) =>
              SwitchListTile(
                value: value,
                onChanged: (v) => setSheet(() => onChanged(v)),
                title: Text(title,
                    style: text.titleSmall!
                        .copyWith(fontWeight: FontWeight.w600)),
                secondary: Icon(icon, color: color, size: 22),
                contentPadding: EdgeInsets.zero,
              );

          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ShopSheetHandle(),
                  const ShopSheetHeader('الفلاتر'),
                  switchTile(
                    icon: Icons.local_shipping_rounded,
                    color: p.successDeep,
                    title: 'شحن مجاني فقط',
                    value: draft.freeShippingOnly,
                    onChanged: (v) =>
                        draft = draft.copyWith(freeShippingOnly: v),
                  ),
                  switchTile(
                    icon: Icons.payments_rounded,
                    color: p.trust,
                    title: 'يدعم الدفع عند الاستلام',
                    value: draft.codOnly,
                    onChanged: (v) => draft = draft.copyWith(codOnly: v),
                  ),
                  switchTile(
                    icon: Icons.local_offer_rounded,
                    color: p.deal,
                    title: 'عروض وخصومات فقط',
                    value: draft.dealsOnly,
                    onChanged: (v) => draft = draft.copyWith(dealsOnly: v),
                  ),
                  const SizedBox(height: 12),
                  Text('التقييم',
                      style: text.titleSmall!
                          .copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final r in <double?>[null, 4.0, 4.5, 4.8])
                        ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (r != null) ...[
                                Icon(Icons.star_rounded,
                                    size: 14, color: p.star),
                                const SizedBox(width: 3),
                              ],
                              Text(r == null ? 'الكل' : '$r+'),
                            ],
                          ),
                          selected: draft.minRating == r,
                          onSelected: (_) => setSheet(() {
                            draft = r == null
                                ? draft.copyWith(clearRating: true)
                                : draft.copyWith(minRating: r);
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('نطاق السعر (${ShopConstants.currency})',
                      style: text.titleSmall!
                          .copyWith(fontWeight: FontWeight.w800)),
                  RangeSlider(
                    min: 0,
                    max: 500,
                    divisions: 50,
                    values: range,
                    labels: RangeLabels(
                      ShopFormat.price(range.start),
                      ShopFormat.price(range.end),
                    ),
                    onChanged: (v) => setSheet(() {
                      range = v;
                      final full = v.start == 0 && v.end == 500;
                      draft = draft.copyWith(
                        clearPrice: full,
                        priceMin: full ? null : v.start,
                        priceMax: full ? null : v.end,
                      );
                    }),
                  ),
                  Row(
                    children: [
                      Text(ShopFormat.price(range.start),
                          style: text.labelSmall),
                      const Spacer(),
                      Text(
                        range.end >= 500
                            ? 'الأقصى'
                            : ShopFormat.price(range.end),
                        style: text.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setSheet(() {
                            draft = const ShopFilters();
                            range = const RangeValues(0, 500);
                          }),
                          child: const Text('إعادة تعيين'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () {
                            controller.setFilters(draft);
                            ShopHaptics.select();
                            Navigator.pop(context);
                          },
                          child: const Text('تطبيق الفلاتر'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CodInfoSheet extends StatelessWidget {
  const _CodInfoSheet();

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    Widget step(int n, String title, String body) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration:
                    BoxDecoration(color: p.trustSoft, shape: BoxShape.circle),
                child: Text('$n',
                    style: text.labelMedium!.copyWith(
                        color: p.trust, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: text.titleSmall!
                            .copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(body,
                        style: text.bodySmall!.copyWith(height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShopSheetHandle(),
          const ShopSheetHeader('كيف يعمل الدفع عند الاستلام؟'),
          step(1, 'اطلب بأمان', 'أكمل طلبك دون دفع أي مبلغ مقدمًا.'),
          step(2, 'استلم وعاين',
              'يصلك المندوب خلال المدة المقدرة، وتعاين طلبك عند الباب.'),
          step(3, 'ادفع عند الاستلام',
              'ادفع نقدًا أو بالشبكة للمندوب مباشرة بعد المعاينة.'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.warningSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: p.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'تُضاف رسوم خدمة ${ShopFormat.price(ShopConstants.codFee)} عند اختيار هذا الخيار، وتظهر بوضوح قبل التأكيد.',
                    style: text.labelSmall!.copyWith(
                        color: p.ink, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ShopBusyButton(
            label: 'فهمت، لنكمل التسوق',
            icon: Icons.check_rounded,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
