import 'package:flutter/material.dart';

import '../models/auction_models.dart';
import '../models/market_models.dart';

/// بذرة المزادات والعروض — مبنية فوق إعلانات الماركت بليس الحقيقية.
/// المزايدون الآخرون افتراضيون ومعلنون في الواجهة (نسخة تجريبية محلية).
class AuctionSeedData {
  const AuctionSeedData({required this.auctions, required this.offers});
  final List<Auction> auctions;
  final List<Offer> offers;
}

abstract final class AuctionSeed {
  static AuctionSeedData build(
    List<MarketListing> listings,
    List<SellerProfile> sellers,
  ) {
    final auctions = <Auction>[];
    final offers = <Offer>[];

    MarketListing? find(String id) {
      for (final l in listings) {
        if (l.id == id) return l;
      }
      return null;
    }

    String sellerName(String id) {
      for (final s in sellers) {
        if (s.id == id) return s.displayName;
      }
      return 'بائع';
    }

    final now = DateTime.now();

    Bid bid(String id, String bidder, String name, double amount, int minsAgo) =>
        Bid(
          id: id,
          bidderId: bidder,
          bidderName: name,
          amount: amount,
          at: now.subtract(Duration(minutes: minsAgo)),
        );

    void auction({
      required String id,
      required String listingId,
      required double startPrice,
      double? buyNow,
      required DateTime startsAt,
      required DateTime endsAt,
      List<Bid> bids = const [],
      AuctionStatus status = AuctionStatus.live,
      AuctionEndReason reason = AuctionEndReason.none,
      double? ceiling,
      int createdHoursAgo = 20,
    }) {
      final l = find(listingId);
      if (l == null) return;
      auctions.add(Auction(
        id: id,
        listingId: l.id,
        sellerId: l.sellerId,
        sellerName: sellerName(l.sellerId),
        title: l.title,
        artIcon: l.artIcon,
        artSeed: l.artSeed,
        wilaya: l.wilaya,
        startPrice: startPrice,
        buyNowPrice: buyNow,
        startsAt: startsAt,
        endsAt: endsAt,
        createdAt: now.subtract(Duration(hours: createdHoursAgo)),
        bids: bids,
        status: status,
        endReason: reason,
        demoCeiling: ceiling,
      ));
    }

    // A01 — ساخن، ينتهي خلال 14 دقيقة (نافذة ضد القنص قريبة)
    auction(
      id: 'A01',
      listingId: 'L05',
      startPrice: 550,
      buyNow: 950,
      startsAt: now.subtract(const Duration(hours: 22)),
      endsAt: now.add(const Duration(minutes: 14)),
      ceiling: 880,
      bids: [
        bid('b11', 'u_wassim', 'وسيم ح.', 720, 6),
        bid('b12', 'u_lina', 'إيمان س.', 700, 19),
        bid('b13', 'u_wassim', 'وسيم ح.', 675, 34),
        bid('b14', 'u_mourad', 'مراد ب.', 650, 58),
        bid('b15', 'u_lina', 'إيمان س.', 610, 96),
        bid('b16', 'u_nadia', 'نادية ر.', 570, 150),
      ],
    );

    // A02 — دراجة، تنتهي خلال ساعتين و40 دقيقة
    auction(
      id: 'A02',
      listingId: 'L11',
      startPrice: 150,
      buyNow: 260,
      startsAt: now.subtract(const Duration(hours: 30)),
      endsAt: now.add(const Duration(hours: 2, minutes: 40)),
      ceiling: 245,
      bids: [
        bid('b21', 'u_nadia', 'نادية ر.', 205, 42),
        bid('b22', 'u_mourad', 'مراد ب.', 190, 120),
        bid('b23', 'u_nadia', 'نادية ر.', 175, 260),
        bid('b24', 'u_wassim', 'وسيم ح.', 160, 400),
      ],
    );

    // A03 — لابتوب، ينتهي غدًا
    auction(
      id: 'A03',
      listingId: 'L02',
      startPrice: 1000,
      startsAt: now.subtract(const Duration(hours: 40)),
      endsAt: now.add(const Duration(hours: 27)),
      ceiling: 1400,
      createdHoursAgo: 40,
      bids: [
        bid('b31', 'u_mourad', 'مراد ب.', 1180, 180),
        bid('b32', 'u_wassim', 'وسيم ح.', 1150, 300),
        bid('b33', 'u_mourad', 'مراد ب.', 1100, 520),
        bid('b34', 'u_lina', 'إيمان س.', 1060, 900),
        bid('b35', 'u_nadia', 'نادية ر.', 1020, 1400),
      ],
    );

    // A04 — طاولة قهوة، تنتهي خلال 35 دقيقة
    auction(
      id: 'A04',
      listingId: 'L08',
      startPrice: 60,
      buyNow: 150,
      startsAt: now.subtract(const Duration(hours: 16)),
      endsAt: now.add(const Duration(minutes: 35)),
      ceiling: 130,
      bids: [
        bid('b41', 'u_lina', 'إيمان س.', 95, 25),
        bid('b42', 'u_nadia', 'نادية ر.', 85, 80),
        bid('b43', 'u_mourad', 'مراد ب.', 70, 210),
      ],
    );

    // A05 — مزاد قادم (لم يبدأ بعد)
    auction(
      id: 'A05',
      listingId: 'L13',
      startPrice: 100,
      buyNow: 210,
      startsAt: now.add(const Duration(hours: 6)),
      endsAt: now.add(const Duration(hours: 78)),
      status: AuctionStatus.scheduled,
      createdHoursAgo: 5,
    );

    // A06 — انتهى بلا مزايدات (الغرض ما زال معروضًا بسعره الثابت)
    auction(
      id: 'A06',
      listingId: 'L04',
      startPrice: 250,
      startsAt: now.subtract(const Duration(hours: 75)),
      endsAt: now.subtract(const Duration(hours: 3)),
      status: AuctionStatus.ended,
      reason: AuctionEndReason.noBids,
      createdHoursAgo: 76,
    );

    // ── عروضي المرسلة (أنا المشتري) ──
    void offer({
      required String id,
      required String listingId,
      required double amount,
      required OfferStatus status,
      double? counter,
      String? counterBy,
      String? note,
      double? agreed,
      required int createdHoursAgo,
      required int expiresInHours,
      String message = '',
    }) {
      final l = find(listingId);
      if (l == null) return;
      offers.add(Offer(
        id: id,
        listingId: l.id,
        listingTitle: l.title,
        artIcon: l.artIcon,
        artSeed: l.artSeed,
        askingPrice: l.price,
        sellerId: l.sellerId,
        sellerName: sellerName(l.sellerId),
        buyerId: AuctionConstants.meId,
        buyerName: 'أنت',
        amount: amount,
        message: message,
        createdAt: now.subtract(Duration(hours: createdHoursAgo)),
        expiresAt: now.add(Duration(hours: expiresInHours)),
        status: status,
        counterAmount: counter,
        counterById: counterBy,
        counterNote: note,
        agreedAmount: agreed,
      ));
    }

    offer(
      id: 'O01',
      listingId: 'L01',
      amount: 540,
      status: OfferStatus.pending,
      createdHoursAgo: 6,
      expiresInHours: 42,
      message: 'نقدر نخلص اليوم نقدًا عند الاستلام، 540 مناسبة؟',
    );
    offer(
      id: 'O02',
      listingId: 'L12',
      amount: 210,
      status: OfferStatus.countered,
      counter: 235,
      counterBy: 's5',
      note: '235 وآخر سعر، الحقيبة والأوتار الاحتياطية داخلة.',
      createdHoursAgo: 20,
      expiresInHours: 28,
      message: '210 مقابل القيثارة كاملة؟',
    );
    offer(
      id: 'O03',
      listingId: 'L08',
      amount: 90,
      status: OfferStatus.rejected,
      createdHoursAgo: 50,
      expiresInHours: -2,
      message: '90 وأجي آخذها بنفسي.',
    );
    offer(
      id: 'O04',
      listingId: 'L11',
      amount: 200,
      status: OfferStatus.accepted,
      agreed: 200,
      createdHoursAgo: 10,
      expiresInHours: 14,
      message: '200 على الدراجة بالإطارات الجديدة.',
    );

    return AuctionSeedData(auctions: auctions, offers: offers);
  }
}
