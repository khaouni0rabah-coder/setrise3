import 'package:flutter/material.dart';

import 'catalog_models.dart';

/// ثوابت التجارة — مصدر واحد للأسعار والرسوم (لا حساب رسوم داخل UI).
abstract final class ShopConstants {
  static const String currency = 'ر.س';
  static const double freeShippingThreshold = 199;
  static const double flatShipping = 15;
  static const double codFee = 10; // رسوم الدفع عند الاستلام
  static const double walletBalance = 450; // رصيد محفظة تجريبي مزروع
  static const int maxPerLine = 99;
}

/// تنسيق موحّد: أرقام جدولية، تجميع آلاف، تواريخ عربية نسبية.
abstract final class ShopFormat {
  static String price(num value) {
    final s = value.toStringAsFixed(2);
    final parts = s.split('.');
    final digits = parts[0];
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      buf.write(digits[i]);
      final remaining = digits.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) buf.write(',');
    }
    return '$buf.${parts[1]} ${ShopConstants.currency}';
  }

  static String compact(int n) {
    String trim(String v) =>
        v.endsWith('.0') ? v.substring(0, v.length - 2) : v;
    if (n >= 1000000) return '${trim((n / 1000000).toStringAsFixed(1))} مليون';
    if (n >= 1000) return '${trim((n / 1000).toStringAsFixed(1))} ألف';
    return '$n';
  }

  static String relative(DateTime date) {
    final days = DateTime.now().difference(date).inDays;
    if (days <= 0) return 'اليوم';
    if (days == 1) return 'أمس';
    if (days == 2) return 'قبل يومين';
    if (days < 7) return 'قبل $days أيام';
    if (days < 14) return 'قبل أسبوع';
    if (days < 30) return 'قبل ${(days / 7).floor()} أسابيع';
    if (days < 60) return 'قبل شهر';
    if (days < 365) return 'قبل ${(days / 30).floor()} أشهر';
    return 'قبل أكثر من سنة';
  }

  static String date(DateTime d) =>
      '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
}

class CartLine {
  const CartLine({
    required this.id,
    required this.product,
    required this.options,
    required this.quantity,
    this.selected = true,
  });

  final String id;
  final Product product;
  final Map<String, String> options; // groupId → optionId
  final int quantity;
  final bool selected;

  double get unitPrice {
    var delta = 0.0;
    for (final group in product.variantGroups) {
      final chosen = options[group.id];
      if (chosen == null) continue;
      for (final option in group.options) {
        if (option.id == chosen) delta += option.priceDelta;
      }
    }
    return product.price + delta;
  }

  String get variantLabel {
    final labels = <String>[];
    for (final group in product.variantGroups) {
      final chosen = options[group.id];
      if (chosen == null) continue;
      for (final option in group.options) {
        if (option.id == chosen) labels.add(option.label);
      }
    }
    return labels.join('، ');
  }

  double get lineTotal => unitPrice * quantity;

  double get lineSavings {
    final was = product.compareAtPrice;
    if (was == null || was <= product.price) return 0;
    return (was - product.price) * quantity;
  }

  CartLine copyWith({int? quantity, bool? selected}) => CartLine(
        id: id,
        product: product,
        options: options,
        quantity: quantity ?? this.quantity,
        selected: selected ?? this.selected,
      );
}

enum CouponKind { percent, fixed, freeShipping }

class Coupon {
  const Coupon({
    required this.code,
    required this.kind,
    required this.value,
    required this.minSubtotal,
    required this.description,
    this.maxDiscount,
    this.expiresAt,
  });

  final String code;
  final CouponKind kind;
  final double value;
  final double minSubtotal;
  final String description;
  final double? maxDiscount;
  final DateTime? expiresAt;

  bool get expired =>
      expiresAt != null && DateTime.now().isAfter(expiresAt!);

