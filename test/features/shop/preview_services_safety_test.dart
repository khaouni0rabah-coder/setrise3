import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/shop/controllers/wishlist_controller.dart';
import 'package:setrise/features/shop/data/mock_auctions.dart';
import 'package:setrise/features/shop/models/product_model.dart';
import 'package:setrise/features/shop/services/auction_service.dart';
import 'package:setrise/features/shop/services/payment_service.dart';

void main() {
  group('shop preview safety', () {
    test('auction service never accepts a local fixture bid', () async {
      final service = AuctionService();
      final auction = mockAuctions.first;
      final originalBid = auction.currentBid;

      await expectLater(
        service.placeBid(
          auctionId: auction.id,
          bidderId: 'test-user',
          amount: originalBid + 10,
        ),
        throwsUnsupportedError,
      );
      expect(auction.currentBid, originalBid);
    });

    test('payment service never reports a demo payment as successful', () async {
      final service = PaymentService();
      await expectLater(
        service.processPayment(method: 'card', amount: 10),
        throwsUnsupportedError,
      );
    });

    test('wishlist controller toggles a product in shared local state', () {
      final wishlist = WishlistController();
      wishlist.clear();
      final product = ProductModel(
        id: 'wishlist-test-item',
        name: 'Test product',
        description: 'Unit test item',
        price: 10,
        images: const [],
        category: 'test',
        sellerId: 'seller',
        sellerName: 'Seller',
      );

      wishlist.toggle(product);
      expect(wishlist.isInWishlist(product.id), isTrue);
      expect(wishlist.size, 1);

      wishlist.toggle(product);
      expect(wishlist.isInWishlist(product.id), isFalse);
      expect(wishlist.size, 0);
    });
  });
}
