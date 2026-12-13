import '../models/auction_model.dart';
import '../data/mock_auctions.dart';

/// Auction listings are demo fixtures until an authenticated auction backend
/// is configured. Bids must never be accepted only in local memory.
class AuctionService {
  Future<List<AuctionModel>> fetchAuctions() async =>
      List<AuctionModel>.from(mockAuctions);

  Future<AuctionModel?> fetchAuctionById(String id) async {
    for (final auction in mockAuctions) {
      if (auction.id == id) return auction;
    }
    return null;
  }

  Future<bool> placeBid({
    required String auctionId,
    required String bidderId,
    required double amount,
  }) async {
    if (auctionId.trim().isEmpty || bidderId.trim().isEmpty) {
      throw ArgumentError('معرّف المزاد والمزايد مطلوبان.');
    }
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'قيمة المزايدة غير صالحة.');
    }
    throw UnsupportedError(
      'المزايدات غير متصلة بخادم مزادات موثّق. لم يتم قبول المزايدة أو تغيير السعر.',
    );
  }

  Future<List<AuctionModel>> fetchActiveAuctions() async =>
      mockAuctions.where((auction) => auction.isActive).toList();
}
