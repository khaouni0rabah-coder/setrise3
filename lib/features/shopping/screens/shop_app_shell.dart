import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../theme/shop_theme.dart';
import 'account_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'role_gate_screen.dart';
import 'search_screen.dart';
import 'wishlist_screen.dart';

/// جذر السوق: ShopScope ⇐ MaterialApp ⇐ RTL ⇐ بوابة أول دخول
/// ("نشري ولا نبيع؟") ⇐ هيكل الخمسة تبويبات المحفوظة الحالة.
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

class ShopAppShell extends StatefulWidget {
  const ShopAppShell({super.key});

  @override
  State<ShopAppShell> createState() => _ShopAppShellState();
}

class _ShopAppShellState extends State<ShopAppShell> {
  static const _destinations = [
    _Destination(Icons.storefront_outlined, Icons.storefront_rounded, 'الرئيسية'),
    _Destination(Icons.search_rounded, Icons.search_rounded, 'البحث'),
    _Destination(Icons.favorite_border_rounded, Icons.favorite_rounded, 'المفضلة'),
    _Destination(Icons.shopping_cart_outlined, Icons.shopping_cart_rounded, 'السلة'),
    _Destination(Icons.person_outline_rounded, Icons.person_rounded, 'حسابي'),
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
      if (i == 0) _homeReselect.value++;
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

    return ListenableBuilder(
      listenable: services.market,
      builder: (context, _) {
        // بوابة أول دخول: لا تبويبات ولا محتوى قبل اختيار الدور.
        if (!services.market.onboarded) {
          return const Scaffold(body: RoleGateScreen());
        }

        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              HomeScreen(
                onOpenCart: () => _select(3),
                reselectSignal: _homeReselect,
              ),
              const SearchScreen(),
              WishlistScreen(onBrowse: () => _select(0)),
              CartScreen(onBrowse: () => _select(0)),
              AccountScreen(
                onOpenWishlist: () => _select(2),
                onOpenCart: () => _select(3),
              ),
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
                            for (var i = 0;
                                i < _destinations.length;
                                i++)
                              _NavItem(
                                destination: _destinations[i],
                                selected: _index == i,
                                badgeListenable: switch (i) {
                                  2 => services.shop,
                                  3 => services.cart,
                                  _ => null,
                                },
                                badgeCount: switch (i) {
                                  2 => () => services.shop.wishlistCount,
                                  3 => () => services.cart.badgeCount,
                                  _ => null,
                                },
                                onTap: () => _select(i),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    this.badgeListenable,
    this.badgeCount,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;
  final Listenable? badgeListenable;
  final int Function()? badgeCount;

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

    if (badgeListenable != null && badgeCount != null) {
      icon = ListenableBuilder(
        listenable: badgeListenable!,
        builder: (context, _) {
          final count = badgeCount!();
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
                    duration:
                        ShopMotion.d(context, ShopMotion.standard),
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
                        border:
                            Border.all(color: p.surface, width: 1.5),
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
                  style:
                      Theme.of(context).textTheme.labelSmall!.copyWith(
                            color: selected ? p.ink : p.inkTertiary,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
