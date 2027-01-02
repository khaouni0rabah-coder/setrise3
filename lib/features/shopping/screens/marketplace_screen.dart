import 'package:flutter/material.dart';

import '../models/commerce_models.dart';
import '../models/market_models.dart';
import '../services/cart_service.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/cart_controls.dart';
import '../widgets/price_tag.dart';
import '../widgets/product_art.dart';
import '../widgets/rating_stars.dart';
import '../widgets/shop_feedback.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';
import 'publish_listing_screen.dart';
import 'role_gate_screen.dart';

/// الماركت بليس (واجهة المشتري): تصفح/بحث/فلاتر/فرز حية فوق بيانات
/// محلية + تفاصيل الإعلان مع شراء يعبر نفس سلة/دفع/طلبات المتجر.

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _search = TextEditingController();
  MarketFilters _filters = const MarketFilters();
  MarketSort _sort = MarketSort.newest;
  String? _categoryId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openPublish() async {
    final market = ShopScope.of(context).market;
    if (!market.isSellerEnabled) {
      final ok = await Navigator.push<bool>(
        context,
        ShopMotion.route(const RoleGateScreen(setupOnly: true),
            fullscreenDialog: true),
      );
      if (ok != true || !mounted) return;
    }
    if (!mounted) return;
    Navigator.push(
        context, ShopMotion.route(const PublishListingScreen()));
  }

  void _openDetail(MarketListing listing) {
    Navigator.push(
      context,
      ShopMotion.route(ListingDetailScreen(listingId: listing.id)),
    );
  }

  void _priceSheet() {
    final minCtrl = TextEditingController(
        text: _filters.priceMin?.toStringAsFixed(0) ?? '');
    final maxCtrl = TextEditingController(
        text: _filters.priceMax?.toStringAsFixed(0) ?? '');
    ShopSheet.show(
      context,
      child: StatefulBuilder(
        builder: (context, setSheet) {
          final p = context.shop;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShopSheetHandle(),
                const ShopSheetHeader('نطاق السعر'),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: minCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'من (${ShopConstants.currency})'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: maxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'إلى (${ShopConstants.currency})'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => _filters =
                              _filters.copyWith(clearPrice: true));
                          Navigator.pop(context);
                        },
                        child: const Text('إزالة'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () {
                          final min = double.tryParse(minCtrl.text.trim());
                          final max = double.tryParse(maxCtrl.text.trim());
                          setState(() => _filters = _filters.copyWith(
                                clearPrice: min == null && max == null,
                                priceMin: min,
                                priceMax: max,
                              ));
                          ShopHaptics.select();
                          Navigator.pop(context);
                        },
                        child: const Text('تطبيق'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: MediaQuery.viewInsetsOf(context).bottom),
                const SizedBox(height: 4),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'اترك الحقلين فارغين لإزالة قيد السعر.',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall!
                        .copyWith(color: p.inkTertiary),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ).whenComplete(() {
      minCtrl.dispose();
      maxCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: s.market,
      builder: (context, _) {
        final results = s.market.query(
          query: _search.text,
          filters: _filters,
          sort: _sort,
          categoryId: _categoryId,
        );

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الماركت بليس'),
                Text('${results.length} إعلان من مستخدمين مثلك',
                    style: text.labelSmall),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: _openPublish,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('انشر إعلانك'),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            top: false,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'ابحث في إعلانات الماركت بليس…',
                        isDense: true,
                        prefixIcon:
                            const Icon(Icons.search_rounded, size: 22),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'مسح البحث',
                                icon: const Icon(Icons.close_rounded,
                                    size: 18),
                                onPressed: () {
                                  _search.clear();
                                  setState(() {});
                                },
                              ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        ChoiceChip(
                          label: const Text('الكل'),
                          selected: _filters.condition == null,
                          onSelected: (_) => setState(() => _filters =
                              _filters.copyWith(clearCondition: true)),
                        ),
                        const SizedBox(width: 8),
                        for (final c in ListingCondition.values) ...[
                          FilterChip(
                            avatar: Icon(c.icon,
                                size: 15,
                                color: _filters.condition == c
                                    ? p.brandDeep
                                    : p.inkSecondary),
                            label: Text(c.label),
                            selected: _filters.condition == c,
                            onSelected: (v) => setState(() => _filters =
                                v
                                    ? _filters.copyWith(condition: c)
                                    : _filters.copyWith(
                                        clearCondition: true)),
                          ),
                          const SizedBox(width: 8),
                        ],
                        FilterChip(
                          avatar: Icon(Icons.handshake_rounded,
                              size: 15,
                              color: _filters.offersOnly
                                  ? p.coupon
                                  : p.inkSecondary),
                          label: const Text('يقبل العروض'),
                          selected: _filters.offersOnly,
                          onSelected: (v) => setState(() =>
                              _filters =
                                  _filters.copyWith(offersOnly: v)),
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: Icon(Icons.location_on_outlined,
                              size: 15,
                              color: _filters.wilaya != null
                                  ? p.brandDeep
                                  : p.inkSecondary),
                          label: Text(_filters.wilaya ?? 'كل الولايات'),
                          onPressed: () {
                            ShopSheet.show(
                              context,
                              child: _WilayaSheet(
                                selected: _filters.wilaya,
                                onPick: (w) => setState(() => _filters =
                                    w == null
                                        ? _filters.copyWith(
                                            clearWilaya: true)
                                        : _filters.copyWith(wilaya: w)),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: Icon(Icons.payments_outlined,
                              size: 15,
                              color: (_filters.priceMin != null ||
                                      _filters.priceMax != null)
                                  ? p.brandDeep
                                  : p.inkSecondary),
                          label: const Text('السعر'),
                          onPressed: _priceSheet,
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                    child: Row(
                      children: [
                        PopupMenuButton<String>(
                          tooltip: 'الفئة',
                          onSelected: (v) => setState(() =>
                              _categoryId = v == 'all' ? null : v),
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                                value: 'all', child: Text('كل الفئات')),
                            for (final c in s.shop.categories)
                              PopupMenuItem(
                                  value: c.id, child: Text(c.name)),
                          ],
                          child: _chip(
                            p,
                            icon: Icons.category_outlined,
                            label: _categoryId == null
                                ? 'كل الفئات'
                                : s.shop.categories
                                    .firstWhere(
                                        (c) => c.id == _categoryId)
                                    .name,
                            active: _categoryId != null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        PopupMenuButton<MarketSort>(
                          tooltip: 'الترتيب',
                          onSelected: (v) =>
                              setState(() => _sort = v),
                          itemBuilder: (_) => [
                            for (final o in MarketSort.values)
                              PopupMenuItem(
                                value: o,
                                child: Row(
                                  children: [
                                    Icon(o.icon,
                                        size: 16,
                                        color: o == _sort
                                            ? p.brand
                                            : p.inkSecondary),
                                    const SizedBox(width: 8),
                                    Text(o.label),
                                    const Spacer(),
                                    if (o == _sort)
                                      Icon(Icons.check_rounded,
                                          size: 15, color: p.brand),
                                  ],
                                ),
                              ),
                          ],
                          child: _chip(p,
                              icon: _sort.icon,
                              label: _sort.label,
                              active: false),
                        ),
                        const Spacer(),
                        if (_filters.isActive || _categoryId != null)
                          TextButton(
                            onPressed: () => setState(() {
                              _filters = const MarketFilters();
                              _categoryId = null;
                            }),
                            child: const Text('مسح الفلاتر'),
                          ),
                      ],
                    ),
                  ),
                ),
                if (results.isEmpty)
                  SliverToBoxAdapter(
                    child: ShopEmptyState(
                      icon: Icons.sell_outlined,
                      title: 'لا توجد إعلانات مطابقة',
                      message:
                          'جرّب توسيع الفلاتر أو كن أول من ينشر في هذا التصنيف!',
                      actionLabel: 'انشر إعلانك',
                      onAction: _openPublish,
                    ),
                  )
                else
                  SliverPadding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.crossAxisExtent;
                        final cols = width >= 1000
                            ? 4
                            : (width >= 680 ? 3 : 2);
                        const spacing = 12.0;
                        final tileW =
                            (width - spacing * (cols - 1)) / cols;
                        final scaler =
                            MediaQuery.textScalerOf(context);
                        final infoH = scaler.scale(88) + 40;

                        return SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            crossAxisSpacing: spacing,
                            mainAxisSpacing: spacing,
                            mainAxisExtent: tileW + infoH,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _ListingCard(
                              listing: results[i],
                              sellerName: s.market
                                      .sellerById(results[i].sellerId)
                                      ?.displayName ??
                                  'بائع',
                              sellerRating: s.market
                                  .sellerById(results[i].sellerId)
                                  ?.rating,
                              onTap: () => _openDetail(results[i]),
                            ),
                            childCount: results.length,
                          ),
                        );
                      },
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip(ShopPalette p,
      {required IconData icon,
      required String label,
      required bool active}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active ? p.brandSoft : p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: active ? p.brand : p.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: active ? p.brandDeep : p.inkSecondary),
          const SizedBox(width: 6),
          Text(label,
              style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: active ? p.brandDeep : p.ink,
                  fontWeight: FontWeight.w700)),
          Icon(Icons.arrow_drop_down_rounded,
              size: 17, color: p.inkTertiary),
        ],
      ),
    );
  }
}

