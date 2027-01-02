import 'package:flutter/material.dart';

import 'controllers/checkout_controller.dart';
import 'services/auction_service.dart';
import 'services/cart_service.dart';
import 'services/market_service.dart';
import 'services/shop_service.dart';
import 'services/user_prefs_service.dart';
import 'services/wallet_service.dart';

/// حقن تبعيات السوق: مالك واحد لكل الخدمات، وترتيب إنشاء يفك الدورة:
/// السلة → المحفظة → الدفع → الماركت → ربط المحفظة → المزاد.
/// التحرير بالعكس تمامًا حتى تُفك المراقبات قبل تحرير أصحابها.
class ShopServices {
  ShopServices({
    required this.prefs,
    required this.shop,
    required this.cart,
    required this.checkout,
    required this.market,
    required this.wallet,
    required this.auction,
  });

  final UserPrefsService prefs;
  final ShopService shop;
  final CartService cart;
  final CheckoutController checkout;
  final MarketService market;
  final WalletService wallet;
  final AuctionService auction;

  ValueNotifier<ThemeMode> get themeMode => prefs.themeMode;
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
    final prefs = UserPrefsService();
    final shop = ShopService();
    final cart = CartService(shop);
    final wallet = WalletService(cart);
    final checkout = CheckoutController(cart, shop, wallet);
    final market = MarketService(cart, checkout);
    wallet.bind(checkout: checkout, market: market);
    final auction = AuctionService(market, checkout);
    _services = ShopServices(
      prefs: prefs,
      shop: shop,
      cart: cart,
      checkout: checkout,
      market: market,
      wallet: wallet,
      auction: auction,
    );
  }

  @override
  void dispose() {
    _services.auction.dispose();
    _services.market.dispose();
    _services.wallet.dispose();
    _services.checkout.dispose();
    _services.cart.dispose();
    _services.shop.dispose();
    _services.prefs.dispose();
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