  /// حساب صريح بأنواع double خالصة — خلط حدود int مع قيم double
  /// في clamp يُنتج num ويرفضه المترجم؛ المقارنات المباشرة أأمن وأوضح.
  double discountFor(double subtotal) {
    if (expired || subtotal < minSubtotal) return 0;
    switch (kind) {
      case CouponKind.percent:
        final raw = subtotal * value / 100;
        final cap = maxDiscount;
        if (cap == null) return raw;
        return raw < cap ? raw : cap;
      case CouponKind.fixed:
        return value < subtotal ? value : subtotal;
      case CouponKind.freeShipping:
        return 0;
    }
  }
}

class Address {
  const Address({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.city,
    required this.district,
    required this.street,
    this.details = '',
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String fullName;
  final String phone;
  final String city;
  final String district;
  final String street;
  final String details;
  final bool isDefault;

  String get formatted => '$city، $district، $street';

  Map<String, String> validate() {
    final errors = <String, String>{};
    if (fullName.trim().length < 3) {
      errors['fullName'] = 'أدخل الاسم الكامل';
    }
    if (!RegExp(r'^05\d{8}$').hasMatch(phone.trim())) {
      errors['phone'] = 'رقم يبدأ بـ 05 ومكوّن من 10 أرقام';
    }
    if (city.trim().isEmpty) errors['city'] = 'أدخل المدينة';
    if (district.trim().isEmpty) errors['district'] = 'أدخل الحي';
    if (street.trim().isEmpty) errors['street'] = 'أدخل الشارع';
    return errors;
  }

  Address copyWith({
    String? label,
    String? fullName,
    String? phone,
    String? city,
    String? district,
    String? street,
    String? details,
    bool? isDefault,
  }) =>
      Address(
        id: id,
        label: label ?? this.label,
        fullName: fullName ?? this.fullName,
        phone: phone ?? this.phone,
        city: city ?? this.city,
        district: district ?? this.district,
        street: street ?? this.street,
        details: details ?? this.details,
        isDefault: isDefault ?? this.isDefault,
      );
}

enum PaymentMethod { cod, card, wallet }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
        PaymentMethod.cod => 'الدفع عند الاستلام',
        PaymentMethod.card => 'بطاقة مدى / ائتمانية',
        PaymentMethod.wallet => 'محفظة SetRise',
      };

  String get tagline => switch (this) {
        PaymentMethod.cod => 'ادفع نقدًا أو بالشبكة عند وصول طلبك',
        PaymentMethod.card => 'مدى، فيزا، ماستركارد — دفع آمن ومشفّر',
        PaymentMethod.wallet =>
          'الرصيد المتاح: ${ShopFormat.price(ShopConstants.walletBalance)}',
      };

  IconData get icon => switch (this) {
        PaymentMethod.cod => Icons.local_shipping_rounded,
        PaymentMethod.card => Icons.credit_card_rounded,
        PaymentMethod.wallet => Icons.account_balance_wallet_rounded,
      };
}

enum OrderStatus { confirmed, packed, shipped, outForDelivery, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.confirmed => 'تم تأكيد الطلب',
        OrderStatus.packed => 'قيد التجهيز',
        OrderStatus.shipped => 'تم الشحن',
        OrderStatus.outForDelivery => 'خرج للتوصيل',
        OrderStatus.delivered => 'تم التسليم',
        OrderStatus.cancelled => 'ملغي',
      };

  IconData get icon => switch (this) {
        OrderStatus.confirmed => Icons.check_circle_rounded,
        OrderStatus.packed => Icons.inventory_2_rounded,
        OrderStatus.shipped => Icons.local_shipping_rounded,
        OrderStatus.outForDelivery => Icons.delivery_dining_rounded,
        OrderStatus.delivered => Icons.task_alt_rounded,
        OrderStatus.cancelled => Icons.cancel_rounded,
      };

  int get step => switch (this) {
        OrderStatus.confirmed => 0,
        OrderStatus.packed => 1,
        OrderStatus.shipped => 2,
        OrderStatus.outForDelivery => 3,
        OrderStatus.delivered => 4,
        OrderStatus.cancelled => -1,
      };
}

