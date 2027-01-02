import 'package:flutter/material.dart';

import '../models/commerce_models.dart';
import '../models/market_models.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/product_art.dart';
import '../widgets/rating_stars.dart';
import '../widgets/shop_feedback.dart';
import 'marketplace_screen.dart';
import 'publish_listing_screen.dart';
import 'role_gate_screen.dart';

/// لوحة البائع العادي (ماركت بليس) — منفصلة تمامًا عن لوحة التاجر
/// الرسمي القادمة: إعلاناتي، إحصاءاتي المحلية الحقيقية، نشر/تعديل/
/// إيقاف/بيع/حذف بتراجع، وتعديل الملف الظاهر للمشترين.
class SellerDashboardScreen extends StatelessWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: s.market,
      builder: (context, _) {
        final market = s.market;
        final me = market.mySellerProfile;

        if (!market.isSellerEnabled || me == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('لوحة البائع')),
            body: ShopEmptyState(
              icon: Icons.sell_rounded,
              title: 'فعّل حساب البائع',
              message:
                  'حسابك الحالي مشتري — فعّل دور البائع لتدير إعلاناتك هنا.',
              actionLabel: 'تفعيل الآن',
              onAction: () => Navigator.push<bool>(
                context,
                ShopMotion.route(const RoleGateScreen(setupOnly: true),
                    fullscreenDialog: true),
              ),
            ),
          );
        }

        final listings = market.myListings(me.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('لوحة البائع'),
            actions: [
              TextButton.icon(
                onPressed: () => Navigator.push(context,
                    ShopMotion.route(const MarketplaceScreen())),
                icon: const Icon(Icons.storefront_rounded, size: 18),
                label: const Text('معاينة السوق'),
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(context,
                ShopMotion.route(const PublishListingScreen())),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إعلان جديد'),
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                // ── الملف ──
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: p.heroGradient,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.outline),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: p.brandSoft,
                        child: Text(
                          me.displayName.isEmpty
                              ? '؟'
                              : me.displayName.substring(0, 1),
                          style: text.titleLarge!.copyWith(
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
                            Text(me.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium!.copyWith(
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 3),
                            if (me.ratingCount > 0)
                              Row(
                                children: [
                                  RatingStars(
                                      rating: me.rating, size: 12),
                                  const SizedBox(width: 6),
                                  Text(
                                      '${me.rating.toStringAsFixed(1)} (${me.ratingCount})',
                                      style: text.labelSmall),
                                ],
                              )
                            else
                              Text('بائع جديد — لا تقييمات بعد',
                                  style: text.labelSmall),
                            const SizedBox(height: 2),
                            Text(
                              '${me.wilaya} · ${ShopFormat.compact(me.salesCount)} بيعية · عضو منذ ${ShopFormat.date(me.joinedAt)}',
                              style: text.labelSmall!
                                  .copyWith(color: p.inkTertiary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'تعديل الملف',
                        onPressed: () =>
                            _ProfileSheet.show(context, me),
                        icon: const Icon(Icons.edit_outlined, size: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── إحصاءات محلية حقيقية ──
                Row(
                  children: [
                    _Stat(
                      icon: Icons.visibility_rounded,
                      color: p.trust,
                      soft: p.trustSoft,
                      value: '${market.activeCountFor(me.id)}',
                      label: 'نشطة',
                    ),
                    const SizedBox(width: 10),
                    _Stat(
                      icon: Icons.task_alt_rounded,
                      color: p.successDeep,
                      soft: p.successSoft,
                      value: '${market.soldCountFor(me.id)}',
                      label: 'مباعة',
                    ),
                    const SizedBox(width: 10),
                    _Stat(
                      icon: Icons.insights_rounded,
                      color: p.brand,
                      soft: p.brandSoft,
                      value: ShopFormat.compact(
                          market.viewsFor(me.id)),
                      label: 'مشاهدات',
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                ShopSectionHeader(
                  'إعلاناتي (${listings.length})',
                  icon: Icons.sell_rounded,
                ),
                if (listings.isEmpty)
                  ShopEmptyState(
                    icon: Icons.post_add_rounded,
                    title: 'لا إعلانات بعد',
                    message:
                        'أول إعلان لك يظهر هنا وفي الماركت بليس فور نشره.',
                    actionLabel: 'انشر أول إعلان',
                    onAction: () => Navigator.push(
                      context,
                      ShopMotion.route(const PublishListingScreen()),
                    ),
                  )
                else
                  for (final l in listings)
                    _ListingTile(listing: l),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.soft,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final Color soft;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: soft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 6),
            Text(value,
                style: text.titleMedium!
                    .copyWith(color: color, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label,
                style: text.labelSmall!.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

enum _ListingAction { edit, pause, resume, markSold, relist, delete }

class _ListingTile extends StatelessWidget {
  const _ListingTile({required this.listing});

  final MarketListing listing;

  Future<void> _handle(
      BuildContext context, _ListingAction action) async {
    final s = ShopScope.of(context);
    final p = context.shop;
    switch (action) {
      case _ListingAction.edit:
        Navigator.push(
          context,
          ShopMotion.route(PublishListingScreen(editing: listing)),
        );
      case _ListingAction.pause:
        s.market.setStatus(listing.id, ListingStatus.paused);
        ShopToast.show(context, 'أُوقف الإعلان — أُزيل من السلات أيضًا');
      case _ListingAction.resume:
        s.market.setStatus(listing.id, ListingStatus.active);
        ShopToast.show(context, 'عاد الإعلان نشطًا في السوق',
            tone: ShopToastTone.success);
      case _ListingAction.markSold:
        s.market.setStatus(listing.id, ListingStatus.sold);
        ShopHaptics.confirm();
        ShopToast.show(context, 'تم تعليم الإعلان كمباع 🎉',
            tone: ShopToastTone.success);
      case _ListingAction.relist:
        s.market.setStatus(listing.id, ListingStatus.active);
        ShopToast.show(context, 'أُعيد تنشيط الإعلان');
      case _ListingAction.delete:
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('حذف الإعلان؟'),
            content: const Text(
                'سيُحذف من السوق ومن أي سلة تحتويه. تقدر تتراجع مباشرة.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('تراجع'),
              ),
              FilledButton(
                style:
                    FilledButton.styleFrom(backgroundColor: p.danger),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('حذف'),
              ),
            ],
          ),
        );
        if (ok == true && context.mounted) {
          s.market.deleteListing(listing.id);
          ShopHaptics.threshold();
          ShopToast.show(
            context,
            'حُذف الإعلان',
            actionLabel: 'تراجع',
            onAction: s.market.undoDelete,
          );
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final statusColor = switch (listing.status) {
      ListingStatus.active => p.successDeep,
      ListingStatus.paused => p.warning,
      ListingStatus.sold => p.inkTertiary,
    };
    final statusSoft = switch (listing.status) {
      ListingStatus.active => p.successSoft,
      ListingStatus.paused => p.warningSoft,
      ListingStatus.sold => p.surfaceAlt,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.outline),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.push(
                context,
                ShopMotion.route(
                    ListingDetailScreen(listingId: listing.id)),
              ),
              child: ProductArtThumb(
                icon: listing.artIcon,
                seed: listing.artSeed,
                size: 64,
                radius: 12,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall!
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(ShopFormat.price(listing.price),
                      style: text.titleSmall!.copyWith(
                          color: p.priceColor,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusSoft,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(listing.status.icon,
                                size: 12, color: statusColor),
                            const SizedBox(width: 3),
                            Text(listing.status.label,
                                style: text.labelSmall!.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 10)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.visibility_outlined,
                          size: 13, color: p.inkTertiary),
                      const SizedBox(width: 3),
                      Text(ShopFormat.compact(listing.views),
                          style: text.labelSmall),
                      if (listing.acceptsOffers) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.handshake_rounded,
                            size: 13, color: p.coupon),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<_ListingAction>(
              tooltip: 'إدارة الإعلان',
              onSelected: (a) => _handle(context, a),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: _ListingAction.edit,
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.edit_outlined, size: 20),
                    title: Text('تعديل'),
                  ),
                ),
                if (listing.isActive)
                  const PopupMenuItem(
                    value: _ListingAction.pause,
                    child: ListTile(
                      dense: true,
                      leading:
                          Icon(Icons.pause_circle_outline, size: 20),
                      title: Text('إيقاف مؤقت'),
                    ),
                  ),
                if (listing.status == ListingStatus.paused)
                  const PopupMenuItem(
                    value: _ListingAction.resume,
                    child: ListTile(
                      dense: true,
                      leading:
                          Icon(Icons.play_circle_outline, size: 20),
                      title: Text('إعادة التنشيط'),
                    ),
                  ),
                if (listing.isActive)
                  const PopupMenuItem(
                    value: _ListingAction.markSold,
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.task_alt_rounded, size: 20),
                      title: Text('تعليم كمباع'),
                    ),
                  ),
                if (listing.isSold)
                  const PopupMenuItem(
                    value: _ListingAction.relist,
                    child: ListTile(
                      dense: true,
                      leading: Icon(Icons.refresh_rounded, size: 20),
                      title: Text('إعادة التنشيط'),
                    ),
                  ),
                PopupMenuItem(
                  value: _ListingAction.delete,
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.delete_outline_rounded,
                        size: 20, color: p.danger),
                    title: Text('حذف',
                        style: TextStyle(color: p.danger)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class _ProfileSheet {
  static void show(BuildContext context, SellerProfile me) {
    final name = TextEditingController(text: me.displayName);
    final bio = TextEditingController(text: me.bio);
    var wilaya = me.wilaya;
    String? error;

    ShopSheet.show(
      context,
      child: StatefulBuilder(
        builder: (context, setSheet) {
          final market = ShopScope.of(context).market;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShopSheetHandle(),
                const ShopSheetHeader('ملف البائع'),
                TextField(
                  controller: name,
                  decoration: InputDecoration(
                    labelText: 'الاسم الظاهر',
                    errorText: error,
                    prefixIcon:
                        const Icon(Icons.badge_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: wilaya,
                  decoration: const InputDecoration(
                    labelText: 'الولاية',
                    prefixIcon:
                        Icon(Icons.location_on_outlined, size: 20),
                  ),
                  items: [
                    for (final w in kWilayas)
                      DropdownMenuItem(value: w, child: Text(w)),
                  ],
                  onChanged: (v) =>
                      setSheet(() => wilaya = v ?? wilaya),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bio,
                  maxLines: 2,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'نبذة',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 8),
                ShopBusyButton(
                  label: 'حفظ الملف',
                  icon: Icons.check_rounded,
                  onPressed: () {
                    if (name.text.trim().length < 3) {
                      setSheet(() =>
                          error = 'الاسم 3 أحرف على الأقل');
                      return;
                    }
                    market.updateMyProfile(
                      displayName: name.text,
                      wilaya: wilaya,
                      bio: bio.text,
                    );
                    ShopHaptics.confirm();
                    Navigator.pop(context);
                    ShopToast.show(context, 'حُدّث ملف البائع',
                        tone: ShopToastTone.success);
                  },
                ),
                SizedBox(
                    height: MediaQuery.viewInsetsOf(context).bottom),
              ],
            ),
          );
        },
      ),
    ).whenComplete(() {
      name.dispose();
      bio.dispose();
    });
  }
}