class _WilayaSheet extends StatelessWidget {
  const _WilayaSheet({required this.selected, required this.onPick});

  final String? selected;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShopSheetHandle(),
          const ShopSheetHeader('اختر الولاية'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('كل الولايات'),
                selected: selected == null,
                onSelected: (_) {
                  onPick(null);
                  Navigator.pop(context);
                },
              ),
              for (final w in kWilayas)
                ChoiceChip(
                  label: Text(w),
                  selected: selected == w,
                  onSelected: (_) {
                    ShopHaptics.select();
                    onPick(w);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('الموقع تقريبي لحماية خصوصية البائع.',
              style: Theme.of(context)
                  .textTheme
                  .labelSmall!
                  .copyWith(color: p.inkTertiary)),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    required this.listing,
    required this.sellerName,
    required this.sellerRating,
    required this.onTap,
  });

  final MarketListing listing;
  final String sellerName;
  final double? sellerRating;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ProductArt.raw(
                    icon: listing.artIcon,
                    seed: listing.artSeed,
                  ),
                ),
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: p.surface.withOpacity(0.94),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(listing.condition.icon,
                            size: 12, color: p.inkSecondary),
                        const SizedBox(width: 3),
                        Text(listing.condition.label,
                            style: text.labelSmall!.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 10)),
                      ],
                    ),
                  ),
                ),
                if (listing.acceptsOffers)
                  PositionedDirectional(
                    bottom: 8,
                    start: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.couponSoft,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.handshake_rounded,
                              size: 11, color: p.coupon),
                          const SizedBox(width: 3),
                          Text('يقبل العروض',
                              style: text.labelSmall!.copyWith(
                                  color: p.coupon,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    listing.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall!.copyWith(
                        fontWeight: FontWeight.w600, height: 1.3),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    ShopFormat.price(listing.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall!.copyWith(
                        color: p.priceColor, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(Icons.person_outline_rounded,
                          size: 13, color: p.inkTertiary),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(sellerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelSmall),
                      ),
                      if (sellerRating != null && sellerRating! > 0) ...[
                        Icon(Icons.star_rounded,
                            size: 13, color: p.star),
                        const SizedBox(width: 2),
                        Text(sellerRating!.toStringAsFixed(1),
                            style: text.labelSmall!.copyWith(
                                fontWeight: FontWeight.w800)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 12, color: p.inkTertiary),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(listing.wilaya,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelSmall),
                      ),
                      Icon(Icons.visibility_outlined,
                          size: 12, color: p.inkTertiary),
                      const SizedBox(width: 2),
                      Text(ShopFormat.compact(listing.views),
                          style: text.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// تفاصيل الإعلان — الشراء يعبر CartService/Checkout الحاليين،
/// وعند تأكيد الطلب يعلّم MarketService الإعلان مباعًا تلقائيًا.
class ListingDetailScreen extends StatefulWidget {
  const ListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  final _gallery = PageController();
  int _galleryIndex = 0;
  bool _descExpanded = false;
  bool _viewCounted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _viewCounted) return;
      final s = ShopScope.of(context);
      final l = s.market.byId(widget.listingId);
      final mine = l?.sellerId == s.market.mySellerProfile?.id;
      if (l != null && l.isActive && !mine) {
        _viewCounted = true;
        s.market.incrementView(l.id);
      }
    });
  }

  @override
  void dispose() {
    _gallery.dispose();
    super.dispose();
  }

  void _toast(AddResult result) {
    switch (result) {
      case AddResult.added:
      case AddResult.merged:
        ShopToast.show(context, 'أضيف الإعلان إلى السلة',
            tone: ShopToastTone.success,
            actionLabel: 'عرض السلة',
            onAction: () => Navigator.push(
                context, ShopMotion.route(const CartScreen())));
      case AddResult.cappedAtStock:
        ShopToast.show(
            context, 'هذا كل المتاح من هذا الإعلان (قطعة واحدة غالبًا)',
            tone: ShopToastTone.warning);
      case AddResult.outOfStock:
        ShopToast.show(context, 'الإعلان لم يعد متاحًا للشراء',
            tone: ShopToastTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: s.market,
      builder: (context, _) {
        final listing = s.market.byId(widget.listingId);
        if (listing == null) {
          return Scaffold(
            appBar: AppBar(),
            body: ShopEmptyState(
              icon: Icons.delete_outline_rounded,
              title: 'الإعلان لم يعد موجودًا',
              message: 'حذفه البائع أو أُزيل من السوق.',
              actionLabel: 'رجوع',
              onAction: () => Navigator.maybePop(context),
            ),
          );
        }

        final seller = s.market.sellerById(listing.sellerId);
        final sellerName = seller?.displayName ?? 'بائع';
        final mine = listing.sellerId == s.market.mySellerProfile?.id;
        final product = listing.toProduct(sellerName);
        final width = MediaQuery.sizeOf(context).width;
        final galleryH = width.clamp(280.0, 420.0);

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
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      Positioned.fill(
                        child: PageView.builder(
                          controller: _gallery,
                          itemCount: listing.galleryCount,
                          onPageChanged: (i) =>
                              setState(() => _galleryIndex = i),
                          itemBuilder: (_, i) => ProductArt.raw(
                            icon: listing.artIcon,
                            seed: listing.artSeed,
                            index: i,
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: kToolbarHeight + 16,
                        start: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: p.surface.withOpacity(0.94),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(listing.condition.icon,
                                  size: 14, color: p.inkSecondary),
                              const SizedBox(width: 4),
                              Text(listing.condition.label,
                                  style: text.labelSmall!.copyWith(
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      ),
                      if (!listing.isActive)
                        Positioned.fill(
                          child: ColoredBox(
                            color: p.canvas.withOpacity(0.55),
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: p.surface,
                                  borderRadius:
                                      BorderRadius.circular(12),
                                  border:
                                      Border.all(color: p.outline),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(listing.status.icon,
                                        size: 18, color: p.ink),
                                    const SizedBox(width: 6),
                                    Text(listing.status.label,
                                        style: text.titleSmall),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        bottom: 14,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0;
                                i < listing.galleryCount;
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
                                price: listing.price, size: PriceSize.lg),
                          ),
                          if (listing.acceptsOffers)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 5),
                              decoration: BoxDecoration(
                                color: p.couponSoft,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.handshake_rounded,
                                      size: 14, color: p.coupon),
                                  const SizedBox(width: 4),
                                  Text('يقبل عروض السعر',
                                      style: text.labelSmall!.copyWith(
                                          color: p.coupon,
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(listing.title,
                          style: text.titleLarge!
                              .copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          _meta(p, Icons.location_on_outlined,
                              listing.wilaya),
                          _meta(p, Icons.visibility_outlined,
                              '${ShopFormat.compact(listing.views)} مشاهدة'),
                          _meta(p, Icons.schedule_rounded,
                              'تجهيز ${listing.handlingDays} أيام'),
                          _meta(p, Icons.calendar_today_rounded,
                              ShopFormat.relative(listing.createdAt)),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // ── بطاقة البائع ──
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.outline),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: p.brandSoft,
                              child: Text(
                                sellerName.isEmpty
                                    ? '؟'
                                    : sellerName.substring(0, 1),
                                style: text.titleMedium!.copyWith(
                                    color: p.brandDeep,
                                    fontWeight: FontWeight.w800),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(sellerName,
                                            maxLines: 1,
                                            overflow:
                                                TextOverflow.ellipsis,
                                            style: text.titleSmall!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w800)),
                                      ),
                                      if (seller?.isMerchant ==
                                          true) ...[
                                        const SizedBox(width: 5),
                                        Icon(Icons.verified_rounded,
                                            size: 15, color: p.trust),
                                      ],
                                      if (mine) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2),
                                          decoration: BoxDecoration(
                                            color: p.brandSoft,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text('أنت',
                                              style: text.labelSmall!
                                                  .copyWith(
                                                      color: p.brandDeep,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w800)),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  if (seller != null &&
                                      seller.ratingCount > 0)
                                    Row(
                                      children: [
                                        RatingStars(
                                            rating: seller.rating,
                                            size: 12),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${seller.rating.toStringAsFixed(1)} · '
                                          '${ShopFormat.compact(seller.salesCount)} بيعية',
                                          style: text.labelSmall,
                                        ),
                                      ],
                                    )
                                  else
                                    Text('بائع جديد — لا تقييمات بعد',
                                        style: text.labelSmall),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${seller?.wilaya ?? listing.wilaya} · عضو منذ ${seller == null ? '—' : ShopFormat.date(seller.joinedAt)}',
                                    style: text.labelSmall!
                                        .copyWith(color: p.inkTertiary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      const ShopSectionHeader('الوصف',
                          icon: Icons.description_outlined),
                      Text(
                        listing.description,
                        maxLines: _descExpanded ? null : 5,
                        overflow: _descExpanded
                            ? TextOverflow.clip
                            : TextOverflow.ellipsis,
                        style:
                            text.bodyMedium!.copyWith(height: 1.7),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: () => setState(
                              () => _descExpanded = !_descExpanded),
                          child: Text(_descExpanded
                              ? 'عرض أقل'
                              : 'قراءة المزيد'),
                        ),
                      ),
                      if (listing.specs.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.surfaceAlt,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              for (final e in listing.specs.entries)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 5),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: Text(e.key,
                                              style: text.bodySmall)),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(e.value,
                                            textAlign: TextAlign.end,
                                            style: text.bodyMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w600)),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: p.trustSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.verified_user_rounded,
                                size: 18, color: p.trust),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'اشترِ بأمان: الدفع عند الاستلام متاح — '
                                'عاين الغرض عند التسليم قبل ما تدفع. '
                                'هذا سوق تجريبي محلي بلا دفع حقيقي.',
                                style: text.labelSmall!.copyWith(
                                    color: p.ink, height: 1.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: p.surface,
              border: Border(top: BorderSide(color: p.outline)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: mine
                    ? ShopBusyButton(
                        label: 'تعديل إعلانك',
                        icon: Icons.edit_rounded,
                        onPressed: () => Navigator.push(
                          context,
                          ShopMotion.route(PublishListingScreen(
                              editing: listing)),
                        ),
                      )
                    : !listing.isActive
                        ? ShopBusyButton(
                            label: listing.isSold
                                ? 'مباع — لم يعد متاحًا'
                                : 'موقوف من البائع',
                            icon: listing.status.icon,
                            onPressed: null,
                          )
                        : Row(
                            children: [
                              AddToCartButton(
                                product: product,
                                cart: s.cart,
                                compact: true,
                                onResult: _toast,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ShopBusyButton(
                                  label: 'اشترِ الآن — دفع عند الاستلام',
                                  icon: Icons.bolt_rounded,
                                  onPressed: () {
                                    s.cart.setAllSelected(false);
                                    final r = s.cart.add(product);
                                    if (r == AddResult.outOfStock) {
                                      _toast(r);
                                      return;
                                    }
                                    ShopHaptics.select();
                                    Navigator.push(
                                      context,
                                      ShopMotion.route(
                                          const CheckoutScreen()),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _meta(ShopPalette p, IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: p.inkTertiary),
          const SizedBox(width: 4),
          Text(label,
              style: Theme.of(context).textTheme.labelSmall),
        ],
      );
}
