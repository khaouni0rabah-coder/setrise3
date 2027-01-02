import 'package:flutter/material.dart';

/// ثوابت المزاد والعروض — مصدر واحد للقواعد (لا أرقام قواعد داخل UI).
abstract final class AuctionConstants {
  static const String meId = 'me'; // هوية المشتري المحلي
  static const String mySellerId = 'me_seller'; // يطابق MarketService
  static const Duration antiSnipeWindow = Duration(minutes: 2);
  static const Duration antiSnipeExtension = Duration(minutes: 2);
  static const Duration paymentWindow = Duration(hours: 24);
  static const Duration offerValidity = Duration(hours: 48);
  static const double minIncrementPercent = 0.03;
  static const double minIncrementFloor = 5;
  static const double minOfferRatio = 0.5; // أقل عرض = 50% من السعر
  static const List<int> durationHours = [24, 72, 168]; // يوم / 3 / 7
}

enum AuctionStatus { scheduled, live, ended, cancelled }

extension AuctionStatusX on AuctionStatus {
  String get label => switch (this) {
        AuctionStatus.scheduled => 'مزاد قادم',
        AuctionStatus.live => 'مزايدة جارية',
        AuctionStatus.ended => 'انتهى المزاد',
        AuctionStatus.cancelled => 'ملغي',
      };

  IconData get icon => switch (this) {
        AuctionStatus.scheduled => Icons.schedule_rounded,
        AuctionStatus.live => Icons.gavel_rounded,
        AuctionStatus.ended => Icons.flag_rounded,
        AuctionStatus.cancelled => Icons.cancel_rounded,
      };
}

enum AuctionEndReason { none, hammer, buyNow, noBids, listingUnavailable, paymentTimeout }

extension AuctionEndReasonX on AuctionEndReason {
  String get label => switch (this) {
        AuctionEndReason.none => '—',
        AuctionEndReason.hammer => 'رسا المزاد على الفائز',
        AuctionEndReason.buyNow => 'بيع بالشراء الفوري',
        AuctionEndReason.noBids => 'انتهى بلا مزايدات',
        AuctionEndReason.listingUnavailable => 'أُغلق لأن الغرض لم يعد متاحًا',
        AuctionEndReason.paymentTimeout => 'انتهت مهلة الدفع',
      };
}

enum AuctionFilter { all, live, endingSoon, scheduled, ended, mine, myBids }

extension AuctionFilterX on AuctionFilter {
  String get label => switch (this) {
        AuctionFilter.all => 'الكل',
        AuctionFilter.live => 'جارية',
        AuctionFilter.endingSoon => 'تنتهي قريبًا',
        AuctionFilter.scheduled => 'قادمة',
        AuctionFilter.ended => 'انتهت',
        AuctionFilter.mine => 'مزاداتي',
        AuctionFilter.myBids => 'مزايداتي',
      };
}

enum AuctionSort { endingSoon, newest, priceLow, priceHigh, mostBids }

extension AuctionSortX on AuctionSort {
  String get label => switch (this) {
        AuctionSort.endingSoon => 'الأقرب انتهاءً',
        AuctionSort.newest => 'الأحدث',
        AuctionSort.priceLow => 'السعر: الأقل أولًا',
        AuctionSort.priceHigh => 'السعر: الأعلى أولًا',
        AuctionSort.mostBids => 'الأكثر مزايدة',
      };

  IconData get icon => switch (this) {
        AuctionSort.endingSoon => Icons.timer_rounded,
        AuctionSort.newest => Icons.auto_awesome_rounded,
        AuctionSort.priceLow => Icons.south_rounded,
        AuctionSort.priceHigh => Icons.north_rounded,
        AuctionSort.mostBids => Icons.trending_up_rounded,
      };
}

enum BidResult { placed, placedExtended, tooLow, ownListing, notLive, notFound }

enum OfferResult { sent, tooLow, ownListing, notAllowed, unavailable, duplicate, notFound }

enum OfferStatus { pending, countered, accepted, rejected, expired, completed, withdrawn }

extension OfferStatusX on OfferStatus {
  String get label => switch (this) {
        OfferStatus.pending => 'بانتظار الرد',
        OfferStatus.countered => 'وصل عرض مقابل',
        OfferStatus.accepted => 'مقبول',
        OfferStatus.rejected => 'مرفوض',
        OfferStatus.expired => 'انتهت صلاحيته',
        OfferStatus.completed => 'مكتمل',
        OfferStatus.withdrawn => 'سحبته',
      };

