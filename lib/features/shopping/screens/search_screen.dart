import 'package:flutter/material.dart';

import '../controllers/shop_controller.dart';
import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../services/cart_service.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/product_card.dart';
import '../widgets/shop_feedback.dart';
import '../widgets/shop_search_bar.dart';
import '../widgets/variant_sheet.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

/// البحث المخصص: سجل بحث ح قابل للحذف، كلمات رائجة متحقق منها ضد
/// الكتالوج، نتائج حية بفرز وفلاتر سريعة وترقيم لانهائي محروس.
/// وضع الاستكشاف يعود تلقائيًا khi يفرغ الحقل.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late ShopServices _s;
  late final ShopController _controller;
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  bool _started = false;

  /// كلمات رائجة — كل واحدة تطابق فعليًا عنوانًا أو وسمًا في البذرة.
  static const _trending = [
    'سماعات',
    'ساعة ذكية',
    'قدور',
    'سيروم',
    'حقيبة سفر',
    'مكعبات',
  ];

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
    _controller.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  bool get _resultsMode => _searchCtrl.text.trim().isNotEmpty;

  void _runSearch(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    _searchCtrl.text = q;
    _searchCtrl.selection =
        TextSelection.collapsed(offset: q.length);
    _s.prefs.addSearch(q);
    _controller.submitSearch(q);
    _searchFocus.unfocus();
    setState(() {});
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

  @override
  Widget build(BuildContext context) {
    final p = context.shop;

    return Scaffold(
      appBar: AppBar(title: const Text('البحث')),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => ShopSearchBar(
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  hintText: 'ابحث في 26 منتجًا…',
                  suggestions: _controller.suggestions,
                  showSuggestions: _controller.suggestionsVisible,
                  onChanged: (v) {
                    _controller.search(v);
                    setState(() {});
                  },
                  onSubmitted: _runSearch,
                  onClear: () {
                    _searchCtrl.clear();
                    _controller.clearSearch();
                    setState(() {});
                  },
                  onSuggestionTap: _runSearch,
                ),
              ),
            ),
            Expanded(
              child: _resultsMode ? _results(p) : _discovery(p),
            ),
          ],
        ),
      ),
    );
  }

  // ── وضع الاستكشاف: سجل + رائج ──
  Widget _discovery(ShopPalette p) {
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: _s.prefs,
      builder: (context, _) {
        final recent = _s.prefs.recentSearches;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (recent.isNotEmpty) ...[
              Row(
                children: [
                  Icon(Icons.history_rounded, size: 18, color: p.inkTertiary),
                  const SizedBox(width: 6),
                  Text('بحثك الأخير',
                      style: text.titleSmall!
                          .copyWith(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  TextButton(
                    onPressed: _s.prefs.clearSearches,
                    child: const Text('مسح الكل'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final q in recent)
                    InputChip(
                      label: Text(q),
                      onPressed: () => _runSearch(q),
                      onDeleted: () => _s.prefs.removeSearch(q),
                      deleteIconColor: p.inkTertiary,
                    ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            Row(
              children: [
                Icon(Icons.trending_up_rounded, size: 18, color: p.deal),
                const SizedBox(width: 6),
                Text('الأكثر بحثًا هذا الأسبوع',
                    style: text.titleSmall!
                        .copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < _trending.length; i++)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _runSearch(_trending[i]),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 4, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i < 3 ? p.dealSoft : p.surfaceAlt,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${i + 1}',
                          style: text.labelSmall!.copyWith(
                            color: i < 3 ? p.deal : p.inkTertiary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(_trending[i],
                            style: text.bodyMedium!
                                .copyWith(fontWeight: FontWeight.w600)),
                      ),
                      Icon(Icons.north_west_rounded,
                          size: 16, color: p.inkTertiary),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.trustSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.payments_rounded, size: 22, color: p.trust),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'نصيحة: معظم منتجاتنا تدعم الدفع عند الاستلام — عاين قبل ما تدفع.',
                      style: text.labelMedium!.copyWith(
                          color: p.trust, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ── وضع النتائج: فرز + فلاتر سريعة + شبكة لانهائية ──
  Widget _results(ShopPalette p) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n is ScrollStartNotification) _controller.hideSuggestions();
        if (n is ScrollUpdateNotification && n.metrics.extentAfter < 700) {
          _controller.loadMore();
        }
        return false;
      },
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final f = _controller.filters;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      PopupMenuButton<SortOption>(
                        tooltip: 'ترتيب النتائج',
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
                                    Icon(Icons.check_rounded,
                                        size: 16, color: p.brand),
                                ],
                              ),
                            ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.outline),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_controller.sort.icon,
                                  size: 16, color: p.brand),
                              const SizedBox(width: 6),
                              Text(_controller.sort.label,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium!
                                      .copyWith(color: p.ink)),
                              Icon(Icons.arrow_drop_down_rounded,
                                  size: 18, color: p.inkTertiary),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${ShopFormat.compact(_controller.total)} نتيجة',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      FilterChip(
                        label: const Text('دفع عند الاستلام'),
                        avatar: Icon(Icons.payments_outlined,
                            size: 16,
                            color: f.codOnly ? p.trust : p.inkSecondary),
                        selected: f.codOnly,
                        onSelected: (v) => _controller
                            .setFilters(f.copyWith(codOnly: v)),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('شحن مجاني'),
                        avatar: Icon(Icons.local_shipping_outlined,
                            size: 16,
                            color: f.freeShippingOnly
                                ? p.successDeep
                                : p.inkSecondary),
                        selected: f.freeShippingOnly,
                        onSelected: (v) => _controller.setFilters(
                            f.copyWith(freeShippingOnly: v)),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('عروض'),
                        avatar: Icon(Icons.local_offer_outlined,
                            size: 16,
                            color: f.dealsOnly ? p.deal : p.inkSecondary),
                        selected: f.dealsOnly,
                        onSelected: (v) => _controller
                            .setFilters(f.copyWith(dealsOnly: v)),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              _grid(p),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
      ),
    );
  }

  Widget _grid(ShopPalette p) {
    if (_controller.isLoading) {
      return _gridShell(itemCount: 6,
          itemBuilder: (_, __) => const ProductCardSkeleton());
    }
    if (_controller.hasError && _controller.items.isEmpty) {
      return SliverToBoxAdapter(
        child: ShopErrorState(
            message: _controller.error!, onRetry: _controller.retry),
      );
    }
    if (_controller.isEmptyResult) {
      return SliverToBoxAdapter(
        child: ShopEmptyState(
          icon: Icons.search_off_rounded,
          title: 'لا توجد نتائج لـ «${_controller.query}»',
          message: 'جرّب كلمة أعم مثل «سماعات» أو أزل الفلاتر.',
          actionLabel:
              _controller.filters.isActive ? 'مسح الفلاتر' : 'مسح البحث',
          onAction: _controller.filters.isActive
              ? _controller.clearFilters
              : () {
                  _searchCtrl.clear();
                  _controller.clearSearch();
                  setState(() {});
                },
        ),
      );
    }

    final items = _controller.items;
    return SliverMainAxisGroup(
      slivers: [
        _gridShell(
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
  }

  Widget _gridShell({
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
            delegate: SliverChildBuilderDelegate(itemBuilder,
                childCount: itemCount),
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
          'وصلت إلى النهاية · ${ShopFormat.compact(_controller.total)} نتيجة',
          textAlign: TextAlign.center,
          style: text.labelSmall,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
