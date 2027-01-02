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
import 'cart_screen.dart';
import 'checkout_screen.dart';
import 'marketplace_screen.dart';

/// تفاصيل المزاد: معرض، عدّاد حي، السعر الحالي وأقل زيادة، حالتي
/// (تقود/تجاوزوك/فزت)، سجل المزايدات، شراء فوري، ودفع الفائز عبر
/// نفس سلة ودفع المتجر — مع مهلة 24 ساعة تنتقل للثاني عند انتهائها.
class AuctionDetailScreen extends StatefulWidget {
  const AuctionDetailScreen({super.key, required this.auctionId});

  final String auctionId;

  @override
  State<AuctionDetailScreen> createState() => _AuctionDetailScreenState();
}

class _AuctionDetailScreenState extends State<AuctionDetailScreen> {
  final _gallery = PageController();
  int _galleryIndex = 0;
  bool _allBids = false;

  @override
  void dispose() {
    _gallery.dispose();
    super.dispose();
  }

  void _addDealToCart(
    BuildContext context,
    ShopServices s,
    dynamic product,
    String dealId,
  ) {
    s.cart.setAllSelected(false);
    final res = s.cart.add(product, options: {'deal': dealId});
    if (res == AddResult.outOfStock) {
      ShopToast.show(context, 'الغرض لم يعد متاحًا',
          tone: ShopToastTone.danger);
      return;
    }
    ShopHaptics.select();
    Navigator.push(context, ShopMotion.route(const CheckoutScreen()));
  }

  Future<void> _buyNow(ShopServices s, Auction a) async {
    final ok = await BuyNowSheet.show(context, auction: a);
    if (ok != true || !mounted) return;
    final product = s.auction.buyNowDeal(a.id);
    if (product == null) {
      ShopToast.show(context, 'الشراء الفوري لم يعد متاحًا',
          tone: ShopToastTone.warning);
      return;
    }
    _addDealToCart(context, s, product, 'buynow_${a.id}');
  }