  IconData get icon => switch (this) {
        OfferStatus.pending => Icons.hourglass_top_rounded,
        OfferStatus.countered => Icons.swap_horiz_rounded,
        OfferStatus.accepted => Icons.handshake_rounded,
        OfferStatus.rejected => Icons.close_rounded,
        OfferStatus.expired => Icons.timer_off_rounded,
        OfferStatus.completed => Icons.task_alt_rounded,
        OfferStatus.withdrawn => Icons.undo_rounded,
      };

  bool get isActive =>
      this == OfferStatus.pending || this == OfferStatus.countered;
}

class Bid {
  const Bid({
    required this.id,
    required this.bidderId,
    required this.bidderName,
    required this.amount,
    required this.at,
  });

  final String id;
  final String bidderId;
  final String bidderName;
  final double amount;
  final DateTime at;

  bool get isMe => bidderId == AuctionConstants.meId;
}

class Auction {
  const Auction({
    required this.id,
    required this.listingId,
    required this.sellerId,
    required this.sellerName,
    required this.title,
    required this.artIcon,
    required this.artSeed,
    required this.wilaya,
    required this.startPrice,
    required this.startsAt,
    required this.endsAt,
    required this.createdAt,
    this.buyNowPrice,
    this.bids = const [],
    this.status = AuctionStatus.scheduled,
    this.endReason = AuctionEndReason.none,
    this.winnerId,
    this.winnerName,
    this.winningAmount,
    this.paid = false,
    this.orderId,
    this.paymentDeadline,
    this.extensions = 0,
    this.nextDemoBidAt,
    this.demoCeiling,
  });

  final String id;
  final String listingId;
  final String sellerId;
  final String sellerName;
  final String title;
  final IconData artIcon;
  final int artSeed;
  final String wilaya;
  final double startPrice;
  final double? buyNowPrice;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime createdAt;
  final List<Bid> bids; // الأعلى أولًا دائمًا
  final AuctionStatus status;
  final AuctionEndReason endReason;
  final String? winnerId;
  final String? winnerName;
  final double? winningAmount;
  final bool paid;
  final String? orderId;
  final DateTime? paymentDeadline;
  final int extensions;
  final DateTime? nextDemoBidAt;
  final double? demoCeiling;

  double get currentPrice => bids.isEmpty ? startPrice : bids.first.amount;
  Bid? get leader => bids.isEmpty ? null : bids.first;
  int get bidCount => bids.length;
  bool get isMine => sellerId == AuctionConstants.mySellerId;

  double get minNextBid {
    final byPercent = currentPrice * AuctionConstants.minIncrementPercent;
    final step = byPercent < AuctionConstants.minIncrementFloor
        ? AuctionConstants.minIncrementFloor
        : byPercent;
    return (currentPrice + step).ceilToDouble();
  }

  bool get hasBuyNow =>
      buyNowPrice != null && buyNowPrice! > currentPrice;

  bool get awaitingPayment =>
      status == AuctionStatus.ended &&
      endReason == AuctionEndReason.hammer &&
      winnerId != null &&
      !paid;

  bool get iAmWinner =>
      winnerId == AuctionConstants.meId && status == AuctionStatus.ended;

  bool get iLead => leader?.bidderId == AuctionConstants.meId;

  bool get iBid => bids.any((b) => b.isMe);

  bool get iAmOutbid => iBid && !iLead;

  bool inAntiSnipeWindow(DateTime now) =>
      endsAt.difference(now) <= AuctionConstants.antiSnipeWindow;

  Auction copyWith({
    List<Bid>? bids,
    AuctionStatus? status,
    AuctionEndReason? endReason,
    DateTime? startsAt,
    DateTime? endsAt,
    String? winnerId,
    String? winnerName,
    double? winningAmount,
    bool? paid,
    String? orderId,
    DateTime? paymentDeadline,
    int? extensions,
    DateTime? nextDemoBidAt,
    double? buyNowPrice,
    bool clearWinner = false,
    bool clearDeadline = false,
    bool clearDemoBid = false,
  }) =>
      Auction(
        id: id,
        listingId: listingId,
        sellerId: sellerId,
        sellerName: sellerName,
        title: title,
        artIcon: artIcon,
        artSeed: artSeed,
        wilaya: wilaya,
        startPrice: startPrice,
        buyNowPrice: buyNowPrice ?? this.buyNowPrice,
        startsAt: startsAt ?? this.startsAt,
        endsAt: endsAt ?? this.endsAt,
        createdAt: createdAt,
        bids: bids ?? this.bids,
        status: status ?? this.status,
        endReason: endReason ?? this.endReason,
        winnerId: clearWinner ? null : (winnerId ?? this.winnerId),
        winnerName: clearWinner ? null : (winnerName ?? this.winnerName),
        winningAmount:
            clearWinner ? null : (winningAmount ?? this.winningAmount),
        paid: paid ?? this.paid,
        orderId: orderId ?? this.orderId,
        paymentDeadline:
            clearDeadline ? null : (paymentDeadline ?? this.paymentDeadline),
        extensions: extensions ?? this.extensions,
        nextDemoBidAt:
            clearDemoBid ? null : (nextDemoBidAt ?? this.nextDemoBidAt),
        demoCeiling: demoCeiling,
      );
}

