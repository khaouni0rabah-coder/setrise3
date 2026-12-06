import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../controllers/xp_controller.dart';
import '../widgets/xp_badge_card.dart';

class XpBadgesScreen extends StatefulWidget {
  const XpBadgesScreen({super.key});

  @override
  State<XpBadgesScreen> createState() => _XpBadgesScreenState();
}

class _XpBadgesScreenState extends State<XpBadgesScreen> {
  final XpController _ctrl = XpController();
  static const _all = ['🌟 مستكشف', '🔥 ناشط', '💬 متواصل', '📍 مغامر', '🎯 هادف', '🏆 بطل'];

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onChanged);
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final xp = _ctrl.xp;
    final progress = (xp.currentXp / xp.xpToNextLevel).clamp(0.0, 1.0);
    return Scaffold(
      backgroundColor: MapColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            const SizedBox(height: 20),
            Text('المستوى ${xp.level}', style: const TextStyle(color: MapColors.text, fontSize: 28, fontWeight: FontWeight.w900)),
            Text('${xp.currentXp} / ${xp.xpToNextLevel} XP', style: const TextStyle(color: MapColors.text2)),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LinearProgressIndicator(value: progress, color: MapColors.accent, backgroundColor: MapColors.surface),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => _ctrl.addXp(50),
              icon: const Icon(Icons.add, color: MapColors.accent),
              label: const Text('+50 XP (تجريبي)', style: TextStyle(color: MapColors.accent)),
            ),
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                padding: const EdgeInsets.all(16),
                children: _all.map((b) => XpBadgeCard(badgeName: b, earned: xp.badges.contains(b))).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(children: [
      GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back, color: MapColors.text)),
      const SizedBox(width: 12),
      const Text('الشارات والخبرة', style: TextStyle(color: MapColors.text, fontSize: 20, fontWeight: FontWeight.w800)),
    ]),
  );
}
