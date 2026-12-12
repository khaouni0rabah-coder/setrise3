import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'live_feed_screen.dart';
import 'live_wallet_screen.dart';
import 'game_live_screen.dart';
import 'audio_rooms_feed_screen.dart';
import 'following_streamers_screen.dart';
import '../controllers/coin_controller.dart';
import '../controllers/follow_controller.dart';

class LiveMainTabScreen extends StatefulWidget {
  const LiveMainTabScreen({super.key});

  @override
  State<LiveMainTabScreen> createState() => _LiveMainTabScreenState();
}

class _LiveMainTabScreenState extends State<LiveMainTabScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  late final FollowController _followCtrl;
  late final CoinController _coinCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _followCtrl = FollowController();
    _coinCtrl = CoinController();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _followCtrl.dispose();
    _coinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12),
              child: Row(
                children: [
                  Text(
                    'Live',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                        ),
                  ),
                  const Spacer(),
                  _HeaderAction(
                    tooltip: 'المحفظة',
                    icon: Icons.account_balance_wallet_rounded,
                    foreground: colors.textPrimary,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            LiveWalletScreen(coinController: _coinCtrl),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _HeaderAction(
                    tooltip: 'المتابَعون',
                    icon: Icons.people_alt_outlined,
                    foreground: colors.textPrimary,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FollowingStreamersScreen(
                          controller: _followCtrl,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.divider),
                ),
                child: TabBar(
                  controller: _tabCtrl,
                  isScrollable: false,
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicatorPadding: const EdgeInsets.all(4),
                  indicator: BoxDecoration(
                    color: colors.brandViolet,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: colors.onBrandViolet,
                  unselectedLabelColor: colors.textSecondary,
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  splashBorderRadius: BorderRadius.circular(12),
                  tabs: const [
                    Tab(text: 'الكل'),
                    Tab(text: 'ألعاب'),
                    Tab(text: 'غرف صوتية'),
                    Tab(text: 'متابَعون'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  const LiveFeedScreen(),
                  const GameLiveScreen(),
                  const AudioRoomsFeedScreen(),
                  FollowingStreamersScreen(controller: _followCtrl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.tooltip,
    required this.icon,
    required this.foreground,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon),
      color: foreground,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.standard,
    );
  }
}
