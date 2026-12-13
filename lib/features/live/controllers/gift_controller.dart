import 'package:flutter/material.dart';
import '../models/gift_model.dart';
import '../data/mock_coins.dart';

/// Preview-only gift state. A gift must not be deducted or recorded locally
/// as if a server had accepted it.
class GiftController extends ChangeNotifier {
  final int _balance = mockUserCoins;
  int get balance => _balance;
  bool get isPreviewData => true;

  void sendGift(GiftModel gift) {
    if (gift.coinValue <= 0) {
      throw ArgumentError.value(gift.coinValue, 'gift.coinValue');
    }
    throw UnsupportedError(
      'خدمة الهدايا غير متصلة. لم يتم إرسال الهدية أو خصم العملات.',
    );
  }
}
