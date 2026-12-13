/// Payment provider is not configured yet.
///
/// This service deliberately fails closed: it must never return `true` merely
/// because a delay elapsed. Connect a certified payment gateway before
/// enabling checkout or wallet charging.
class PaymentService {
  Future<bool> processPayment({
    required String method,
    required double amount,
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'يجب أن يكون المبلغ أكبر من صفر.');
    }
    throw UnsupportedError(
      'بوابة الدفع غير متصلة. لم يتم سحب أو خصم أي مبلغ.',
    );
  }
}
