/// Wallet transfers require an authenticated wallet backend.
/// Never report success or alter a demo balance locally.
class WalletTransferService {
  Future<bool> transfer(String toUserId, int amount) async {
    if (toUserId.trim().isEmpty) {
      throw ArgumentError.value(toUserId, 'toUserId', 'معرّف المستلم مطلوب.');
    }
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'يجب أن يكون المبلغ أكبر من صفر.');
    }
    throw UnsupportedError(
      'تحويل العملات غير متصل بخدمة محفظة موثّقة. لم يتم تحويل أي رصيد.',
    );
  }
}