class Offer {
  const Offer({
    required this.id,
    required this.listingId,
    required this.listingTitle,
    required this.artIcon,
    required this.artSeed,
    required this.askingPrice,
    required this.sellerId,
    required this.sellerName,
    required this.buyerId,
    required this.buyerName,
    required this.amount,
    required this.createdAt,
    required this.expiresAt,
    this.message = '',
    this.status = OfferStatus.pending,
    this.counterAmount,
    this.counterById,
    this.counterNote,
    this.agreedAmount,
    this.orderId,
    this.isDemo = false,
    this.demoRespondAt,
  });

  final String id;
  final String listingId;
  final String listingTitle;
  final IconData artIcon;
  final int artSeed;
  final double askingPrice;
  final String sellerId;
  final String sellerName;
  final String buyerId;
  final String buyerName;
  final double amount;
  final String message;
  final DateTime createdAt;
  final DateTime expiresAt;
  final OfferStatus status;
  final double? counterAmount;
  final String? counterById;
  final String? counterNote;
  final double? agreedAmount;
  final String? orderId;
  final bool isDemo;
  final DateTime? demoRespondAt;

  bool get isIncoming => sellerId == AuctionConstants.mySellerId;
  bool get isOutgoing => buyerId == AuctionConstants.meId;
  bool get isActive => status.isActive;

  /// السعر المتفق عليه عند القبول، وإلا آخر مبلغ مطروح للنقاش.
  double get dealAmount => agreedAmount ?? counterAmount ?? amount;

  double get discountPercent => askingPrice <= 0
      ? 0
      : ((1 - dealAmount / askingPrice) * 100).clamp(0, 100).toDouble();

  bool get iCountered => counterById == AuctionConstants.meId ||
      counterById == AuctionConstants.mySellerId;

  /// هل الدور عليّ للرد؟ (الطرف الذي لم يقدّم آخر عرض مقابل)
  bool get awaitingMe {
    if (!isActive) return false;
    if (status == OfferStatus.countered) {
      return isIncoming
          ? counterById == AuctionConstants.meId ? false : true
          : counterById != AuctionConstants.meId;
    }
    return isIncoming; // عرض جديد وصلني كبائع
  }

  Offer copyWith({
    OfferStatus? status,
    double? counterAmount,
    String? counterById,
    String? counterNote,
    double? agreedAmount,
    String? orderId,
    DateTime? expiresAt,
    DateTime? demoRespondAt,
    bool clearDemoRespond = false,
  }) =>
      Offer(
        id: id,
        listingId: listingId,
        listingTitle: listingTitle,
        artIcon: artIcon,
        artSeed: artSeed,
        askingPrice: askingPrice,
        sellerId: sellerId,
        sellerName: sellerName,
        buyerId: buyerId,
        buyerName: buyerName,
        amount: amount,
        message: message,
        createdAt: createdAt,
        expiresAt: expiresAt ?? this.expiresAt,
        status: status ?? this.status,
        counterAmount: counterAmount ?? this.counterAmount,
        counterById: counterById ?? this.counterById,
        counterNote: counterNote ?? this.counterNote,
        agreedAmount: agreedAmount ?? this.agreedAmount,
        orderId: orderId ?? this.orderId,
        isDemo: isDemo,
        demoRespondAt:
            clearDemoRespond ? null : (demoRespondAt ?? this.demoRespondAt),
      );
}

enum AuctionAlertKind { outbid, won, extended, lost, offerAccepted, offerCountered }

class AuctionAlert {
  const AuctionAlert({
    required this.kind,
    required this.title,
    required this.message,
    this.auctionId,
    this.offerId,
  });

  final AuctionAlertKind kind;
  final String title;
  final String message;
  final String? auctionId;
  final String? offerId;
}
