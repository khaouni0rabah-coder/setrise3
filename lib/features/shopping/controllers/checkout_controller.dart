import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/commerce_models.dart';
import '../services/cart_service.dart';
import '../services/shop_service.dart';
import '../services/wallet_service.dart';

/// متحكم إتمام الشراء: عناوين، دفع (COD افتراضي)، طلبات، وتاريخ.
/// دفع المحفظة يمر عبر WalletService داخل placeOrder — لا نجاح مُختلق،
/// والخصم يحدث قبل حجز المخزون وتفريغ السلة. الاسترداد عند الإلغاء
/// تراقبه المحفظة نفسها من حالة الطلب (مصدر واحد للحقيقة).
class CheckoutController extends ChangeNotifier {
  CheckoutController(this._cart, this._shop, this._wallet) {
    _addresses = List.of(_shop.seedAddresses);
    for (final a in _addresses) {
      if (a.isDefault) {
        _selectedAddressId = a.id;
        break;
      }
    }
    _selectedAddressId ??=
        _addresses.isNotEmpty ? _addresses.first.id : null;
  }

  final CartService _cart;
  final ShopService _shop;
  final WalletService _wallet;

  late List<Address> _addresses;
  String? _selectedAddressId;
  final List<ShopOrder> _orders = [];
  bool _placing = false;
  String? _error;
  ShopOrder? _lastOrder;
  bool _disposed = false;

  List<Address> get addresses => UnmodifiableListView(_addresses);
  List<ShopOrder> get orders => UnmodifiableListView(_orders);
  bool get placing => _placing;
  String? get error => _error;
  ShopOrder? get lastOrder => _lastOrder;
  PaymentMethod get paymentMethod => _cart.paymentMethod;

  Address? get selectedAddress {
    for (final a in _addresses) {
      if (a.id == _selectedAddressId) return a;
    }
    return null;
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  void selectAddress(String id) {
    if (_selectedAddressId == id) return;
    _selectedAddressId = id;
    _error = null;
    _safeNotify();
  }

  void setPaymentMethod(PaymentMethod method) {
    _error = null;
    _cart.setPaymentMethod(method);
    _safeNotify();
  }

  Map<String, String>? upsertAddress(Address address) {
    final errors = address.validate();
    if (errors.isNotEmpty) return errors;

    final index = _addresses.indexWhere((a) => a.id == address.id);
    if (address.isDefault) {
      _addresses = [
        for (final a in _addresses) a.copyWith(isDefault: false),
      ];
    }
    if (index == -1) {
      _addresses.add(address);
    } else {
      _addresses[index] = address;
    }
    _selectedAddressId = address.id;
    _safeNotify();
    return null;
  }

  void deleteAddress(String id) {
    _addresses.removeWhere((a) => a.id == id);
    if (_selectedAddressId == id) {
      _selectedAddressId =
          _addresses.isNotEmpty ? _addresses.first.id : null;
    }
    _safeNotify();
  }

  String? get placementError {
    if (_cart.selectedLines.isEmpty) {
      return 'اختر منتجًا واحدًا على الأقل من السلة';
    }
    final address = selectedAddress;
    if (address == null) return 'أضف عنوان التوصيل أولًا';
    if (address.validate().isNotEmpty) {
      return 'أكمل بيانات العنوان الناقصة';
    }
    if (_cart.paymentMethod == PaymentMethod.cod &&
        !_cart.codAvailableForSelection) {
      return 'بعض المنتجات المحددة لا تدعم الدفع عند الاستلام — '
          'أزلها أو اختر طريقة دفع أخرى';
    }
    if (_cart.paymentMethod == PaymentMethod.wallet &&
        _cart.totals.total > _wallet.balance) {
      return 'رصيد المحفظة لا يغطي الإجمالي — اشحن المحفظة أو اختر طريقة أخرى';
    }
    return null;
  }

  bool get canPlace => !_placing && placementError == null;

  Future<ShopOrder?> placeOrder() async {
    if (_placing) return null;
    final blocked = placementError;
    if (blocked != null) {
      _error = blocked;
      _safeNotify();
      return null;
    }

    _placing = true;
    _error = null;
    _safeNotify();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (_disposed) return null;

      final totals = _cart.totals;
      final address = selectedAddress!;
      final method = _cart.paymentMethod;
      final selected = _cart.selectedLines;

      var etaDays = 0;
      final orderLines = <OrderLine>[];
      for (final line in selected) {
        orderLines.add(OrderLine(
          productId: line.product.id,
          title: line.product.title,
          variantLabel: line.variantLabel,
          quantity: line.quantity,
          unitPrice: line.unitPrice,
          artIcon: line.product.artIcon,
          artSeed: line.product.artSeed,
        ));
        if (line.product.shipsInDays > etaDays) {
          etaDays = line.product.shipsInDays;
        }
      }

      final orderId =
          'SR-${DateTime.now().millisecondsSinceEpoch % 100000000}';

      // خصم المحفظة أولًا — إن فشل لا نحجز مخزونًا ولا نفرّغ السلة.
      if (method == PaymentMethod.wallet) {
        final ok = _wallet.pay(totals.total, orderId: orderId);
        if (!ok) {
          _error = 'رصيد المحفظة غير كافٍ لحظة الدفع — اشحن ثم حاول مجددًا.';
          return null;
        }
      }

      final order = ShopOrder(
        id: orderId,
        lines: List.unmodifiable(orderLines),
        address: address,
        paymentMethod: method,
        subtotal: totals.subtotal,
        discount: totals.discount,
        shipping: totals.shipping,
        codFee: totals.codFee,
        total: totals.total,
        placedAt: DateTime.now(),
        paid: method != PaymentMethod.cod,
        etaDays: etaDays + 2,
        couponCode: _cart.couponIsActive ? _cart.coupon?.code : null,
      );

      for (final line in selected) {
        _shop.reserveStock(line.product.id, line.quantity);
      }
      _orders.insert(0, order);
      _lastOrder = order;
      _cart.commitPurchase();
      return order;
    } catch (_) {
      if (!_disposed) {
        _error = 'حدث خطأ أثناء إنشاء الطلب. لم يتم خصم أي مبلغ — حاول مجددًا.';
      }
      return null;
    } finally {
      if (!_disposed) {
        _placing = false;
        _safeNotify();
      }
    }
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    _safeNotify();
  }

  void acknowledgeOrder() {
    _lastOrder = null;
    _safeNotify();
  }

  /// إلغاء قبل الشحن فقط — المحفظة تراقب الحالة وتسترد/تعكس تلقائيًا.
  bool cancelOrder(String orderId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return false;
    final order = _orders[index];
    if (order.status != OrderStatus.confirmed &&
        order.status != OrderStatus.packed) {
      return false;
    }
    _orders[index] = order.copyWith(status: OrderStatus.cancelled);
    _safeNotify();
    return true;
  }

  int reorder(ShopOrder order) {
    var added = 0;
    for (final line in order.lines) {
      final product = _shop.byIdSync(line.productId);
      if (product == null || product.outOfStock) continue;
      final result = _cart.add(product, quantity: line.quantity);
      if (result != AddResult.outOfStock) added++;
    }
    return added;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
