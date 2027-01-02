import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/commerce_models.dart';
import '../models/market_models.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/shop_feedback.dart';
import 'checkout_screen.dart' show AddressFormSheet;
import 'marketplace_screen.dart';
import 'orders_screen.dart';
import 'publish_listing_screen.dart';
import 'role_gate_screen.dart';
import 'seller_dashboard_screen.dart';
import 'wallet_screen.dart';

/// حسابي: الهوية، تبديل الأدوار، أبواب السوق، المحفظة برصيد حي،
/// إحصاءات، التفضيلات، العناوين، الكوبونات، والمساعدة.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, this.onOpenWishlist, this.onOpenCart});

  final VoidCallback? onOpenWishlist;
  final VoidCallback? onOpenCart;

  Future<void> _enableSeller(BuildContext context) async {
    await Navigator.push<bool>(
      context,
      ShopMotion.route(const RoleGateScreen(setupOnly: true),
          fullscreenDialog: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge(
          [s.shop, s.checkout, s.prefs, s.cart, s.market, s.wallet]),
      builder: (context, _) {
        final market = s.market;
        final addresses = s.checkout.addresses;
        final me = market.mySellerProfile;
        final profileName = market.activeRole == MarketRole.seller &&
                me != null
            ? me.displayName
            : addresses.isEmpty
                ? 'مستخدم SetRise'
                : addresses
                    .firstWhere((a) => a.isDefault,
                        orElse: () => addresses.first)
                    .fullName;
        final orders = s.checkout.orders;
        final lastOrder = orders.isEmpty ? null : orders.first;
        const roleOrder = [
          MarketRole.buyer,
          MarketRole.seller,
          MarketRole.merchant,
        ];
        final enabledRoles =
            roleOrder.where(market.roles.contains).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('حسابي')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: p.heroGradient,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.outline),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: p.ctaGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          profileName.isEmpty
                              ? '؟'
                              : profileName.substring(0, 1),
                          style: text.headlineSmall!.copyWith(
                              color: p.onBrand,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(profileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium!.copyWith(
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: p.brandSoft,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(market.activeRole.icon,
                                    size: 13, color: p.brandDeep),
                                const SizedBox(width: 4),
                                Text(
                                  'وضع ${market.activeRole.label}',
                                  style: text.labelSmall!.copyWith(
                                      color: p.brandDeep,
                                      fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ── المحفظة: بطاقة دخول برصيد حي ──
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.push(context,
                    ShopMotion.route(const WalletScreen())),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: p.trustGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_rounded,
                          size: 26, color: Colors.white),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text('محفظة SetRise',
                                style: text.titleSmall!.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text(
                              'الرصيد: ${ShopFormat.price(s.wallet.balance)}',
                              style: text.labelSmall!.copyWith(
                                  color:
                                      Colors.white.withOpacity(0.9)),
                            ),
                          ],
                        ),
                      ),
                      if (s.wallet.isSeller &&
                          s.wallet.withdrawable > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'أرباح ${ShopFormat.price(s.wallet.withdrawable)}',
                            style: text.labelSmall!.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800),
                          ),
                        ),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_left_rounded,
                          color: Colors.white),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ── الدور في السوق ──
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.swap_horiz_rounded,
                            size: 20, color: p.brand),
                        const SizedBox(width: 8),
                        Text('الدور في السوق',
                            style: text.titleSmall!.copyWith(
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(market.activeRole.tagline,
                        style: text.labelSmall),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<MarketRole>(
                        segments: [
                          for (final r in enabledRoles)
                            ButtonSegment(
                              value: r,
                              icon: Icon(r.icon, size: 18),
                              label: Text(r.label),
                            ),
                        ],
                        selected: {market.activeRole},
                        onSelectionChanged: (set) {
                          final r = set.first;
                          if (market.switchRole(r)) {
                            ShopHaptics.select();
                            ShopToast.show(
                                context, 'تم التبديل إلى وضع ${r.label}');
                          }
                        },
                      ),
                    ),
                    if (!market.isSellerEnabled) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _enableSeller(context),
                          icon: const Icon(Icons.sell_rounded, size: 18),
                          label: const Text(
                              'فعّل حساب البائع وابدأ النشر'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  _StatTile(
                    icon: Icons.receipt_long_rounded,
                    color: p.trust,
                    soft: p.trustSoft,
                    value: '${orders.length}',
                    label: 'طلباتي',
                    onTap: () => Navigator.push(context,
                        ShopMotion.route(const OrdersScreen())),
                  ),
                  const SizedBox(width: 10),
                  _StatTile(
                    icon: Icons.favorite_rounded,
                    color: p.deal,
                    soft: p.dealSoft,
                    value: '${s.shop.wishlistCount}',
                    label: 'المفضلة',
                    onTap: onOpenWishlist ??
                        () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: 10),
                  _StatTile(
                    icon: Icons.shopping_cart_rounded,
                    color: p.brand,
                    soft: p.brandSoft,
                    value: '${s.cart.badgeCount}',
                    label: 'في السلة',
                    onTap: onOpenCart ??
                        () => Navigator.maybePop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const ShopSectionHeader('السوق',
                  icon: Icons.storefront_rounded),
              _LinkTile(
                icon: Icons.sell_rounded,
                color: p.trust,
                title: 'الماركت بليس',
                subtitle: 'إعلانات المستخدمين: جديد ومستعمل ومجدّد',
                onTap: () => Navigator.push(context,
                    ShopMotion.route(const MarketplaceScreen())),
              ),
              if (market.isSellerEnabled) ...[
                _LinkTile(
                  icon: Icons.dashboard_rounded,
                  color: p.brand,
                  title: 'لوحة البائع',
                  subtitle:
                      'إعلاناتي، مشاهداتي، ومبيعاتي — ${market.activeCountFor(me!.id)} نشط',
                  onTap: () => Navigator.push(
                    context,
                    ShopMotion.route(const SellerDashboardScreen()),
                  ),
                ),
                _LinkTile(
                  icon: Icons.post_add_rounded,
                  color: p.successDeep,
                  title: 'نشر إعلان جديد',
                  subtitle: 'انشر غرضك في الماركت بليس خلال دقيقة',
                  onTap: () => Navigator.push(
                    context,
                    ShopMotion.route(const PublishListingScreen()),
                  ),
                ),
              ],
              const SizedBox(height: 8),

              if (lastOrder != null) ...[
                const ShopSectionHeader('آخر طلب',
                    icon: Icons.local_shipping_rounded),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.push(
                    context,
                    ShopMotion.route(OrdersScreen(
                        highlightOrderId: lastOrder.id)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.outline),
                    ),
                    child: Row(
                      children: [
                        Icon(lastOrder.status.icon,
                            size: 24, color: p.trust),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(lastOrder.id,
                                  style: text.titleSmall!.copyWith(
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text(
                                '${lastOrder.status.label} · ${ShopFormat.price(lastOrder.total)}',
                                style: text.labelSmall,
                              ),
                              if (lastOrder.isCod && !lastOrder.paid)
                                Text('ادفع عند الاستلام',
                                    style: text.labelSmall!.copyWith(
                                        color: p.warning,
                                        fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_left_rounded,
                            color: p.inkTertiary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              const ShopSectionHeader('التفضيلات',
                  icon: Icons.settings_rounded),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('المظهر', style: text.titleSmall),
                    const SizedBox(height: 10),
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: s.themeMode,
                      builder: (context, mode, _) => SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(
                                  Icons.brightness_auto_rounded,
                                  size: 18),
                              label: Text('تلقائي'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_rounded,
                                  size: 18),
                              label: Text('فاتح'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_rounded,
                                  size: 18),
                              label: Text('داكن'),
                            ),
                          ],
                          selected: {mode},
                          onSelectionChanged: (set) {
                            ShopHaptics.select();
                            s.themeMode.value = set.first;
                          },
                        ),
                      ),
                    ),
                    const Divider(height: 24),
                    SwitchListTile(
                      value: s.prefs.hapticsEnabled,
                      onChanged: (v) => s.prefs.hapticsEnabled = v,
                      title: Text('الاهتزاز اللمسي',
                          style: text.bodyMedium),
                      subtitle: Text(
                        'نبضات خفيفة عند الإضافة والاختيار — يسري فورًا',
                        style: text.labelSmall,
                      ),
                      secondary: Icon(Icons.vibration_rounded,
                          color: p.brand),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              ShopSectionHeader(
                'عناوين التوصيل',
                icon: Icons.location_on_rounded,
                trailing: TextButton.icon(
                  onPressed: () =>
                      AddressFormSheet.show(context, s.checkout),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('إضافة'),
                ),
              ),
              if (addresses.isEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.warningSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          size: 18, color: p.warning),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'لا يوجد عنوان محفوظ — أضف عنوانًا لإتمام الطلبات.',
                          style: text.labelMedium,
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final addr in addresses)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => AddressFormSheet.show(
                          context, s.checkout,
                          address: addr),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.outline),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              addr.label == 'العمل'
                                  ? Icons.business_rounded
                                  : Icons.home_rounded,
                              size: 20,
                              color: p.inkSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(addr.label,
                                          style: text.titleSmall!
                                              .copyWith(
                                                  fontWeight:
                                                      FontWeight.w800)),
                                      if (addr.isDefault) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2),
                                          decoration: BoxDecoration(
                                            color: p.successSoft,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text('افتراضي',
                                              style: text.labelSmall!
                                                  .copyWith(
                                                      color: p.successDeep,
                                                      fontSize: 10)),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(addr.formatted,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.labelSmall),
                                ],
                              ),
                            ),
                            Icon(Icons.edit_outlined,
                                size: 16, color: p.inkTertiary),
                          ],
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: 8),

              _LinkTile(
                icon: Icons.account_balance_wallet_rounded,
                color: p.trust,
                title: 'المحفظة',
                subtitle:
                    'الرصيد ${ShopFormat.price(s.wallet.balance)} · شحن، سحب أرباح، وكشف الحركات',
                onTap: () => Navigator.push(context,
                    ShopMotion.route(const WalletScreen())),
              ),
              _LinkTile(
                icon: Icons.receipt_long_rounded,
                color: p.trust,
                title: 'طلباتي',
                subtitle: 'التتبع، الإلغاء، وإعادة الطلب',
                onTap: () => Navigator.push(
                    context, ShopMotion.route(const OrdersScreen())),
              ),
              _LinkTile(
                icon: Icons.confirmation_number_rounded,
                color: p.coupon,
                title: 'محفظة الكوبونات',
                subtitle: '${s.shop.coupons.length} كوبونات متاحة',
                onTap: () => _CouponsSheet.show(context),
              ),
              _LinkTile(
                icon: Icons.help_center_rounded,
                color: p.info,
                title: 'المساعدة والأسئلة الشائعة',
                subtitle: 'الدفع عند الاستلام، المحفظة، والماركت بليس',
                onTap: () => _HelpSheet.show(context),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.science_outlined,
                        size: 16, color: p.inkTertiary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'سوق SetRise التجريبي — بيانات محلية بالكامل، '
                        'لا دفع حقيقي ولا شحن فعلي.',
                        style:
                            text.labelSmall!.copyWith(height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.soft,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color soft;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: soft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: color),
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
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.outline),
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: text.titleSmall!
                            .copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: text.labelSmall),
                  ],
                ),
              ),
              Icon(Icons.chevron_left_rounded, color: p.inkTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class _CouponsSheet {
  static void show(BuildContext context) {
    ShopSheet.show(context, child: const _CouponsBody());
  }
}

class _CouponsBody extends StatelessWidget {
  const _CouponsBody();

  Future<void> _copy(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ShopHaptics.confirm();
    ShopToast.show(context, 'نُسخ الكود $code',
        tone: ShopToastTone.success);
  }

  void _apply(BuildContext context, String code) {
    final s = ShopScope.of(context);
    final res = s.cart.applyCoupon(code);
    switch (res) {
      case CouponResult.applied:
        ShopHaptics.confirm();
        Navigator.pop(context);
        ShopToast.show(context, 'طُبّق الكوبون $code على سلتك',
            tone: ShopToastTone.success);
      case CouponResult.notFound:
        ShopToast.show(context, 'الكود غير صحيح',
            tone: ShopToastTone.danger);
      case CouponResult.expired:
        ShopToast.show(context, 'انتهت صلاحية هذا الكوبون',
            tone: ShopToastTone.warning);
      case CouponResult.belowMinimum:
        ShopToast.show(
            context, 'سلتك المحددة أقل من الحد الأدنى لهذا الكوبون',
            tone: ShopToastTone.warning);
      case CouponResult.emptyCart:
        ShopToast.show(context, 'حدد منتجات في السلة أولًا',
            tone: ShopToastTone.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShopSheetHandle(),
          const ShopSheetHeader('محفظة الكوبونات'),
          for (final coupon in s.shop.coupons)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.couponSoft,
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: p.coupon.withOpacity(0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.local_offer_rounded,
                            size: 20, color: p.coupon),
                        const SizedBox(width: 8),
                        Text(coupon.code,
                            style: text.titleSmall!.copyWith(
                                color: p.coupon,
                                fontWeight: FontWeight.w800)),
                        const Spacer(),
                        IconButton(
                          tooltip: 'نسخ الكود',
                          onPressed: () => _copy(context, coupon.code),
                          icon: Icon(Icons.copy_rounded,
                              size: 18, color: p.coupon),
                        ),
                      ],
                    ),
                    Text(coupon.description, style: text.bodySmall),
                    const SizedBox(height: 2),
                    Text(
                      'حد أدنى ${ShopFormat.price(coupon.minSubtotal)}',
                      style: text.labelSmall!
                          .copyWith(color: p.inkTertiary),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonal(
                        onPressed: () => _apply(context, coupon.code),
                        child: const Text('تطبيق على السلة الآن'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

abstract final class _HelpSheet {
  static void show(BuildContext context) {
    ShopSheet.show(context, child: const _HelpBody());
  }
}

class _HelpBody extends StatelessWidget {
  const _HelpBody();

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final maxH = MediaQuery.sizeOf(context).height * 0.8;

    Widget qa(String q, String a) => Theme(
          data: Theme.of(context)
              .copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding:
                const EdgeInsetsDirectional.only(start: 4, bottom: 10),
            iconColor: p.brand,
            collapsedIconColor: p.inkTertiary,
            title: Text(q,
                style: text.titleSmall!
                    .copyWith(fontWeight: FontWeight.w700)),
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(a,
                    style: text.bodySmall!.copyWith(height: 1.7)),
              ),
            ],
          ),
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
            const ShopSheetHeader('المساعدة والأسئلة الشائعة'),
            qa(
              'كيف يعمل الدفع عند الاستلام؟',
              'تختاره عند إتمام الشراء (وهو الخيار الافتراضي)، تصلك الشحنة خلال المدة المقدرة، تعاينها عند الباب، ثم تدفع للمندوب نقدًا أو بالشبكة. تُضاف رسوم خدمة ${ShopFormat.price(ShopConstants.codFee)} وتظهر بوضوح قبل التأكيد.',
            ),
            qa(
              'كيف تعمل محفظة SetRise؟',
              'رصيد تجريبي محلي: تشحنه (CIB/الذهبية أو CCP — محاكاة)، تدفع به الطلبات، وتسترد كامل المبلغ عند إلغاء طلب مدفوع بالمحفظة. أرباح بيع إعلاناتك تُقيد فيها تلقائيًا بعد خصم عمولة المنصة 5%، وتسحبها بحد أدنى ${ShopFormat.price(100)}. لا مال حقيقي في هذه النسخة.',
            ),
            qa(
              'ما هو الماركت بليس؟',
              'سوق المستخدمين: أي حساب يقدر يفعّل دور البائع وينشر غرضه (جديد/مستعمل/مجدّد) بسعر يحدده هو. الشراء يمر بنفس السلة والدفع، وعند تأكيد الطلب يُعلّم الإعلان مباعًا تلقائيًا وتُسوّى أرباح البائع في المحفظة.',
            ),
            qa(
              'ما الفرق بين مشتري وبائع وتاجر رسمي؟',
              'حساب واحد يحمل أكثر من دور: المشتري يتصفح ويشتري، البائع العادي يدير إعلاناته من لوحة البائع، والتاجر الرسمي يدير متجرًا بمخزون وطلبات (لوحة التاجر تصل في مرحلة لاحقة). بدّل دورك من «الدور في السوق».',
            ),
            qa(
              'هل يقبل البائع عروض سعر؟',
              'إذا رأيت شارة «يقبل العروض» على الإعلان فالسعر قابل للتفاوض. إرسال العروض وقبولها/ردها يصل مع تحديث المزاد والعروض.',
            ),
            qa(
              'متى يصل طلبي؟',
              'يُشحن كل منتج خلال المدة الظاهرة في صفحته، ويُحسب موعد التسليم لأبطأ منتج في الطلب + يومين للتوصيل. يظهر الموعد في تأكيد الطلب وتفاصيله.',
            ),
            qa(
              'هل هذا سوق حقيقي؟',
              'لا — نسخة تجريبي ببيانات محلية مزروعة بالكامل: لا دفع حقيقي، لا شحن فعلي، ولا خادم. كل التفاعلات (السلة، الإعلانات، الطلبات، المحفظة، التقييمات) تعمل فعليًا داخل جلستك على هذا الجهاز.',
            ),
          ],
        ),
      ),
    );
  }
}
