import 'package:flutter/material.dart';

/// ثوابت المحفظة التجريبية — معلنة بصدق في الواجهة.
/// العمولة تُخصم من أرباح البائع قبل قيدها، والسحب محدود بالأرباح
/// غير المسحوبة وبالرصيد الفعلي معًا (لا سحب لأرباح صُرفت في الشراء).
abstract final class WalletConstants {
  static const double openingBalance = 450;
  static const double minTopup = 50;
  static const double maxTopup = 5000;
  static const List<double> topupPresets = [100, 200, 500, 1000];
  static const double minWithdraw = 100;
  static const double commissionRate = 0.05; // 5% عمولة المنصة
  static const double withdrawFee = 0; // سحب مجاني في النسخة التجريبية
}

enum WalletTxnKind { topup, payment, refund, earning, withdrawal, adjustment }

extension WalletTxnKindX on WalletTxnKind {
  String get label => switch (this) {
        WalletTxnKind.topup => 'شحن رصيد',
        WalletTxnKind.payment => 'دفع طلب',
        WalletTxnKind.refund => 'استرداد',
        WalletTxnKind.earning => 'أرباح بيع',
        WalletTxnKind.withdrawal => 'سحب أرباح',
        WalletTxnKind.adjustment => 'تسوية',
      };

  IconData get icon => switch (this) {
        WalletTxnKind.topup => Icons.add_card_rounded,
        WalletTxnKind.payment => Icons.shopping_bag_rounded,
        WalletTxnKind.refund => Icons.assignment_return_rounded,
        WalletTxnKind.earning => Icons.trending_up_rounded,
        WalletTxnKind.withdrawal => Icons.account_balance_rounded,
        WalletTxnKind.adjustment => Icons.tune_rounded,
      };
}

/// حركة واحدة في دفتر المحفظة — amount بإشارة (+ داخل / − خارج)،
/// وbalanceAfter لقطة الرصيد بعدها ليُقرأ الكشف كدفتر حقيقي.
class WalletTxn {
  const WalletTxn({
    required this.id,
    required this.kind,
    required this.amount,
    required this.balanceAfter,
    required this.title,
    required this.createdAt,
    this.note,
    this.referenceId,
    this.gross,
    this.commission,
    this.methodLabel,
  });

  final String id;
  final WalletTxnKind kind;
  final double amount;
  final double balanceAfter;
  final String title;
  final DateTime createdAt;
  final String? note;
  final String? referenceId; // رقم الطلب المرتبط إن وجد
  final double? gross; // لأرباح البيع: الإجمالي قبل العمولة
  final double? commission;
  final String? methodLabel;

  bool get isIncoming => amount >= 0;
}

enum TopupResult { success, belowMin, aboveMax }

enum WithdrawResult { success, notSeller, belowMin, exceedsAvailable }
