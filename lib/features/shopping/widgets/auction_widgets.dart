import 'package:flutter/material.dart';

import '../models/auction_models.dart';
import '../models/commerce_models.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import 'product_art.dart';

/// لغة المزاد البصرية: عدّاد حي يعيد بناء نفسه فقط (clock منفصل)،
/// شارة حالة، بطاقة مزاد، صف مزايدة، وشريط تنبيه حالتي (تقود/تجاوزوك).

String formatAuctionLeft(Duration d) {
  if (d <= Duration.zero) return 'انتهى';
  String two(int n) => n.toString().padLeft(2, '0');
  final days = d.inDays;
  final h = d.inHours % 24;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  final clock = '${two(h)}:${two(m)}:${two(s)}';
  return days > 0 ? '$days يوم · $clock' : clock;
}

class AuctionCountdown extends StatelessWidget {
  const AuctionCountdown({
    super.key,
    required this.endsAt,
    required this.clock,
    this.compact = true,
    this.prefix,
    this.urgentMinutes = 5,
  });

  final DateTime endsAt;
  final ValueListenable<DateTime> clock;
  final bool compact;
  final String? prefix;
  final int urgentMinutes;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ValueListenableBuilder<DateTime>(
      valueListenable: clock,
      builder: (context, now, _) {
        final left = endsAt.difference(now);
        final ended = left <= Duration.zero;
        final urgent = !ended && left.inMinutes < urgentMinutes;
        final label = formatAuctionLeft(left);
        final color = ended
            ? p.inkTertiary
            : urgent
                ? p.deal
                : p.ink;
        final soft = ended
            ? p.surfaceAlt
            : urgent
                ? p.dealSoft
                : p.surfaceAlt;

        return Semantics(
          label: ended
              ? 'انتهى الوقت'
              : '${prefix ?? 'ينتهي خلال'} $label',
          excludeSemantics: true,
          child: compact
              ? Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: soft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        ended
                            ? Icons.timer_off_rounded
                            : urgent
                                ? Icons.local_fire_department_rounded
                                : Icons.timer_rounded,
                        size: 13,
                        color: color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        label,
                        style: text.labelSmall!.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (prefix != null)
                      Text(prefix!, style: text.labelSmall),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: text.headlineSmall!.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class AuctionStatusChip extends StatelessWidget {
  const AuctionStatusChip({super.key, required this.auction});

  final Auction auction;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final (Color fg, Color bg) = switch (auction.status) {
      AuctionStatus.live => (p.deal, p.dealSoft),
      AuctionStatus.scheduled => (p.info, p.infoSoft),
      AuctionStatus.ended => auction.paid
          ? (p.successDeep, p.successSoft)
          : (p.inkSecondary, p.surfaceAlt),
      AuctionStatus.cancelled => (p.inkTertiary, p.surfaceAlt),
    };
    final label = auction.awaitingPayment
        ? 'بانتظار دفع الفائز'
        : auction.status == AuctionStatus.ended && auction.paid
            ? 'مباع بالمزاد'
            : auction.status.label;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(auction.status.icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: text.labelSmall!
                .copyWith(color: fg, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class MyBidBadge extends StatelessWidget {
  const MyBidBadge({super.key, required this.auction});

  final Auction auction;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    if (!auction.iBid) return const SizedBox.shrink();

    final (IconData icon, String label, Color fg, Color bg) = auction.iAmWinner
        ? (
            Icons.emoji_events_rounded,
            auction.paid ? 'فزت ودفعت' : 'أنت الفائز',
            p.successDeep,
            p.successSoft
          )
        : auction.iLead
            ? (
                Icons.trending_up_rounded,
                'تقود المزايدة',
                p.successDeep,
                p.successSoft
              )
            : (
                Icons.notification_important_rounded,
                'تجاوزوك',
                p.deal,
                p.dealSoft
              );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(label,
              style: text.labelSmall!
                  .copyWith(color: fg, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class AuctionCard extends StatelessWidget {
  const AuctionCard({
    super.key,
    required this.auction,
    required this.clock,
    required this.onTap,
  });

  final Auction auction;
  final ValueListenable<DateTime> clock;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final a = auction;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.outline),
            ),
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductArtThumb(
                  icon: a.artIcon,
                  seed: a.artSeed,
                  size: 88,
                  radius: 14,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall!.copyWith(
                            fontWeight: FontWeight.w700, height: 1.3),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.bids.isEmpty
                                      ? 'سعر البداية'
                                      : 'أعلى مزايدة',
                                  style: text.labelSmall,
                                ),
                                Text(
                                  ShopFormat.price(a.currentPrice),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.titleMedium!.copyWith(
                                    color: p.priceColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.gavel_rounded,
                                      size: 13, color: p.inkTertiary),
                                  const SizedBox(width: 3),
                                  Text('${a.bidCount} مزايدة',
                                      style: text.labelSmall),
                                ],
                              ),
                              const SizedBox(height: 4),
                              if (a.status == AuctionStatus.live)
                                AuctionCountdown(
                                    endsAt: a.endsAt, clock: clock)
                              else if (a.status == AuctionStatus.scheduled)
                                AuctionCountdown(
                                  endsAt: a.startsAt,
                                  clock: clock,
                                  prefix: 'يبدأ خلال',
                                )
                              else
                                AuctionStatusChip(auction: a),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (a.iBid) MyBidBadge(auction: a),
                          if (a.hasBuyNow &&
                              a.status == AuctionStatus.live)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: p.trustSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.bolt_rounded,
                                      size: 13, color: p.trust),
                                  const SizedBox(width: 3),
                                  Text(
                                    'فوري ${ShopFormat.price(a.buyNowPrice!)}',
                                    style: text.labelSmall!.copyWith(
                                        color: p.trust,
                                        fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            ),
                          if (a.extensions > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: p.warningSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.more_time_rounded,
                                      size: 13, color: p.warning),
                                  const SizedBox(width: 3),
                                  Text('مُدّد ${a.extensions}×',
                                      style: text.labelSmall!.copyWith(
                                          color: p.warning,
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 12, color: p.inkTertiary),
                              const SizedBox(width: 2),
                              Text(a.wilaya, style: text.labelSmall),
                            ],
                          ),
                        ],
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
}

class BidTile extends StatelessWidget {
  const BidTile({
    super.key,
    required this.bid,
    required this.isLeader,
    required this.rank,
  });

  final Bid bid;
  final bool isLeader;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final me = bid.isMe;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isLeader ? p.brandSoft : p.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: isLeader
                ? Icon(Icons.emoji_events_rounded, size: 15, color: p.brandDeep)
                : Text('$rank',
                    style: text.labelSmall!
                        .copyWith(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        me ? 'أنت' : bid.bidderName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium!.copyWith(
                          fontWeight:
                              me ? FontWeight.w800 : FontWeight.w600,
                          color: me ? p.brandDeep : p.ink,
                        ),
                      ),
                    ),
                    if (isLeader) ...[
                      const SizedBox(width: 6),
                      Text('الأعلى',
                          style: text.labelSmall!
                              .copyWith(color: p.successDeep)),
                    ],
                  ],
                ),
                Text(ShopFormat.relative(bid.at), style: text.labelSmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            ShopFormat.price(bid.amount),
            style: text.titleSmall!.copyWith(
              color: isLeader ? p.priceColor : p.inkSecondary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class AuctionStateBanner extends StatelessWidget {
  const AuctionStateBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
    required this.soft,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;
  final Color soft;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: text.titleSmall!.copyWith(
                        color: color, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(message,
                    style: text.labelSmall!
                        .copyWith(color: color, height: 1.5)),
                if (actionLabel != null && onAction != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(foregroundColor: color),
                      child: Text(actionLabel!),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AuctionRuleNote extends StatelessWidget {
  const AuctionRuleNote({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon ?? Icons.info_outline_rounded,
            size: 14, color: p.inkTertiary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .labelSmall!
                .copyWith(height: 1.6),
          ),
        ),
      ],
    );
  }
}

/// شارة اتجاه العرض (وارد/صادر) بحالة صادقة.
class OfferStatusChip extends StatelessWidget {
  const OfferStatusChip({super.key, required this.status});

  final OfferStatus status;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final (Color fg, Color bg) = switch (status) {
      OfferStatus.pending => (p.warning, p.warningSoft),
      OfferStatus.countered => (p.coupon, p.couponSoft),
      OfferStatus.accepted => (p.successDeep, p.successSoft),
      OfferStatus.completed => (p.trust, p.trustSoft),
      OfferStatus.rejected => (p.danger, p.dangerSoft),
      OfferStatus.expired => (p.inkTertiary, p.surfaceAlt),
      OfferStatus.withdrawn => (p.inkTertiary, p.surfaceAlt),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(status.label,
              style: text.labelSmall!
                  .copyWith(color: fg, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// شريط تقدم صغير يوضح قرب انتهاء المزاد (آخر ساعة).
class AuctionTimeBar extends StatelessWidget {
  const AuctionTimeBar({
    super.key,
    required this.startsAt,
    required this.endsAt,
    required this.clock,
  });

  final DateTime startsAt;
  final DateTime endsAt;
  final ValueListenable<DateTime> clock;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return ValueListenableBuilder<DateTime>(
      valueListenable: clock,
      builder: (context, now, _) {
        final total = endsAt.difference(startsAt).inSeconds;
        final gone = now.difference(startsAt).inSeconds;
        final v = total <= 0 ? 1.0 : (gone / total).clamp(0.0, 1.0);
        final left = endsAt.difference(now);
        final urgent = left > Duration.zero && left.inMinutes < 5;
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: v,
            minHeight: 6,
            backgroundColor: p.outline,
            color: urgent ? p.deal : p.brand,
          ),
        );
      },
    );
  }
}

/// حركة دخول قصيرة للبطاقات الجديدة فقط — بلا تتابع لكل صف.
class AuctionEnter extends StatelessWidget {
  const AuctionEnter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: ShopMotion.d(context, ShopMotion.standard),
      curve: ShopMotion.enter,
      builder: (context, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}
