import 'package:flutter/material.dart';

import '../models/auction_models.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/shop_feedback.dart';
import 'auctions_screen.dart';
import 'offers_screen.dart';
import 'seller_dashboard_screen.dart';

/// نقطة دخول موحّدة لعوالم التفاوض من «حسابي»: بطاقات حالة حية
/// (مزادات جارية، عروض تحتاج ردّي، فوز بانتظار الدفع) + وصول مباشر
/// لشاشة المزادات، شاشة العروض، ولوحة البائع.
class DealsHubScreen extends StatelessWidget {
  const DealsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([s.auction, s.market]),
      builder: (context, _) {
        final live = s.auction.liveCount;
        final incoming = s.auction.incomingActionCount;
        final outgoing = s.auction.outgoingActionCount;
        final myBids =
            s.auction.query(filter: AuctionFilter.myBids).length;
        final awaitingWin = s.auction.auctions
            .where((a) => a.awaitingPayment && a.iAmWinner)
            .length;

        return Scaffold(
          appBar: AppBar(title: const Text('المزاد والعروض')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: p.dealGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.gavel_rounded,
                        size: 30, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('فاوض، زايد، واكسب',
                              style: text.titleMedium!.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(
                            '$live مزاد جارٍ الآن · أقل زيادة 3% أو 5 · '
                            'تمديد دقيقتين ضد القنص',
                            style: text.labelSmall!.copyWith(
                                color: Colors.white.withOpacity(0.92),
                                height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (awaitingWin > 0)
                ShopSectionHeader('يحتاج إجراءك الآن',
                    icon: Icons.priority_high_rounded),
              if (awaitingWin > 0)
                _Tile(
                  icon: Icons.emoji_events_rounded,
                  color: p.successDeep,
                  soft: p.successSoft,
                  title: 'فزت بـ $awaitingWin مزاد',
                  subtitle: 'ادفع خلال 24 ساعة قبل أن ينتقل الغرض للثاني',
                  onTap: () => Navigator.push(
                      context, ShopMotion.route(const AuctionsScreen())),
                ),
              if (incoming > 0)
                _Tile(
                  icon: Icons.inbox_rounded,
                  color: p.deal,
                  soft: p.dealSoft,
                  title: '$incoming عرض بانتظار ردّك',
                  subtitle: 'اقبل، ارفض، أو رد بعرض مقابل',
                  onTap: () => Navigator.push(
                      context, ShopMotion.route(const OffersScreen())),
                ),
              if (outgoing > 0)
                _Tile(
                  icon: Icons.handshake_rounded,
                  color: p.coupon,
                  soft: p.couponSoft,
                  title: '$outgoing عرض يحتاج إجراءك',
                  subtitle: 'ردود مقابلة أو عروض مقبولة جاهزة للدفع',
                  onTap: () => Navigator.push(
                      context, ShopMotion.route(const OffersScreen())),
                ),
              const SizedBox(height: 8),
              const ShopSectionHeader('العوالم',
                  icon: Icons.storefront_rounded),
              _Tile(
                icon: Icons.gavel_rounded,
                color: p.brand,
                soft: p.brandSoft,
                title: 'سوق المزادات',
                subtitle: '$live جارية · مزايداتي $myBids',
                onTap: () => Navigator.push(
                    context, ShopMotion.route(const AuctionsScreen())),
              ),
              _Tile(
                icon: Icons.handshake_rounded,
                color: p.trust,
                soft: p.trustSoft,
                title: 'العروض المباشرة',
                subtitle: 'وصلتني ${s.auction.incomingOffers.length} · '
                    'المرسلة ${s.auction.outgoingOffers.length}',
                onTap: () => Navigator.push(
                    context, ShopMotion.route(const OffersScreen())),
              ),
              if (s.market.isSellerEnabled)
                _Tile(
                  icon: Icons.dashboard_rounded,
                  color: p.inkSecondary,
                  soft: p.surfaceAlt,
                  title: 'لوحة البائع',
                  subtitle: 'إعلاناتي ومزاداتي ومبيعاتي',
                  onTap: () => Navigator.push(context,
                      ShopMotion.route(const SellerDashboardScreen())),
                ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.infoSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.science_outlined, size: 16, color: p.info),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'نسخة تجريبية محلية: المزايدون والمشترون الافتراضيون '
                        'موسومون، والدفع يمر عبر سلة المتجر نفسها — لا مال '
                        'حقيقي ولا شحن فعلي.',
                        style: text.labelSmall!.copyWith(height: 1.6),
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

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.color,
    required this.soft,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color soft;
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
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
                child: Icon(icon, size: 20, color: color),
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
