import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import 'shop_service.dart';

enum AddResult { added, merged, cappedAtStock, outOfStock }

enum CouponResult { applied, notFound, expired, belowMinimum, emptyCart }

class _RemovedEntry {
  const _RemovedEntry(this.line, this.index);
  final CartLine line;
  final int index;
}

/// سلة واحدة = مصدر حقيقة واحد للعداد والإجماليات ورسوم COD.
/// تفتح مزروعة بخطين حتى تكون التجربة حية من أول إطار.
class CartService extends ChangeNotifier {
  CartService(this._shop) {
    _seedCart();
  }

  final ShopService _shop;
  final List<CartLine> _lines = [];
  List<_RemovedEntry>? _undoSnapshot;
  Coupon? _coupon;
  PaymentMethod _paymentMethod = PaymentMethod.cod; // COD افتراضيًا — طلب صريح

  void _seedCart() {
    final headphones = _shop.byIdSync('p01');
    final bottle = _shop.byIdSync('p19');
    if (headphones != null) {
      add(headphones, options: const {'color': 'أسود'});
    }
    if (bottle != null) {
      add(bottle, options: const {'color': 'أخضر'}, quantity: 2);
    }
    _undoSnapshot = null;
  }

  List<CartLine> get lines => UnmodifiableListView(_lines);
  List<CartLine> get selectedLines =>
      UnmodifiableListView(_lines.where((l) => l.selected).toList());
  bool get isEmpty => _lines.isEmpty;
  int get badgeCount => _lines.fold(0, (s, l) => s + l.quantity);
  bool get allSelected => _lines.isNotEmpty && _lines.every((l) => l.selected);
  int get selectedCount => _lines.where((l) => l.selected).length;
  Coupon? get coupon => _coupon;
  PaymentMethod get paymentMethod => _paymentMethod;
  bool get hasUndo => _undoSnapshot != null && _undoSnapshot!.isNotEmpty;

  /// هل كل المنتجات المحددة تدعم الدفع عند الاستلام؟
  bool get codAvailableForSelection =>
      selectedLines.every((l) => l.product.codAvailable);

  String _lineKey(String productId, Map<String, String> options) {
    final entries = options.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return '$productId::${entries.map((e) => '${e.key}=${e.value}').join('|')}';
  }

  int _cap(Product p) => p.stock.clamp(0, ShopConstants.maxPerLine);

  AddResult add(Product product,
      {Map<String, String> options = const {}, int quantity = 1}) {
    if (product.outOfStock) return AddResult.outOfStock;
    final key = _lineKey(product.id, options);
    final index = _lines.indexWhere((l) => l.id == key);
    final cap = _cap(product);
    if (index != -1) {
      final existing = _lines[index];
      final target = existing.quantity + quantity;
      final capped = target > cap;
      _lines[index] =
          existing.copyWith(quantity: target.clamp(1, cap), selected: true);
      notifyListeners();
      return capped ? AddResult.cappedAtStock : AddResult.merged;
    }
    final capped = quantity > cap;
    _lines.add(CartLine(
      id: key,
      product: product,
      options: Map.unmodifiable(options),
      quantity: quantity.clamp(1, cap),
    ));
    notifyListeners();
    return capped ? AddResult.cappedAtStock : AddResult.added;
  }

  void setQuantity(String lineId, int quantity) {
    final index = _lines.indexWhere((l) => l.id == lineId);
    if (index == -1) return;
    final line = _lines[index];
    final cap = _cap(line.product);
    if (quantity <= 0) {
      remove(lineId);
      return;
    }
    _lines[index] = line.copyWith(quantity: quantity.clamp(1, cap));
    notifyListeners();
  }

  void remove(String lineId) {
    final index = _lines.indexWhere((l) => l.id == lineId);
    if (index == -1) return;
    _undoSnapshot = [_RemovedEntry(_lines.removeAt(index), index)];
    notifyListeners();
  }