class OrderLine {
  const OrderLine({
    required this.productId,
    required this.title,
    required this.variantLabel,
    required this.quantity,
    required this.unitPrice,
    required this.artIcon,
    required this.artSeed,
  });

  final String productId;
  final String title;
  final String variantLabel;
  final int quantity;
  final double unitPrice;
  final IconData artIcon;
  final int artSeed;

  double get total => unitPrice * quantity;
}

class ShopOrder {
  const ShopOrder({
    required this.id,
    required this.lines,
    required this.address,
    required this.paymentMethod,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.codFee,
    required this.total,
    required this.placedAt,
    required this.paid,
    required this.etaDays,
    this.couponCode,
    this.status = OrderStatus.confirmed,
  });

  final String id;
  final List<OrderLine> lines;
  final Address address;
  final PaymentMethod paymentMethod;
  final double subtotal;
  final double discount;
  final double shipping;
  final double codFee;
  final double total;
  final DateTime placedAt;
  final bool paid; // COD ⇒ false حتى التسليم — صدق الحالة
  final int etaDays;
  final String? couponCode;
  final OrderStatus status;

  bool get isCod => paymentMethod == PaymentMethod.cod;
  DateTime get estimatedDelivery => placedAt.add(Duration(days: etaDays));
  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);

  ShopOrder copyWith({OrderStatus? status}) => ShopOrder(
        id: id,
        lines: lines,
        address: address,
        paymentMethod: paymentMethod,
        subtotal: subtotal,
        discount: discount,
        shipping: shipping,
        codFee: codFee,
        total: total,
        placedAt: placedAt,
        paid: paid,
        etaDays: etaDays,
        couponCode: couponCode,
        status: status ?? this.status,
      );
}

class ShopFilters {
  const ShopFilters({
    this.freeShippingOnly = false,
    this.codOnly = false,
    this.dealsOnly = false,
    this.minRating,
    this.priceMin,
    this.priceMax,
  });

  final bool freeShippingOnly;
  final bool codOnly;
  final bool dealsOnly;
  final double? minRating;
  final double? priceMin;
  final double? priceMax;

  bool get isActive => activeCount > 0;

  int get activeCount {
    var n = 0;
    if (freeShippingOnly) n++;
    if (codOnly) n++;
    if (dealsOnly) n++;
    if (minRating != null) n++;
    if (priceMin != null || priceMax != null) n++;
    return n;
  }

  ShopFilters copyWith({
    bool? freeShippingOnly,
    bool? codOnly,
    bool? dealsOnly,
    double? minRating,
    double? priceMin,
    double? priceMax,
    bool clearRating = false,
    bool clearPrice = false,
  }) =>
      ShopFilters(
        freeShippingOnly: freeShippingOnly ?? this.freeShippingOnly,
        codOnly: codOnly ?? this.codOnly,
        dealsOnly: dealsOnly ?? this.dealsOnly,
        minRating: clearRating ? null : (minRating ?? this.minRating),
        priceMin: clearPrice ? null : (priceMin ?? this.priceMin),
        priceMax: clearPrice ? null : (priceMax ?? this.priceMax),
      );
}

class CartTotals {
  const CartTotals({
    required this.itemCount,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.codFee,
    required this.total,
    required this.savings,
  });

  final int itemCount;
  final double subtotal;
  final double discount;
  final double shipping;
  final double codFee;
  final double total;
  final double savings; // توفير المقارنة + الكوبون

  static const CartTotals zero = CartTotals(
    itemCount: 0,
    subtotal: 0,
    discount: 0,
    shipping: 0,
    codFee: 0,
    total: 0,
    savings: 0,
  );
}
