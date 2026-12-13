import '../models/gift_card_model.dart';

/// Gift-card fulfillment is disabled until a payment gateway and issuer API
/// are configured. A locally generated code is not a valid gift card.
class GiftCardService {
  List<double> get availableValues => const <double>[50, 100, 200, 500];
  List<GiftCardModel> get purchasedCards => const <GiftCardModel>[];
  double get totalPurchased => 0;

  Future<String> purchase(double amount, String email) async {
    if (!availableValues.contains(amount)) {
      throw ArgumentError.value(amount, 'amount', 'قيمة البطاقة غير مدعومة.');
    }
    final normalizedEmail = email.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalizedEmail)) {
      throw ArgumentError.value(email, 'email', 'أدخل بريداً إلكترونياً صحيحاً.');
    }
    throw UnsupportedError(
      'إصدار بطاقات الهدايا غير متصل بمزود دفع ومصدر بطاقات. لم يتم إنشاء كود أو خصم أي مبلغ.',
    );
  }
}
