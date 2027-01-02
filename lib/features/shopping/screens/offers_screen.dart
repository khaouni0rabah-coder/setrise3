import 'package:flutter/material.dart';

import '../models/auction_models.dart';
import '../models/commerce_models.dart';
import '../services/cart_service.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/auction_widgets.dart';
import '../widgets/deal_sheets.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_feedback.dart';
import 'checkout_screen.dart';
import 'marketplace_screen.dart';
import 'orders_screen.dart';
import 'role_gate_screen.dart';
import 'seller_dashboard_screen.dart';

/// العروض: تبويب للبائع (وصلتني) وتبويب للمشتري (المرسلة) — شاشات
/// أدوار منفصلة داخل نفس الشاشة، والقبول/الرفض/الرد المقابل حقيقي.
/// الدفع عند القبول يمر عبر سلة المتجر، فتظهر الصفقة في طلباتي.
class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return DefaultTabController(
      length: 2,
      child: ListenableBuilder(
        listenable: Listenable.merge([s.auction, s.market, s.cart]),
        builder: (context, _) {
          final incoming = s.auction.incomingOffers;
          final outgoing = s.auction.outgoingOffers;

          return Scaffold(
            appBar: AppBar(
              title: const Text('العروض'),
              bottom: TabBar(
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.inbox_rounded, size: 16),
                        const SizedBox(width: 6),
                        const Text('وصلتني'),
                        if (incoming.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          _CountBubble(
                              n: incoming.length, color: p.deal),
                        ],
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.send_rounded, size: 16),
                        const SizedBox(width: 6),
                        const Text('المرسلة'),
                        if (outgoing.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          _CountBubble(
                              n: outgoing.length, color: p.trust),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'أرسل عرضًا جديدًا',
                  onPressed: () => OfferSheet.show(context,
                      service: s.auction, market: s.market),
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 4),
              ],
            ),
            body: TabBarView(
              children: [
                _IncomingTab(offers: incoming),
                _OutgoingTab(offers: outgoing),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => OfferSheet.show(context,
                  service: s.auction, market: s.market),
              icon: const Icon(Icons.handshake_rounded),
              label: const Text('عرض جديد'),
            ),
            bottomNavigationBar: Container(
              color: p.surface,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: SafeArea(
                top: false,
                child: Text(
                  'العروض الواردة من مشترين افتراضيين موسومة «تجريبي». '
                  'الأرباح تُقيّد في المحفظة فقط عند طلب دفع فعلي عبر السلة.',
                  style: text.labelSmall!.copyWith(height: 1.5),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CountBubble extends StatelessWidget {
  const _CountBubble({required this.n, required this.color});

  final int n;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        '$n',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 10,
          height: 1.3,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _IncomingTab extends StatelessWidget {
  const _IncomingTab({required this.offers});

  final List<Offer> offers;

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);

    if (!s.market.isSellerEnabled) {
      return ShopEmptyState(
        icon: Icons.storefront_rounded,
        title: 'فعّل حساب البائع',
        message: 'العروض تصلك هنا عندما ينشر حسابك أغراضًا ويقبل التفاوض.',
        actionLabel: 'تفعيل الآن',
        onAction: () => Navigator.push<bool>(
          context,
          ShopMotion.route(const RoleGateScreen(setupOnly: true),
              fullscreenDialog: true),
        ),
      );
    }

    if (offers.isEmpty) {
      return ShopEmptyState(
        icon: Icons.inbox_rounded,
        title: 'لا عروض بعد',
        message: 'فعّل «قبول عروض السعر» عند نشر إعلانك، وستصلك عروض '
            'المشترين هنا (تجريبية في هذه النسخة).',
        actionLabel: 'لوحة البائع',
        onAction: () => Navigator.push(
            context, ShopMotion.route(const SellerDashboardScreen())),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: offers.length,
      itemBuilder: (_, i) => _OfferCard(offer: offers[i], incoming: true),
    );
  }
}

class _OutgoingTab extends StatelessWidget {
  const _OutgoingTab({required this.offers});

  final List<Offer> offers;

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    if (offers.isEmpty) {
      return ShopEmptyState(
        icon: Icons.handshake_rounded,
        title: 'لم ترسل عروضًا بعد',
        message: 'شوف غرضًا يعجبك ويقبل التفاوض، وابعث سعرك — البائع '
            'يقبل أو يرد بعرض مقابل.',
        actionLabel: 'تصفح الماركت بليس',
        onAction: () => Navigator.push(
            context, ShopMotion.route(const MarketplaceScreen())),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: offers.length,
      itemBuilder: (_, i) => _OfferCard(offer: offers[i], incoming: false),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer, required this.incoming});

  final Offer offer;
  final bool incoming;

  void _pay(BuildContext context, ShopServices s) {
    final product = s.auction.offerDeal(offer.id);
    if (product == null) {
      ShopToast.show(context, 'الغرض لم يعد متاحًا للدفع',
          tone: ShopToastTone.warning);
      return;
    }
    s.cart.setAllSelected(false);
    final res = s.cart.add(product, options: {'deal': 'offer_${offer.id}'});
    if (res == AddResult.outOfStock) {
      ShopToast.show(context, 'الغرض لم يعد متاحًا',
          tone: ShopToastTone.danger);
      return;
    }
    ShopHaptics.select();
    Navigator.push(context, ShopMotion.route(const CheckoutScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final o = offer;
    final canAct = o.awaitingMe;
    final canPay = !incoming &&
        o.status == OfferStatus.accepted &&
        o.orderId == null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: canAct || canPay ? p.brand : p.outline,
            width: canAct || canPay ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.push(
                    context,
                    ShopMotion.route(
                        ListingDetailScreen(listingId: o.listingId)),
                  ),
                  child: ProductArtThumb(
                    icon: o.artIcon,
                    seed: o.artSeed,
                    size: 60,
                    radius: 12,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.listingTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall!
                              .copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(
                        incoming
                            ? 'من ${o.buyerName}'
                            : 'إلى ${o.sellerName}',
                        style: text.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          OfferStatusChip(status: o.status),
                          const SizedBox(width: 6),
                          if (o.isActive)
                            AuctionCountdown(
                              endsAt: o.expiresAt,
                              clock: s.auction.clock,
                              urgentMinutes: 120,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ShopTotalRow(
                      'السعر المطلوب', ShopFormat.price(o.askingPrice)),
                  ShopTotalRow(
                    incoming ? 'عرض المشتري' : 'عرضك',
                    ShopFormat.price(o.amount),
                    color: p.priceColor,
                  ),
                  if (o.counterAmount != null)
                    ShopTotalRow(
                      o.counterById == AuctionConstants.mySellerId
                          ? 'رد البائع المقابل'
                          : 'ردك المقابل',
                      ShopFormat.price(o.counterAmount!),
                      color: p.coupon,
                    ),
                  if (o.status == OfferStatus.accepted ||
                      o.status == OfferStatus.completed)
                    ShopTotalRow('السعر المتفق عليه',
                        ShopFormat.price(o.dealAmount),
                        emphasis: true, color: p.successDeep),
                ],
              ),
            ),
            if (o.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('«${o.message}»',
                  style: text.bodySmall!.copyWith(height: 1.5)),
            ],
            if (o.counterNote != null && o.counterNote!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.couponSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.swap_horiz_rounded,
                        size: 15, color: p.coupon),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(o.counterNote!,
                          style: text.labelSmall!
                              .copyWith(color: p.coupon, height: 1.5)),
                    ),
                  ],
                ),
              ),
            ],
            if (o.isDemo) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.science_outlined,
                      size: 13, color: p.inkTertiary),
                  const SizedBox(width: 4),
                  Text('مشتري افتراضي — بيانات تجريبية',
                      style: text.labelSmall),
                ],
              ),
            ],
            if (o.orderId != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    ShopMotion.route(
                        OrdersScreen(highlightOrderId: o.orderId)),
                  ),
                  icon: const Icon(Icons.receipt_long_rounded, size: 16),
                  label: Text('الطلب ${o.orderId}'),
                ),
              ),
            ],
            const SizedBox(height: 10),

            // ── الأفعال ──
            if (canPay)
              ShopBusyButton(
                label: 'ادفع الآن — ${ShopFormat.price(o.dealAmount)}',
                icon: Icons.payments_rounded,
                onPressed: () => _pay(context, s),
              )
            else if (canAct)
              Row(
                children: [
                  Expanded(
                    child: ShopBusyButton(
                      label: o.status == OfferStatus.countered
                          ? 'قبول ${ShopFormat.price(o.counterAmount ?? o.amount)}'
                          : 'قبول العرض',
                      icon: Icons.check_rounded,
                      height: 44,
                      onPressed: () {
                        s.auction.acceptOffer(o.id);
                        ShopHaptics.confirm();
                        ShopToast.show(
                          context,
                          incoming
                              ? 'قبلت العرض — حُجز الغرض للمشتري'
                              : 'قبلت الرد — أكمل الدفع من الزر',
                          tone: ShopToastTone.success,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => CounterOfferSheet.show(context,
                          service: s.auction, offer: o),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.coupon,
                        side: BorderSide(color: p.coupon.withOpacity(0.5)),
                      ),
                      child: const Text('رد مقابل'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      tooltip: 'رفض العرض',
                      onPressed: () {
                        s.auction.rejectOffer(o.id);
                        ShopHaptics.threshold();
                        ShopToast.show(context, 'رُفض العرض');
                      },
                      icon: Icon(Icons.close_rounded,
                          size: 20, color: p.danger),
                    ),
                  ),
                ],
              )
            else if (incoming &&
                o.status == OfferStatus.accepted &&
                o.isDemo &&
                o.orderId == null)
              ShopBusyButton(
                label: 'محاكاة دفع المشتري (تجريبي)',
                icon: Icons.science_outlined,
                onPressed: () {
                  s.auction.completeDemoIncoming(o.id);
                  ShopHaptics.confirm();
                  ShopToast.show(
                    context,
                    'عُلّم الغرض كمباع — لا أرباح بلا طلب دفع فعلي عبر السلة',
                    tone: ShopToastTone.success,
                  );
                },
              )
            else if (!incoming && o.isActive)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () {
                    s.auction.withdrawOffer(o.id);
                    ShopToast.show(context, 'سحبت عرضك');
                  },
                  style: TextButton.styleFrom(foregroundColor: p.danger),
                  icon: const Icon(Icons.undo_rounded, size: 16),
                  label: const Text('سحب العرض'),
                ),
              )
            else
              Text(
                o.status == OfferStatus.completed
                    ? 'اكتملت الصفقة.'
                    : o.status == OfferStatus.rejected
                        ? 'انتهى النقاش على هذا العرض.'
                        : o.status == OfferStatus.expired
                            ? 'انتهت صلاحية العرض دون اتفاق.'
                            : 'بانتظار رد الطرف الآخر.',
                style: text.labelSmall!.copyWith(color: p.inkTertiary),
              ),
          ],
        ),
      ),
    );
  }
}