  void removeSelected() {
    final snapshot = <_RemovedEntry>[];
    for (var i = _lines.length - 1; i >= 0; i--) {
      if (_lines[i].selected) {
        snapshot.insert(0, _RemovedEntry(_lines[i], i));
        _lines.removeAt(i);
      }
    }
    if (snapshot.isEmpty) return;
    _undoSnapshot = snapshot;
    notifyListeners();
  }

  /// تراجع حقيقي — يعيد الأسطر لمواضعها الأصلية بنفس الخيارات والكميات.
  void undoRemove() {
    final snapshot = _undoSnapshot;
    if (snapshot == null || snapshot.isEmpty) return;
    for (final entry in snapshot) {
      final at = entry.index.clamp(0, _lines.length);
      _lines.insert(at, entry.line);
    }
    _undoSnapshot = null;
    notifyListeners();
  }

  void clearUndo() {
    _undoSnapshot = null;
  }

  void toggleSelected(String lineId) {
    final index = _lines.indexWhere((l) => l.id == lineId);
    if (index == -1) return;
    _lines[index] = _lines[index].copyWith(selected: !_lines[index].selected);
    notifyListeners();
  }

  void setAllSelected(bool selected) {
    for (var i = 0; i < _lines.length; i++) {
      _lines[i] = _lines[i].copyWith(selected: selected);
    }
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    if (_paymentMethod == method) return;
    _paymentMethod = method;
    notifyListeners();
  }

  CouponResult applyCoupon(String code) {
    if (selectedLines.isEmpty) return CouponResult.emptyCart;
    final normalized = code.trim().toUpperCase();
    Coupon? found;
    for (final c in _shop.coupons) {
      if (c.code == normalized) {
        found = c;
        break;
      }
    }
    if (found == null) return CouponResult.notFound;
    if (found.expired) return CouponResult.expired;
    if (totals.subtotal < found.minSubtotal) return CouponResult.belowMinimum;
    _coupon = found;
    notifyListeners();
    return CouponResult.applied;
  }

  void removeCoupon() {
    if (_coupon == null) return;
    _coupon = null;
    notifyListeners();
  }

  bool get couponIsActive {
    final c = _coupon;
    if (c == null) return false;
    return !c.expired && totals.subtotal >= c.minSubtotal;
  }

  /// الإجماليات تُشتق دائمًا من نفس الحالة — لا عدادات زخرفية مستقلة.
  CartTotals get totals {
    final selected = selectedLines;
    if (selected.isEmpty) return CartTotals.zero;

    final itemCount = selected.fold(0, (s, l) => s + l.quantity);
    final subtotal = selected.fold(0.0, (s, l) => s + l.lineTotal);
    final compareSavings = selected.fold(0.0, (s, l) => s + l.lineSavings);

    final c = _coupon;
    final couponActive =
        c != null && !c.expired && subtotal >= c.minSubtotal;
    final discount = couponActive ? c.discountFor(subtotal) : 0.0;

    final freeByCoupon = couponActive && c.kind == CouponKind.freeShipping;
    final freeShipping = freeByCoupon ||
        subtotal >= ShopConstants.freeShippingThreshold ||
        selected.every((l) => l.product.freeShipping);
    final shipping = freeShipping ? 0.0 : ShopConstants.flatShipping;

    final codFee = _paymentMethod == PaymentMethod.cod
        ? ShopConstants.codFee
        : 0.0;

    final total =
        (subtotal - discount + shipping + codFee).clamp(0.0, double.infinity);

    return CartTotals(
      itemCount: itemCount,
      subtotal: subtotal,
      discount: discount,
      shipping: shipping,
      codFee: codFee,
      total: total,
      savings: compareSavings + discount,
    );
  }

  /// بعد شراء مؤكد: إزالة الأسطر المشتراة بلا تراجع (عملية مكتملة).
  void commitPurchase() {
    _lines.removeWhere((l) => l.selected);
    _coupon = null;
    _undoSnapshot = null;
    notifyListeners();
  }
}