  void _payWin(ShopServices s, Auction a) {
    final product = s.auction.winnerDeal(a.id);
    if (product == null) {
      ShopToast.show(context, 'تعذر تجهيز الدفع — الغرض لم يعد متاحًا',
          tone: ShopToastTone.warning);
      return;
    }
    _addDealToCart(context, s, product, 'auc_${a.id}');
  }

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([s.auction, s.market]),
      builder: (context, _) {
        final a = s.auction.byId(widget.auctionId);
        if (a == null) {
          return Scaffold(
            appBar: AppBar(),
            body: ShopEmptyState(
              icon: Icons.gavel_rounded,
              title: 'المزاد غير موجود',
              message: 'ربما أُزيل من السوق.',
              actionLabel: 'رجوع',
              onAction: () => Navigator.maybePop(context),
            ),
          );
        }

        final listing = s.market.byId(a.listingId);
        final width = MediaQuery.sizeOf(context).width;
        final galleryH = width.clamp(260.0, 400.0);
        final visibleBids = _allBids ? a.bids : a.bids.take(6).toList();
        final now = DateTime.now();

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
                  if (listing != null)
                    IconButton(
                      tooltip: 'افتح الإعلان الأصلي',
                      onPressed: () => Navigator.push(
                        context,
                        ShopMotion.route(
                            ListingDetailScreen(listingId: listing.id)),
                      ),
                      icon: const Icon(Icons.sell_outlined, size: 22),
                    ),
                  const SizedBox(width: 4),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      Positioned.fill(
                        child: PageView.builder(
                          controller: _gallery,
                          itemCount: listing?.galleryCount ?? 3,
                          onPageChanged: (i) =>
                              setState(() => _galleryIndex = i),
                          itemBuilder: (_, i) => ProductArt.raw(
                            icon: a.artIcon,
                            seed: a.artSeed,
                            index: i,
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: kToolbarHeight + 14,
                        start: 16,
                        child: AuctionStatusChip(auction: a),
                      ),
                      Positioned(
                        bottom: 14,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0;
                                i < (listing?.galleryCount ?? 3);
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
                                  borderRadius: BorderRadius.circular(3),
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
                      Text(a.title,
                          style: text.titleLarge!
                              .copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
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
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a.bids.isEmpty
                                            ? 'سعر البداية'
                                            : 'أعلى مزايدة الآن',
                                        style: text.labelSmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        ShopFormat.price(a.currentPrice),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: text.headlineSmall!.copyWith(
                                          color: p.priceColor,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                if (a.status == AuctionStatus.live)
                                  AuctionCountdown(
                                    endsAt: a.endsAt,
                                    clock: s.auction.clock,
                                    compact: false,
                                    prefix: 'ينتهي خلال',
                                  )
                                else if (a.status == AuctionStatus.scheduled)
                                  AuctionCountdown(
                                    endsAt: a.startsAt,
                                    clock: s.auction.clock,
                                    compact: false,
                                    prefix: 'يبدأ خلال',
                                  ),
                              ],
                            ),
                            if (a.status == AuctionStatus.live) ...[
                              const SizedBox(height: 12),
                              AuctionTimeBar(
                                startsAt: a.startsAt,
                                endsAt: a.endsAt,
                                clock: s.auction.clock,
                              ),
                            ],
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                _meta(p, Icons.gavel_rounded,
                                    '${a.bidCount} مزايدة'),
                                _meta(p, Icons.trending_up_rounded,
                                    'أقل زيادة ${ShopFormat.price(a.minNextBid)}'),
                                _meta(p, Icons.location_on_outlined, a.wilaya),
                                _meta(p, Icons.person_outline_rounded,
                                    a.sellerName),
                                if (a.extensions > 0)
                                  _meta(p, Icons.more_time_rounded,
                                      'مُدّد ${a.extensions} مرة'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── حالتي في المزاد ──
                      if (a.isMine)
                        AuctionStateBanner(
                          icon: Icons.storefront_rounded,
                          title: 'هذا مزادك',
                          message: a.bids.isEmpty
                              ? 'لا مزايدات بعد — يمكنك الإلغاء الآن من الزر بالأسفل.'
                              : 'وصلتك ${a.bidCount} مزايدة. لا يمكن الإلغاء بعد أول مزايدة.',
                          color: p.trust,
                          soft: p.trustSoft,
                        )
                      else if (a.iAmWinner && !a.paid)
                        AuctionStateBanner(
                          icon: Icons.emoji_events_rounded,
                          title: 'مبروك، فزت بالمزاد',
                          message: 'ادفع ${ShopFormat.price(a.winningAmount!)} '
                              'قبل انتهاء المهلة، وإلا ينتقل الغرض للمزايد التالي.',
                          color: p.successDeep,
                          soft: p.successSoft,
                          actionLabel: 'ادفع الآن',
                          onAction: () => _payWin(s, a),
                        )
                      else if (a.iAmWinner && a.paid)
                        AuctionStateBanner(
                          icon: Icons.task_alt_rounded,
                          title: 'تم الدفع',
                          message: 'الطلب ${a.orderId ?? ''} مؤكد — تابعه من طلباتي.',
                          color: p.successDeep,
                          soft: p.successSoft,
                        )
                      else if (a.iAmOutbid &&
                          a.status == AuctionStatus.live)
                        AuctionStateBanner(
                          icon: Icons.notification_important_rounded,
                          title: 'تجاوزوك في المزايدة',
                          message: 'أعلى مزايدة الآن ${ShopFormat.price(a.currentPrice)}. '
                              'زايد بـ ${ShopFormat.price(a.minNextBid)} لتعود للصدارة.',
                          color: p.deal,
                          soft: p.dealSoft,
                          actionLabel: 'زايد الآن',
                          onAction: () => BidSheet.show(context,
                              service: s.auction, auctionId: a.id),
                        )
                      else if (a.iLead && a.status == AuctionStatus.live)
                        AuctionStateBanner(
                          icon: Icons.trending_up_rounded,
                          title: 'أنت الأعلى الآن',
                          message: 'مزايدتك ${ShopFormat.price(a.currentPrice)} '
                              'في الصدارة حتى انتهاء الوقت.',
                          color: p.successDeep,
                          soft: p.successSoft,
                        ),

                      if (a.awaitingPayment && a.paymentDeadline != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.warningSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.hourglass_bottom_rounded,
                                  size: 18, color: p.warning),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'مهلة دفع الفائز (${a.winnerName ?? '—'})',
                                  style: text.labelMedium!.copyWith(
                                      color: p.ink,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              AuctionCountdown(
                                endsAt: a.paymentDeadline!,
                                clock: s.auction.clock,
                                urgentMinutes: 60,
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (a.status == AuctionStatus.ended &&
                          !a.iAmWinner) ...[
                        const SizedBox(height: 12),
                        AuctionStateBanner(
                          icon: a.endReason.icon(),
                          title: a.status.label,
                          message: a.endReason == AuctionEndReason.hammer
                              ? 'رسا على ${a.winnerName ?? 'مزايد'} بـ ${ShopFormat.price(a.winningAmount ?? a.currentPrice)}.'
                              : a.endReason.label,
                          color: p.inkSecondary,
                          soft: p.surfaceAlt,
                        ),
                      ],

                      const SizedBox(height: 16),
                      const ShopSectionHeader('سجل المزايدات',
                          icon: Icons.history_rounded),
                      if (a.bids.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.surfaceAlt,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'لا مزايدات بعد — كن أول من يزايد بسعر البداية.',
                            style: text.bodySmall,
                          ),
                        )
                      else ...[
                        for (var i = 0; i < visibleBids.length; i++)
                          BidTile(
                            bid: visibleBids[i],
                            isLeader: i == 0,
                            rank: i + 1,
                          ),
                        if (a.bids.length > 6)
                          Center(
                            child: TextButton.icon(
                              onPressed: () =>
                                  setState(() => _allBids = !_allBids),
                              icon: Icon(
                                _allBids
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                                size: 18,
                              ),
                              label: Text(_allBids
                                  ? 'عرض أقل'
                                  : 'كل المزايدات (${a.bids.length})'),
                            ),
                          ),
                      ],

                      const SizedBox(height: 12),
                      if (a.hasBuyNow && a.status == AuctionStatus.live)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.trustSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.bolt_rounded,
                                  size: 22, color: p.trust),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text('شراء فوري',
                                        style: text.titleSmall!.copyWith(
                                            color: p.trust,
                                            fontWeight: FontWeight.w800)),
                                    Text(
                                      'أنهِ المزاد الآن بـ ${ShopFormat.price(a.buyNowPrice!)}',
                                      style: text.labelSmall!
                                          .copyWith(color: p.trust),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      const AuctionRuleNote(
                        text: 'ضد القنص: أي مزايدة في آخر دقيقتين تمدّد المزاد '
                            'دقيقتين. الفائز يدفع خلال 24 ساعة وإلا ينتقل الغرض '
                            'للمزايد التالي.',
                        icon: Icons.more_time_rounded,
                      ),
                      const SizedBox(height: 8),
                      const AuctionRuleNote(
                        text: 'نسخة تجريبية محلية: المزايدون الآخرون افتراضيون، '
                            'والدفع يمر عبر سلة المتجر — لا مال حقيقي.',
                        icon: Icons.science_outlined,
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
                child: _bottomBar(s, a, now),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _bottomBar(ShopServices s, Auction a, DateTime now) {
    final p = context.shop;

    if (a.isMine) {
      final canCancel = a.bids.isEmpty &&
          (a.status == AuctionStatus.live ||
              a.status == AuctionStatus.scheduled);
      return ShopBusyButton(
        label: canCancel ? 'إلغاء المزاد' : 'لا يمكن الإلغاء بعد أول مزايدة',
        icon: canCancel ? Icons.cancel_outlined : Icons.lock_outline_rounded,
        onPressed: canCancel
            ? () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('إلغاء المزاد؟'),
                    content: const Text(
                        'سيُغلق المزاد ويبقى إعلانك بسعره الثابت معروضًا.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('تراجع'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: p.danger),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('إلغاء المزاد'),
                      ),
                    ],
                  ),
                );
                if (ok == true && mounted) {
                  final done = s.auction.cancelAuction(a.id);
                  ShopToast.show(
                    context,
                    done ? 'أُلغي المزاد' : 'تعذر الإلغاء في هذه المرحلة',
                    tone: done
                        ? ShopToastTone.success
                        : ShopToastTone.warning,
                  );
                }
              }
            : null,
      );
    }

    if (a.awaitingPayment && a.winnerId == AuctionConstants.meId) {
      return ShopBusyButton(
        label: 'ادفع الآن — ${ShopFormat.price(a.winningAmount!)}',
        icon: Icons.payments_rounded,
        onPressed: () => _payWin(s, a),
      );
    }

    if (a.status == AuctionStatus.scheduled) {
      return Row(
        children: [
          Expanded(
            child: ShopBusyButton(
              label: 'يبدأ قريبًا — المزايدة غير متاحة بعد',
              icon: Icons.schedule_rounded,
              onPressed: null,
            ),
          ),
        ],
      );
    }

    if (a.status != AuctionStatus.live || !now.isBefore(a.endsAt)) {
      return ShopBusyButton(
        label: a.paid ? 'بيع هذا الغرض بالمزاد' : 'انتهى المزاد',
        icon: Icons.flag_rounded,
        onPressed: null,
      );
    }

    return Row(
      children: [
        Expanded(
          flex: a.hasBuyNow ? 3 : 1,
          child: ShopBusyButton(
            label: a.iLead ? 'ارفع مزايدتك' : 'زايد الآن',
            icon: Icons.gavel_rounded,
            onPressed: () => BidSheet.show(context,
                service: s.auction, auctionId: a.id),
          ),
        ),
        if (a.hasBuyNow) ...[
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _buyNow(s, a),
                icon: Icon(Icons.bolt_rounded, size: 18, color: p.trust),
                label: Text(
                  'فوري',
                  style: TextStyle(
                      color: p.trust, fontWeight: FontWeight.w800),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: p.trust.withOpacity(0.5)),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _meta(ShopPalette p, IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: p.inkTertiary),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      );
}

extension on AuctionEndReason {
  IconData icon() => switch (this) {
        AuctionEndReason.none => Icons.info_outline_rounded,
        AuctionEndReason.hammer => Icons.gavel_rounded,
        AuctionEndReason.buyNow => Icons.bolt_rounded,
        AuctionEndReason.noBids => Icons.hourglass_empty_rounded,
        AuctionEndReason.listingUnavailable => Icons.remove_shopping_cart_outlined,
        AuctionEndReason.paymentTimeout => Icons.timer_off_rounded,
      };
}
