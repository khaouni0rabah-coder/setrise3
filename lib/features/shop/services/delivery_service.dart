/// Delivery labels and tracking require a configured carrier integration.
/// A locally generated tracking number is not a real shipment.
class DeliveryService {
  Future<String> requestDelivery(String orderId) async {
    if (orderId.trim().isEmpty) {
      throw ArgumentError.value(orderId, 'orderId', 'رقم الطلب مطلوب.');
    }
    throw UnsupportedError(
      'خدمة شركات التوصيل غير متصلة. لم يتم إنشاء شحنة أو رقم تتبع.',
    );
  }
}
