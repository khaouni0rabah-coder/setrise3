import 'package:flutter/material.dart';

import 'controllers/checkout_controller.dart';
import 'services/cart_service.dart';
import 'services/shop_service.dart';

/// حقن تبعيات المتجر: مالك واحد لكل الخدمات والمتحكمات، دورة حياة
/// واحدة تُنشئ وتُحرّر بالترتيب الصحيح. أيroute فوق MaterialApp يرى
/// نفس نسخة السلة — العداد والإجماليات مصدر حقيقة واحد عبر التطبيق.
class ShopServices {
  ShopServices({
    required this.shop,
    required this.cart,
    required this.checkout,
    required this.themeMode,
  });

  final ShopService shop;
  final CartService cart;
  final CheckoutController checkout;
  final ValueNotifier<ThemeMode> themeMode;
}

class ShopScope extends StatefulWidget {
  const ShopScope({super.key, required this.child});

  final Widget child;

  static ShopServices of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<_ShopScopeInherited>();
    assert(inherited != null,
        'ShopScope غير موجود فوق هذا السياق — لفّ التطبيق بـ ShopScope.');
    return inherited!.services;
  }

  @override
  State<ShopScope> createState() => _ShopScopeState();
}

class _ShopScopeState extends State<ShopScope> {
  late final ShopServices _services;

  @override
  void initState() {
    super.initState();
    final shop = ShopService();
    final cart = CartService(shop);
    _services = ShopServices(
      shop: shop,
      cart: cart,
      checkout: CheckoutController(cart, shop),
      themeMode: ValueNotifier<ThemeMode>(ThemeMode.system),
    );
  }

  @override
  void dispose() {
    _services.checkout.dispose();
    _services.cart.dispose();
    _services.shop.dispose();
    _services.themeMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ShopScopeInherited(
      services: _services,
      child: widget.child,
    );
  }
}

class _ShopScopeInherited extends InheritedWidget {
  const _ShopScopeInherited({
    required this.services,
    required super.child,
  });

  final ShopServices services;

  @override
  bool updateShouldNotify(_ShopScopeInherited oldWidget) =>
      services != oldWidget.services;
}
