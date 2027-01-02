import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../controllers/checkout_controller.dart';
import '../data/auction_seed.dart';
import '../data/market_seed.dart';
import '../models/auction_models.dart';
import '../models/catalog_models.dart';
import '../models/market_models.dart';
import 'market_service.dart';

/// محرك المزاد والعروض — مصدر حقيقة واحد للمزايدات والأسعار الحالية
/// والفائز ومهلة الدفع وحالة كل عرض.
///
/// الساعة: مؤقّت ثانية واحدة يغذّي ValueNotifier منفصلًا (clock) حتى
/// تعيد العدّادات فقط بناء نفسها، بينما notifyListeners يُستدعى عند
/// تغيّر حالة حقيقي (مزايدة، انتهاء، تمديد، قبول عرض…).
///
/// التسوية: الشراء الفوري / دفع الفائز / العرض المقبول تمر كلها عبر
/// نفس سلة ودفع المتجر (منتج mk_ + خيار 'deal')، فتُعلَّم الصفقة هنا
/// عند تأكيد الطلب — ولا نجاح مُختلق قبل الطلب.
class AuctionService extends ChangeNotifier {
  AuctionService(this._market, this._checkout) {
    final seed = MarketSeed.build();
    final data = AuctionSeed.build(seed.listings, seed.sellers);
    _auctions = List.of(data.auctions);
    _offers = List.of(data.offers);
    _checkout.addListener(_settleFromOrders);
    _market.addListener(_syncAvailability);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  final MarketService _market;
  final CheckoutController _checkout;

  late final List<Auction> _auctions;
  late final List<Offer> _offers;
  final Set<String> _seenOrders = {};
  Timer? _timer;
  bool _disposed = false;
  bool _incomingSeeded = false;
  int _seq = 0;

  final ValueNotifier<DateTime> clock = ValueNotifier<DateTime>(DateTime.now());
  final ValueNotifier<AuctionAlert?> alert = ValueNotifier<AuctionAlert?>(null);

  String get _mySellerId => AuctionConstants.mySellerId;
  bool get _isSeller => _market.isSellerEnabled;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _raise(AuctionAlert a) {
    if (!_disposed) alert.value = a;
  }

  String _id(String prefix) =>
      '$prefix${DateTime.now().microsecondsSinceEpoch % 1000000000}_${_seq++}';

  // ── قراءة ──
  List<Auction> get auctions => UnmodifiableListView(_auctions);
  List<Offer> get offers => UnmodifiableListView(_offers);

  Auction? byId(String id) {
    for (final a in _auctions) {
      if (a.id == id) return a;
    }
    return null;
  }

  Offer? offerById(String id) {
    for (final o in _offers) {
      if (o.id == id) return o;
    }
    return null;
  }

  int get liveCount =>
      _auctions.where((a) => a.status == AuctionStatus.live).length;

  List<Auction> get myAuctions =>
      _auctions.where((a) => a.isMine).toList();

  List<Offer> get incomingOffers => _offers
      .where((o) => o.isIncoming)
      .toList()
    ..sort((a, b) {
      final w = (b.awaitingMe ? 1 : 0) - (a.awaitingMe ? 1 : 0);
      return w != 0 ? w : b.createdAt.compareTo(a.createdAt);
    });

  List<Offer> get outgoingOffers => _offers
      .where((o) => o.isOutgoing)
      .toList()
    ..sort((a, b) {
      final w = (b.awaitingMe ? 1 : 0) - (a.awaitingMe ? 1 : 0);
      return w != 0 ? w : b.createdAt.compareTo(a.createdAt);
    });

  int get incomingActionCount =>
      incomingOffers.where((o) => o.awaitingMe).length;

  int get outgoingActionCount => outgoingOffers
      .where((o) =>
          o.awaitingMe ||
          (o.status == OfferStatus.accepted && o.orderId == null))
      .length;

  bool hasLiveAuctionFor(String listingId) => _auctions.any((a) =>
      a.listingId == listingId &&
      (a.status == AuctionStatus.live || a.status == AuctionStatus.scheduled));

  bool isOutbid(String auctionId) {
    final a = byId(auctionId);
    return a != null && a.iAmOutbid && a.status != AuctionStatus.cancelled;
  }

  List<Auction> query({
    AuctionFilter filter = AuctionFilter.all,
    AuctionSort sort = AuctionSort.endingSoon,
    String search = '',
  }) {
    final now = DateTime.now();
    final q = search.trim().toLowerCase();
    final list = _auctions.where((a) {
      if (q.isNotEmpty && !a.title.toLowerCase().contains(q)) return false;
      switch (filter) {
        case AuctionFilter.all:
          return a.status != AuctionStatus.cancelled;
        case AuctionFilter.live:
          return a.status == AuctionStatus.live;
        case AuctionFilter.endingSoon:
          return a.status == AuctionStatus.live &&
              a.endsAt.difference(now) <= const Duration(hours: 1);
        case AuctionFilter.scheduled:
          return a.status == AuctionStatus.scheduled;
        case AuctionFilter.ended:
          return a.status == AuctionStatus.ended;
        case AuctionFilter.mine:
          return a.isMine;
        case AuctionFilter.myBids:
          return a.iBid;
      }
    }).toList();

    switch (sort) {
      case AuctionSort.endingSoon:
        list.sort((a, b) {
          final la = a.status == AuctionStatus.live ? 0 : 1;
          final lb = b.status == AuctionStatus.live ? 0 : 1;
          if (la != lb) return la - lb;
          return a.endsAt.compareTo(b.endsAt);
        });
      case AuctionSort.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case AuctionSort.priceLow:
        list.sort((a, b) => a.currentPrice.compareTo(b.currentPrice));
      case AuctionSort.priceHigh:
        list.sort((a, b) => b.currentPrice.compareTo(a.currentPrice));
      case AuctionSort.mostBids:
        list.sort((a, b) => b.bidCount.compareTo(a.bidCount));
    }
    return list;
  }

  // ── المزايدة ──
  BidResult placeBid(String auctionId, double amount) {
    final i = _auctions.indexWhere((a) => a.id == auctionId);
    if (i == -1) return BidResult.notFound;
    final a = _auctions[i];
    if (a.isMine) return BidResult.ownListing;
    final now = DateTime.now();
    if (a.status != AuctionStatus.live || now.isAfter(a.endsAt)) {
      return BidResult.notLive;
    }
    if (amount < a.minNextBid) return BidResult.tooLow;

    final extended = a.inAntiSnipeWindow(now);
    final newEnds = extended
        ? now.add(AuctionConstants.antiSnipeExtension)
        : a.endsAt;

    final bid = Bid(
      id: _id('b'),
      bidderId: AuctionConstants.meId,
      bidderName: 'أنت',
      amount: amount,
      at: now,
    );

    final ceiling = a.demoCeiling;
    final nextDemo = ceiling != null && amount < ceiling
        ? now.add(const Duration(seconds: 60))
        : null;

    _auctions[i] = a.copyWith(
      bids: [bid, ...a.bids],
      endsAt: newEnds,
      extensions: extended ? a.extensions + 1 : a.extensions,
      nextDemoBidAt: nextDemo,
      clearDemoBid: nextDemo == null,
    );

    if (extended) {
      _raise(AuctionAlert(
        kind: AuctionAlertKind.extended,
        title: 'تمديد ضد القنص',
        message: 'مزايدتك في آخر دقيقتين مدّدت المزاد دقيقتين إضافيتين.',
        auctionId: a.id,
      ));
    }
    _notify();
    return extended ? BidResult.placedExtended : BidResult.placed;
  }

  void _demoBid(int index) {
    final a = _auctions[index];
    final ceiling = a.demoCeiling;
    if (ceiling == null) return;
    final next = a.minNextBid;
    if (next > ceiling) {
      _auctions[index] = a.copyWith(clearDemoBid: true);
      return;
    }
    const names = {
      'u_wassim': 'وسيم ح.',
      'u_lina': 'إيمان س.',
      'u_mourad': 'مراد ب.',
      'u_nadia': 'نادية ر.',
    };
    final ids = names.keys.toList();
    final pick = ids[(a.bidCount + index) % ids.length];
    final now = DateTime.now();
    final extended = a.inAntiSnipeWindow(now);

    _auctions[index] = a.copyWith(
      bids: [
        Bid(
          id: _id('b'),
          bidderId: pick,
          bidderName: names[pick]!,
          amount: next,
          at: now,
        ),
        ...a.bids,
      ],
      endsAt: extended
          ? now.add(AuctionConstants.antiSnipeExtension)
          : a.endsAt,
      extensions: extended ? a.extensions + 1 : a.extensions,
      clearDemoBid: true,
    );

    _raise(AuctionAlert(
      kind: AuctionAlertKind.outbid,
      title: 'تجاوزوك في المزايدة',
      message: '${names[pick]} زايد بـ ${next.toStringAsFixed(0)} على «${a.title}».',
      auctionId: a.id,
    ));
  }

  void _closeAuction(int index, AuctionEndReason reason) {
    final a = _auctions[index];
    final now = DateTime.now();
    if (a.bids.isEmpty) {
      _auctions[index] = a.copyWith(
        status: AuctionStatus.ended,
        endReason: AuctionEndReason.noBids,
        clearDemoBid: true,
      );
      return;
    }
    final top = a.bids.first;
    _auctions[index] = a.copyWith(
      status: AuctionStatus.ended,
      endReason: reason,
      winnerId: top.bidderId,
      winnerName: top.bidderName,
      winningAmount: top.amount,
      paymentDeadline: now.add(AuctionConstants.paymentWindow),
      clearDemoBid: true,
    );
    if (top.isMe) {
      _raise(AuctionAlert(
        kind: AuctionAlertKind.won,
        title: 'فزت بالمزاد 🎉',
        message: '«${a.title}» لك بـ ${top.amount.toStringAsFixed(0)} — '
            'ادفع خلال 24 ساعة قبل أن يذهب للثاني.',
        auctionId: a.id,
      ));
    }
  }

  void _passToRunnerUp(int index) {
    final a = _auctions[index];
    final old = a.winnerId;
    Bid? next;
    for (final b in a.bids) {
      if (b.bidderId != old) {
        next = b;
        break;
      }
    }
    final now = DateTime.now();
    if (next == null) {
      _auctions[index] = a.copyWith(
        endReason: AuctionEndReason.paymentTimeout,
        clearWinner: true,
        clearDeadline: true,
      );
    } else {
      _auctions[index] = a.copyWith(
        winnerId: next.bidderId,
        winnerName: next.bidderName,
        winningAmount: next.amount,
        paymentDeadline: now.add(AuctionConstants.paymentWindow),
      );
    }
    if (old == AuctionConstants.meId) {
      _raise(AuctionAlert(
        kind: AuctionAlertKind.lost,
        title: 'انتهت مهلة الدفع',
        message: next == null
            ? 'أُغلق مزاد «${a.title}» بلا بيع بعد انتهاء المهلة.'
            : 'انتقل «${a.title}» للمزايد التالي بعد انتهاء مهلتك.',
        auctionId: a.id,
      ));
    }
  }

  // ── إنشاء / إلغاء مزاد ──
  String? createAuction({
    required String listingId,
    required double startPrice,
    required int hours,
    double? buyNowPrice,
  }) {
    if (!_isSeller) return 'فعّل حساب البائع أولًا';
    final l = _market.byId(listingId);
    if (l == null || !l.isActive) return 'اختر إعلانًا نشطًا';
    if (l.sellerId != _mySellerId) return 'لا يمكنك مزاد غرض ليس لك';
    if (hasLiveAuctionFor(listingId)) return 'هذا الإعلان عليه مزاد قائم';
    if (startPrice <= 0) return 'أدخل سعر بداية صحيحًا';
    if (buyNowPrice != null && buyNowPrice <= startPrice) {
      return 'سعر الشراء الفوري يجب أن يفوق سعر البداية';
    }
    final me = _market.mySellerProfile!;
    final now = DateTime.now();
    _auctions.insert(
      0,
      Auction(
        id: _id('A'),
        listingId: l.id,
        sellerId: me.id,
        sellerName: me.displayName,
        title: l.title,
        artIcon: l.artIcon,
        artSeed: l.artSeed,
        wilaya: l.wilaya,
        startPrice: startPrice,
        buyNowPrice: buyNowPrice,
        startsAt: now,
        endsAt: now.add(Duration(hours: hours)),
        createdAt: now,
        status: AuctionStatus.live,
      ),
    );
    _notify();
    return null;
  }

  bool cancelAuction(String id) {
    final i = _auctions.indexWhere((a) => a.id == id);
    if (i == -1) return false;
    final a = _auctions[i];
    if (!a.isMine) return false;
    if (a.status == AuctionStatus.ended ||
        a.status == AuctionStatus.cancelled) {
      return false;
    }
    if (a.bids.isNotEmpty) return false; // لا إلغاء بعد أول مزايدة
    _auctions[i] = a.copyWith(
      status: AuctionStatus.cancelled,
      endReason: AuctionEndReason.listingUnavailable,
      clearDemoBid: true,
    );
    _notify();
    return true;
  }

  // ── العروض ──
  OfferResult sendOffer({
    required String listingId,
    required double amount,
    String message = '',
  }) {
    final l = _market.byId(listingId);
    if (l == null) return OfferResult.notFound;
    if (!l.isActive) return OfferResult.unavailable;
    if (!l.acceptsOffers) return OfferResult.notAllowed;
    if (l.sellerId == _mySellerId) return OfferResult.ownListing;
    if (amount < l.price * AuctionConstants.minOfferRatio) {
      return OfferResult.tooLow;
    }
    final duplicate = _offers.any((o) =>
        o.listingId == listingId && o.isOutgoing && o.isActive);
    if (duplicate) return OfferResult.duplicate;

    final now = DateTime.now();
    final seller = _market.sellerById(l.sellerId);
    _offers.insert(
      0,
      Offer(
        id: _id('O'),
        listingId: l.id,
        listingTitle: l.title,
        artIcon: l.artIcon,
        artSeed: l.artSeed,
        askingPrice: l.price,
        sellerId: l.sellerId,
        sellerName: seller?.displayName ?? 'بائع',
        buyerId: AuctionConstants.meId,
        buyerName: 'أنت',
        amount: amount,
        message: message.trim(),
        createdAt: now,
        expiresAt: now.add(AuctionConstants.offerValidity),
      ),
    );
    _notify();
    return OfferResult.sent;
  }

  void acceptOffer(String id) {
    final i = _offers.indexWhere((o) => o.id == id);
    if (i == -1) return;
    final o = _offers[i];
    if (!o.isActive || !o.awaitingMe) return;
    final agreed = o.status == OfferStatus.countered
        ? (o.counterAmount ?? o.amount)
        : o.amount;
    final now = DateTime.now();
    _offers[i] = o.copyWith(
      status: OfferStatus.accepted,
      agreedAmount: agreed,
      expiresAt: now.add(AuctionConstants.paymentWindow),
      clearDemoRespond: true,
    );
    // حجز الغرض للمشتري عند قبول البائع (يزيله من التصفح والمزادات).
    if (o.isIncoming) {
      final l = _market.byId(o.listingId);
      if (l != null && l.isActive) {
        _market.setStatus(o.listingId, ListingStatus.paused);
      }
    }
    _notify();
  }

  void rejectOffer(String id) {
    final i = _offers.indexWhere((o) => o.id == id);
    if (i == -1) return;
    final o = _offers[i];
    if (!o.isActive || !o.awaitingMe) return;
    _offers[i] = o.copyWith(
      status: OfferStatus.rejected,
      clearDemoRespond: true,
    );
    _notify();
  }

  void withdrawOffer(String id) {
    final i = _offers.indexWhere((o) => o.id == id);
    if (i == -1) return;
    final o = _offers[i];
    if (!o.isOutgoing || !o.isActive) return;
    _offers[i] = o.copyWith(
      status: OfferStatus.withdrawn,
      clearDemoRespond: true,
    );
    _notify();
  }

  String? counterOffer(String id, double amount, {String note = ''}) {
    final i = _offers.indexWhere((o) => o.id == id);
    if (i == -1) return 'العرض غير موجود';
    final o = _offers[i];
    if (!o.isActive || !o.awaitingMe) return 'لا يمكن الرد على هذا العرض الآن';
    if (amount <= 0) return 'أدخل مبلغًا صحيحًا';
    if (o.isIncoming && amount < o.amount) {
      return 'العرض المقابل يجب ألا يقل عن عرض المشتري';
    }
    if (o.isOutgoing && amount > o.amount) {
      return 'عرضك المقابل يجب ألا يفوق عرضك السابق';
    }
    final now = DateTime.now();
    _offers[i] = o.copyWith(
      status: OfferStatus.countered,
      counterAmount: amount,
      counterById: o.isIncoming ? _mySellerId : AuctionConstants.meId,
      counterNote: note.trim(),
      expiresAt: now.add(AuctionConstants.offerValidity),
      demoRespondAt: o.isDemo && o.isIncoming
          ? now.add(const Duration(seconds: 40))
          : null,
    );
    _notify();
    return null;
  }

  /// محاكاة دفع المشتري الافتراضي لعرض مقبل عليّ كبائع.
  /// لا تُقيّد أرباحًا في المحفظة: لا يوجد طلب دفع فعلي عبر السلة.
  void completeDemoIncoming(String id) {
    final i = _offers.indexWhere((o) => o.id == id);
    if (i == -1) return;
    final o = _offers[i];
    if (!o.isIncoming || o.status != OfferStatus.accepted || !o.isDemo) return;
    _offers[i] = o.copyWith(status: OfferStatus.completed);
    _market.setStatus(o.listingId, ListingStatus.sold);
    _notify();
  }

  // ── منتجات الصفقات (تعبر سلة/دفع المتجر الحالية) ──
  Product _dealProduct({
    required MarketListing l,
    required double price,
    required String dealId,
    required String dealLabel,
    required String sellerName,
  }) =>
      Product(
        id: 'mk_${l.id}',
        title: l.title,
        brand: sellerName,
        categoryId: l.categoryId,
        price: price,
        rating: 0,
        reviewCount: 0,
        ratingCounts: const {},
        soldCount: 0,
        stock: l.availableStock < 1 ? 1 : l.availableStock,
        freeShipping: false,
        codAvailable: true,
        shipsInDays: l.handlingDays,
        description: l.description,
        specs: l.specs,
        tags: [l.condition.label, l.wilaya],
        artIcon: l.artIcon,
        artSeed: l.artSeed,
        galleryCount: l.galleryCount,
        variantGroups: [
          VariantGroup(
            id: 'deal',
            name: 'الصفقة',
            options: [VariantOption(id: dealId, label: dealLabel)],
          ),
        ],
      );

  Product? buyNowDeal(String auctionId) {
    final a = byId(auctionId);
    if (a == null || a.isMine) return null;
    if (a.status != AuctionStatus.live || !a.hasBuyNow) return null;
    if (DateTime.now().isAfter(a.endsAt)) return null;
    final l = _market.byId(a.listingId);
    if (l == null || !l.isActive) return null;
    return _dealProduct(
      l: l,
      price: a.buyNowPrice!,
      dealId: 'buynow_${a.id}',
      dealLabel: 'شراء فوري · ${a.buyNowPrice!.toStringAsFixed(0)}',
      sellerName: a.sellerName,
    );
  }

  Product? winnerDeal(String auctionId) {
    final a = byId(auctionId);
    if (a == null || !a.awaitingPayment) return null;
    if (a.winnerId != AuctionConstants.meId) return null;
    final l = _market.byId(a.listingId);
    if (l == null || !l.isActive) return null;
    return _dealProduct(
      l: l,
      price: a.winningAmount!,
      dealId: 'auc_${a.id}',
      dealLabel: 'فوز بمزاد · ${a.winningAmount!.toStringAsFixed(0)}',
      sellerName: a.sellerName,
    );
  }

  Product? offerDeal(String offerId) {
    final o = offerById(offerId);
    if (o == null || !o.isOutgoing) return null;
    if (o.status != OfferStatus.accepted || o.orderId != null) return null;
    final l = _market.byId(o.listingId);
    if (l == null || !l.isActive) return null;
    return _dealProduct(
      l: l,
      price: o.dealAmount,
      dealId: 'offer_${o.id}',
      dealLabel: 'عرض مقبول · ${o.dealAmount.toStringAsFixed(0)}',
      sellerName: o.sellerName,
    );
  }

  // ── تسوية الطلبات المؤكدة ──
  void _settleFromOrders() {
    var changed = false;
    for (final order in _checkout.orders) {
      if (!_seenOrders.add(order.id)) continue;
      for (final line in order.lines) {
        if (!line.productId.startsWith('mk_')) continue;
        final listingId = line.productId.substring(3);
        final price = line.unitPrice;

        for (var i = 0; i < _auctions.length; i++) {
          final a = _auctions[i];
          if (a.listingId != listingId) continue;
          final matchesWinner = a.awaitingPayment &&
              a.winnerId == AuctionConstants.meId &&
              (price - (a.winningAmount ?? -1)).abs() < 0.01;
          final matchesBuyNow = a.status == AuctionStatus.live &&
              a.hasBuyNow &&
              (price - a.buyNowPrice!).abs() < 0.01;
          if (matchesWinner) {
            _auctions[i] = a.copyWith(paid: true, orderId: order.id);
            changed = true;
          } else if (matchesBuyNow) {
            _auctions[i] = a.copyWith(
              status: AuctionStatus.ended,
              endReason: AuctionEndReason.buyNow,
              winnerId: AuctionConstants.meId,
              winnerName: 'أنت',
              winningAmount: price,
              paid: true,
              orderId: order.id,
              clearDeadline: true,
              clearDemoBid: true,
            );
            changed = true;
          }
        }

        for (var i = 0; i < _offers.length; i++) {
          final o = _offers[i];
          if (o.listingId != listingId) continue;
          if (!o.isOutgoing || o.status != OfferStatus.accepted) continue;
          if (o.orderId != null) continue;
          if ((price - o.dealAmount).abs() > 0.01) continue;
          _offers[i] = o.copyWith(
            status: OfferStatus.completed,
            orderId: order.id,
          );
          changed = true;
        }
      }
    }
    if (changed) _notify();
  }

  // ── توافر الغرض ──
  void _syncAvailability() {
    var changed = false;
    for (var i = 0; i < _auctions.length; i++) {
      final a = _auctions[i];
      if (a.status != AuctionStatus.live &&
          a.status != AuctionStatus.scheduled) {
        continue;
      }
      final l = _market.byId(a.listingId);
      if (l != null && l.isActive) continue;
      _auctions[i] = a.copyWith(
        status: AuctionStatus.cancelled,
        endReason: AuctionEndReason.listingUnavailable,
        clearDemoBid: true,
      );
      changed = true;
    }
    for (var i = 0; i < _offers.length; i++) {
      final o = _offers[i];
      if (!o.isActive) continue;
      final l = _market.byId(o.listingId);
      if (l != null && l.isActive) continue;
      if (o.isIncoming && o.status == OfferStatus.accepted) continue;
      _offers[i] = o.copyWith(status: OfferStatus.expired);
      changed = true;
    }
    if (changed) _notify();
  }

  // ── عروض تجريبية واردة على أول إعلان لي (معلنة في الواجهة) ──
  void _seedIncomingDemo() {
    if (_incomingSeeded || !_isSeller) return;
    final me = _market.mySellerProfile;
    if (me == null) return;
    final mine = _market.myListings(me.id).where((l) => l.isActive).toList();
    if (mine.isEmpty) return;
    _incomingSeeded = true;
    final l = mine.first;
    final now = DateTime.now();
    _offers.insertAll(0, [
      Offer(
        id: _id('O'),
        listingId: l.id,
        listingTitle: l.title,
        artIcon: l.artIcon,
        artSeed: l.artSeed,
        askingPrice: l.price,
        sellerId: me.id,
        sellerName: me.displayName,
        buyerId: 'u_mourad',
        buyerName: 'مراد ب. (تجريبي)',
        amount: (l.price * 0.85).ceilToDouble(),
        message: 'نقدر ندفع عند الاستلام اليوم، هذا سعري.',
        createdAt: now.subtract(const Duration(minutes: 12)),
        expiresAt: now.add(AuctionConstants.offerValidity),
        isDemo: true,
      ),
      Offer(
        id: _id('O'),
        listingId: l.id,
        listingTitle: l.title,
        artIcon: l.artIcon,
        artSeed: l.artSeed,
        askingPrice: l.price,
        sellerId: me.id,
        sellerName: me.displayName,
        buyerId: 'u_lina',
        buyerName: 'إيمان س. (تجريبي)',
        amount: (l.price * 0.72).ceilToDouble(),
        message: 'ميزانيتي محدودة، إذا يناسبك أنا جاهزة.',
        createdAt: now.subtract(const Duration(minutes: 48)),
        expiresAt: now.add(AuctionConstants.offerValidity),
        isDemo: true,
      ),
    ]);
    _notify();
  }

  // ── نبضة الثانية ──
  void _tick() {
    if (_disposed) return;
    final now = DateTime.now();
    var changed = false;

    for (var i = 0; i < _auctions.length; i++) {
      final a = _auctions[i];
      if (a.status == AuctionStatus.scheduled && !now.isBefore(a.startsAt)) {
        _auctions[i] = a.copyWith(status: AuctionStatus.live);
        changed = true;
        continue;
      }
      if (a.status == AuctionStatus.live) {
        if (!now.isBefore(a.endsAt)) {
          _closeAuction(i, AuctionEndReason.hammer);
          changed = true;
          continue;
        }
        final demoAt = a.nextDemoBidAt;
        if (demoAt != null && !now.isBefore(demoAt) && a.iLead) {
          _demoBid(i);
          changed = true;
          continue;
        }
      }
      if (a.awaitingPayment) {
        final dl = a.paymentDeadline;
        if (dl != null && !now.isBefore(dl)) {
          _passToRunnerUp(i);
          changed = true;
        }
      }
    }

    for (var i = 0; i < _offers.length; i++) {
      final o = _offers[i];
      if (o.isActive && !now.isBefore(o.expiresAt)) {
        _offers[i] = o.copyWith(status: OfferStatus.expired);
        changed = true;
        continue;
      }
      final respondAt = o.demoRespondAt;
      if (respondAt != null && !now.isBefore(respondAt) && o.isDemo) {
        final counter = o.counterAmount ?? o.amount;
        final accepts = counter <= o.amount * 1.12;
        _offers[i] = o.copyWith(
          status: accepts ? OfferStatus.accepted : OfferStatus.rejected,
          agreedAmount: accepts ? counter : null,
          expiresAt: accepts
              ? now.add(AuctionConstants.paymentWindow)
              : o.expiresAt,
          clearDemoRespond: true,
        );
        _raise(AuctionAlert(
          kind: accepts
              ? AuctionAlertKind.offerAccepted
              : AuctionAlertKind.offerCountered,
          title: accepts ? 'قُبل عرضك المقابل' : 'رُفض عرضك المقابل',
          message: accepts
              ? '${o.buyerName} وافق على ${counter.toStringAsFixed(0)} لـ «${o.listingTitle}».'
              : '${o.buyerName} اعتذر عن ${counter.toStringAsFixed(0)}.',
          offerId: o.id,
        ));
        changed = true;
      }
    }

    if (!_incomingSeeded) _seedIncomingDemo();

    clock.value = now;
    if (changed) _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _checkout.removeListener(_settleFromOrders);
    _market.removeListener(_syncAvailability);
    clock.dispose();
    alert.dispose();
    super.dispose();
  }
}
