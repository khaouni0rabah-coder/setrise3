// Orders currently come from preview fixtures. Mutations must wait for the
// authenticated commerce backend; removing an item locally is not cancellation.
import '../models/order_model.dart';
import '../data/mock_orders.dart';

class OrderService {
  Future<List<OrderModel>> fetchOrders() async => List<OrderModel>.from(mockOrders);

  Future<void> cancelOrder(String orderId) async {
    if (orderId.trim().isEmpty) {
      throw ArgumentError.value(orderId, 'orderId', 'رقم الطلب مطلوب.');
    }
    throw UnsupportedError(
      'إلغاء الطلبات غير متصل بخادم المتجر. لم يتم إلغاء أي طلب.',
    );
  }
}
