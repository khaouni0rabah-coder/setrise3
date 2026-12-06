import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_effects.dart';
import '../../../core/theme/aurora/av_icons.dart';
import '../../../core/theme/aurora/av_motion.dart';
import '../../../core/theme/aurora/av_theme.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../core/date_store.dart';
import '../live/live_date_screen.dart';
import 'discover_screen.dart';
import 'likes_screen.dart';
import 'matches_screen.dart';
import 'my_profile_screen.dart';

class DateShellScreen extends StatefulWidget {
  const DateShellScreen({super.key});
  @override
  State<DateShellScreen> createState() => _DateShellScreenState();
}

class _DateShellScreenState extends State<DateShellScreen> {
  final DateStore _s = DateStore.I;
  int _tab = 0;

  @override
  void initState() { super.initState(); _s.addListener(_onStore); }

  void _onStore() {
    final f = _s.takeFlash();
    if (f != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(f), duration: const Duration(milliseconds: 1800)));
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() { _s.removeListener(_onStore); super.dispose(); }

  void _go(int i) {
    if (_tab == i) return;
    HapticFeedback.selectionClick();
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = switch (_s.themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };

    return Theme(
      data: brightness == Brightness.dark ? AvTheme.dark() : AvTheme.light(),
      child: Builder(builder: (ctx) {
        final c = AvColors.of(ctx);
        final pages = <Widget>[
          const DiscoverScreen(),
          const LikesScreen(),
          const LiveDateScreen(embedded: true),
          const MatchesScreen(),
          const MyProfileScreen(),
        ];
        return Scaffold(
          backgroundColor: c.background,
          extendBody: true,
          body: AnimatedSwitcher(
            duration: AvMotion.standard,
            switchInCurve: AvMotion.standardCurve,
            child: KeyedSubtree(key: ValueKey(_tab), child: pages[_tab]),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: SafeArea(
              top: false,
              child: AvFx.navGlass(
                c,
                SizedBox(
                  height: 64,
                  child: Row(children: [
                    _item(ctx, 0, 'discover', 'اكتشف'),
                    _item(ctx, 1, 'likes', 'أعجبوا',
                        badge: _s.likesYouList.isEmpty ? null : '${_s.likesYouList.length}'),
                    _item(ctx, 2, 'live', 'لايف', live: true),
                    _item(ctx, 3, 'chat', 'الرسائل',
                        badge: _s.unreadTotal == 0
                            ? null : (_s.unreadTotal > 9 ? '9+' : '${_s.unreadTotal}')),
                    _item(ctx, 4, 'profile', 'بروفايلي'),
                  ]),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _item(BuildContext ctx, int i, String key, String label,
      {String? badge, bool live = false}) {
    final c = AvColors.of(ctx);
    final active = _tab == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _go(i),
        child: SizedBox(
          height: 64,
          child: Stack(alignment: Alignment.center, children: [
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(AvIcons.of(key, active), size: AvIcons.nav,
                  color: active ? c.primary : c.textSecondary),
              const SizedBox(height: 3),
              Text(label, style: AvText.overline.copyWith(
                  color: active ? c.textPrimary : c.textSecondary)),
            ]),
            if (live)
              Positioned(top: 12, right: 18,
                child: Container(width: 7, height: 7,
                    decoration: BoxDecoration(color: c.success, shape: BoxShape.circle))),
            if (badge != null)
              Positioned(top: 8, right: 12,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(999)),
                  child: Text(badge, textAlign: TextAlign.center,
                      style: AvText.overline.copyWith(color: c.onPrimary)),
                )),
          ]),
        ),
      ),
    );
  }
}
