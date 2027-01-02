import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../theme/shop_theme.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';

/// جذر التطبيق: ShopScope ⇐ MaterialApp بثيمي المتجر ⇐ RTL صريح
/// (بدون حزم локализации إضافية) ⇐ هيكل التبويبات.
class ShopApp extends StatelessWidget {
  const ShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShopScope(
      child: Builder(
        builder: (context) {
          final services = ShopScope.of(context);
          return ValueListenableBuilder<ThemeMode>(
            valueListenable: services.themeMode,
            builder: (context, mode, _) => MaterialApp(
              title: 'سوق SetRise',
              debugShowCheckedModeBanner: false,
              theme: ShopTheme.light(),
              darkTheme: ShopTheme.dark(),
              themeMode: mode,
              scrollBehavior: const _ShopScrollBehavior(),
              builder: (context, child) => Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              ),
              home: const ShopAppShell(),
            ),
          );
        },
      ),
    );
  }
}

/// سحب بالفأرة أيضًا (ويب/سطح مكتب) — سلوك تمرير موحّد للمتجر.
class _ShopScrollBehavior extends MaterialScrollBehavior {
  const _ShopScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class _Destination {
  const _Destination(this.icon, this.activeIcon, this.label);
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// هيكل التبويبات: IndexedStack يحفظ حالة/تمرير كل تبويب، شريط سفلي
/// بهندسة أيقونة ثابتة 24 وهدف لمس ≥44، شارة سلة حية، إخفاء صريح عند
/// الكيبورد، وreselect للرئيسية = عودة لأعلى القائمة.
class ShopAppShell extends StatefulWidget {
  const ShopAppShell({super.key});

  @override
  State<ShopAppShell> createState() => _ShopAppShellState();
}

class _ShopAppShellState extends State<ShopAppShell> {
  static const _destinations = [
    _Destination(Icons.storefront_outlined, Icons.storefront_rounded, 'الرئيسية'),
    _Destination(Icons.shopping_cart_outlined, Icons.shopping_cart_rounded, 'السلة'),
    _Destination(Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'طلباتي'),
  ];

  int _index = 0;
  final ValueNotifier<int> _homeReselect = ValueNotifier<int>(0);

  @override
  void dispose() {
    _homeReselect.dispose();
    super.dispose();
  }

  void _select(int i) {
    if (i == _index) {
      if (i == 0) _homeReselect.value++; // إعادة النقر ⇐ لأعلى الرئيسية
      return;
    }
    ShopHaptics.select();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final services = ShopScope.of(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onOpenCart: () => _select(1),
            reselectSignal: _homeReselect,
          ),
          CartScreen(onBrowse: () => _select(0)),
          OrdersScreen(onBrowse: () => _select(0)),
        ],
      ),
      bottomNavigationBar: AnimatedSize(
        duration: ShopMotion.d(context, ShopMotion.micro),
        curve: ShopMotion.enter,
        alignment: Alignment.topCenter,
        child: keyboardOpen
            ? const SizedBox(width: double.infinity)
            : Container(
                decoration: BoxDecoration(
                  color: p.surface,
                  border: Border(top: BorderSide(color: p.outline)),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: 64,
                    child: Row(
                      children: [
                        for (var i = 0; i < _destinations.length; i++)
                          _NavItem(
                            destination: _destinations[i],
                            selected: _index == i,
                            cart: i == 1 ? services.cart : null,
                            onTap: () => _select(i),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    this.cart,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;
  final CartService? cart;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final micro = ShopMotion.d(context, ShopMotion.micro);

    Widget icon = AnimatedSwitcher(
      duration: micro,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: Icon(
        selected ? destination.activeIcon : destination.icon,
        key: ValueKey(selected),
        size: 24,
        color: selected ? p.brand : p.inkTertiary,
      ),
    );

    if (cart != null) {
      icon = ListenableBuilder(
        listenable: cart!,
        builder: (context, _) {
          final count = cart!.badgeCount;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Center(child: icon),
              if (count > 0)
                PositionedDirectional(
                  top: -3,
                  end: -5,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(count),
                    tween: Tween(begin: 0.6, end: 1),
                    duration: ShopMotion.d(context, ShopMotion.standard),
                    curve: ShopMotion.pop,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: p.deal,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.surface, width: 1.5),
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 9,
                          height: 1.3,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );
    }

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: destination.label,
        child: ExcludeSemantics(
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // مؤشر علوي محجوز الارتفاع دائمًا — لا قفز تخطيط.
                AnimatedContainer(
                  duration: micro,
                  curve: ShopMotion.enter,
                  width: selected ? 24 : 0,
                  height: 3,
                  decoration: BoxDecoration(
                    color: p.brand,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(width: 26, height: 26, child: icon),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: micro,
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        color: selected ? p.ink : p.inkTertiary,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                  child: Text(destination.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
