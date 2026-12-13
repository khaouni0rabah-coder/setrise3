import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/live/controllers/coin_controller.dart';
import 'package:setrise/features/live/controllers/gift_controller.dart';
import 'package:setrise/features/live/controllers/group_gift_controller.dart';
import 'package:setrise/features/live/models/gift_model.dart';
import 'package:setrise/features/live/models/group_gift_model.dart';

void main() {
  group('preview economy safety', () {
    test('preview coin balance cannot be spent or topped up locally', () {
      final coins = CoinController();
      final originalBalance = coins.balance;

      expect(coins.isPreviewBalance, isTrue);
      expect(coins.spendCoins(10), isFalse);
      expect(coins.balance, originalBalance);
      expect(() => coins.addCoins(10), throwsUnsupportedError);
      expect(coins.balance, originalBalance);
      coins.dispose();
    });

    test('preview gift controller cannot deduct coins or record a gift', () {
      final gifts = GiftController();
      const gift = GiftModel(
        id: 'preview-gift',
        name: 'Rose',
        animationEmoji: '🌹',
        coinValue: 10,
      );
      final originalBalance = gifts.balance;

      expect(gifts.isPreviewData, isTrue);
      expect(() => gifts.sendGift(gift), throwsUnsupportedError);
      expect(gifts.balance, originalBalance);
      gifts.dispose();
    });

    test('group gift contribution is not accepted locally', () {
      final controller = GroupGiftController();
      final gift = GroupGiftModel(
        id: 'preview-group-gift',
        giftName: 'Car',
        totalCost: 100,
        currentContributors: 1,
        requiredContributors: 5,
      );
      controller.startGroupGift(gift);

      expect(controller.isPreviewData, isTrue);
      expect(() => controller.contribute(), throwsUnsupportedError);
      expect(gift.currentContributors, 1);
      expect(gift.isCompleted, isFalse);
      controller.dispose();
    });
  });
}
