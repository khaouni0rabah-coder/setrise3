// lib/features/home/screens/main_screen.dart

import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:setrise/core/theme/aurora.dart';
import '../../setrize/screens/set_screen.dart';
import '../../news/screens/rize_feed_screen.dart';
import '../../chat/screens/inbox.dart';
import '../../profile/screens/profile_screen.dart';
import '../../alerts/screens/alerts_screen.dart';
import '../../search/screens/search_screen.dart';
import '../../post/screens/create_hub_screen.dart';
import '../../shop/screens/shop_home_screen.dart';
import '../../live_new/screens/live_discovery_screen.dart';
import '../../date/screens/date_home_screen.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/top_bar.dart';
import 'widgets/pull_down_panel.dart';
import 'widgets/filter_sheet.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  int _contentTab = 0; // 0: SetRize, 1: News, 2: Chat, 3: Profile
  bool _panelOpen = false;
  late AnimationController _panelCtrl;
  late Animation<double> _panelAnim;

  bool _isProcessing = false;

  static const _tabLabels = ['SetRize', 'News', 'Chat', 'Profile'];

  /// صفحات إضافية تُفتح من لوحة SetRize ⌄
  /// (Shop / Live / Date) — لا تُحسب ضمن _contentTab.
  static const List<String> _extraLabels = ['Shop', 'Live', 'Date'];
  static const List<Widget> _extraPages = [
    ShopHomeScreen(),
    LiveDiscoveryScreen(),
    DateHomeScreen(),
  ];

  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

  @override
  void initState() {
    super.initState();
    _panelCtrl = AnimationController(
      vsync: this,
      duration: AuroraMotion.standard,
    );
    _panelAnim = CurvedAnimation(
      parent: _panelCtrl,
      curve: AuroraMotion.standardCurve,
    );
  }

  @override
  void dispose() {
    _panelCtrl.dispose();
    super.dispose();
  }

  Future<void> _safeRun(Future<void> Function() action) async {
    if (_isProcessing || !mounted) return;
    _isProcessing = true;
    try {
      await action();
    } finally {
      _isProcessing = false;
    }
  }

  Future<void> _animatePanel(bool open) async {
    final target = open ? 1.0 : 0.0;
    if (!mounted || (_panelOpen == open && _panelCtrl.value == target)) {
      return;
    }

    // Update the semantic/open state once. AnimatedBuilder below handles
    // frame-by-frame rendering without rebuilding the whole tab navigator.
    setState(() => _panelOpen = open);

    if (MediaQuery.of(context).disableAnimations) {
      _panelCtrl.value = target;
      return;
    }

    try {
      if (open) {
        await _panelCtrl.forward();
      } else {
        await _panelCtrl.reverse();
      }
    } on TickerCanceled {
      // The route was disposed while the animation was running.
    }
  }

  Future<void> _closePanelInternal() async {
    if (!_panelOpen && _panelCtrl.value == 0) return;
    await _animatePanel(false);
  }

  void _togglePanel() {
    _safeRun(() async {
      HapticFeedback.mediumImpact();
      await _animatePanel(!_panelOpen);
    });
  }

  void _closePanel() {
    _safeRun(_closePanelInternal);
  }

  Widget _buildTabNavigator(int index) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (settings) {
        return MaterialPageRoute(builder: (context) => _getPageByIndex(index));
      },
    );
  }

  Widget _buildContent() {
    return IndexedStack(
      index: _contentTab,
      children: List.generate(4, (index) => _buildTabNavigator(index)),
    );
  }

  Widget _getPageByIndex(int index) {
    switch (index) {
      case 0:
        return const SetScreen();
      case 1:
        return const RizeFeedScreen();
      case 2:
        return const InboxScreen();
      case 3:
        return const ProfileScreen();
      default:
        return const SetScreen();
    }
  }

  Future<void> _selectTabInternal(int index) async {
    if (index < 0 || index >= _tabLabels.length || _contentTab == index) {
      return;
    }
    await _closePanelInternal();
    if (!mounted) return;
    setState(() => _contentTab = index);
    HapticFeedback.selectionClick();
  }

  void _selectTab(int index) {
    _safeRun(() => _selectTabInternal(index));
  }

  void _onNavTap(int i) {
    _safeRun(() async {
      final panelWasOpen = _panelOpen;
      await _closePanelInternal();
      if (!mounted) return;

      switch (i) {
        case 0: // Home (SetRize)
          if (_contentTab == 0) {
            if (panelWasOpen) return;
            _navigatorKeys[0].currentState?.popUntil((route) => route.isFirst);
            await _animatePanel(true);
          } else {
            await _selectTabInternal(0);
          }
          return;
        case 1: // Chat
          await _selectTabInternal(2);
          return;
        case 2: // Create (+)
          _showCreateSheet();
          return;
        case 3: // Alerts
          await Navigator.of(
            context,
            rootNavigator: true,
          ).push(CupertinoPageRoute(builder: (_) => const AlertsScreen()));
          return;
        case 4: // Profile
          await _selectTabInternal(3);
          return;
      }
    });
  }

  void _showCreateSheet() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: AuroraColors.ofContext(context).surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const CreateHubScreen(),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AuroraColors.ofContext(context).surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const FilterSheet(),
    );
  }

  Future<void> _openExtraPage(int extraIndex) async {
    if (extraIndex < 0 || extraIndex >= _extraPages.length) return;
    HapticFeedback.selectionClick();
    await Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute(builder: (_) => _extraPages[extraIndex]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: colors.background,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: WillPopScope(
        onWillPop: () async {
          if (_panelOpen) {
            _closePanel();
            return false;
          }
          final currentNavigator = _navigatorKeys[_contentTab].currentState;
          if (currentNavigator != null && currentNavigator.canPop()) {
            currentNavigator.pop();
            return false;
          }
          if (_contentTab != 0) {
            _selectTab(0);
            return false;
          }
          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (ctx) => CupertinoAlertDialog(
              title: const Text('خروج'),
              content: const Text('هل تريد الخروج من التطبيق؟'),
              actions: [
                CupertinoDialogAction(
                  child: const Text('لا'),
                  onPressed: () => Navigator.pop(ctx, false),
                ),
                CupertinoDialogAction(
                  isDestructiveAction: true,
                  child: const Text('نعم'),
                  onPressed: () => Navigator.pop(ctx, true),
                ),
              ],
            ),
          );
          return shouldExit ?? false;
        },
        child: Scaffold(
          backgroundColor: colors.background,
          extendBodyBehindAppBar: true,
          extendBody: true,
          body: AnimatedBuilder(
            animation: _panelCtrl,
            child: _buildContent(),
            builder: (context, tabContent) => Stack(
              children: [
                tabContent ?? const SizedBox.shrink(),
                if (_panelAnim.value > 0)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: _closePanel,
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(
                          sigmaX: 12.0 * _panelAnim.value,
                          sigmaY: 12.0 * _panelAnim.value,
                        ),
                        child: Container(
                          color: Colors.black.withOpacity(
                            0.4 * _panelAnim.value,
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: -340 + (340 * _panelAnim.value),
                  left: 0,
                  right: 0,
                  child: GestureDetector(
                    onVerticalDragUpdate: (details) {
                      if (details.delta.dy > 15) _closePanel();
                    },
                    child: PullDownPanel(
                      labels: [..._tabLabels, ..._extraLabels],
                      activeTab: _contentTab,
                      onTabSelect: (i) {
                        _safeRun(() async {
                          await _closePanelInternal();
                          if (i < _tabLabels.length) {
                            await _selectTabInternal(i);
                            return;
                          }
                          await _openExtraPage(i - _tabLabels.length);
                        });
                      },
                    ),
                  ),
                ),
                SafeArea(
                  child: TopBar(
                    panelOpen: _panelOpen,
                    onSetRizeTap: _togglePanel,
                    onMenuTap: _showFilterSheet,
                    activeTabName: _tabLabels[_contentTab],
                    showSearchIcon: true,
                    onSearchTap: () {
                      Navigator.of(context, rootNavigator: true).push(
                        CupertinoPageRoute(
                          builder: (_) => const SearchScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomNav(
            onTap: _onNavTap,
            showAlertBadge: true,
            selectedIndex: switch (_contentTab) {
              1 => -1,
              2 => 1,
              3 => 4,
              _ => 0,
            },
          ),
        ),
      ),
    );
  }
}
