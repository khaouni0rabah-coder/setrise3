import 'package:flutter/material.dart';
import '../data/mock_coins.dart';

/// Preview-only wallet state. Real coin changes require an authenticated
/// wallet backend and a verified payment/ledger transaction.
class CoinController extends ChangeNotifier {
  final int _balance = mockUserCoins;

  int get balance => _balance;
  bool get isPreviewBalance => true;

  void addCoins(int amount) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'قيمة العملات غير صالحة.');
    }
    throw UnsupportedError(
      'رصيد العملات تجريبي؛ شراء العملات غير متصل بمزود دفع.',
    );
  }

  /// Always returns false until the server confirms a ledger debit.
  bool spendCoins(int amount) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'قيمة العملات غير صالحة.');
    }
    return false;
  }
}
