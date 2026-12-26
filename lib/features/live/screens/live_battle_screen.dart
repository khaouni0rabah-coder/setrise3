import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../models/battle_model.dart';
import '../data/mock_battles.dart';

class LiveBattleScreen extends StatelessWidget {
  const LiveBattleScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: LiveColors.bg,
        appBar: AppBar(
            backgroundColor: LiveColors.bg,
            foregroundColor: Colors.white,
            title: const Text('تحديات PK')),
        body: ListView(children: [
          for (final b in mockBattles)
            ListTile(
              leading: const Icon(Icons.flash_on, color: Colors.white),
              title: Text('${b.host1Id} ضد ${b.host2Id}',
                  style: const TextStyle(color: Colors.white)),
              subtitle: const Text('معاينة محلية',
                  style: TextStyle(color: LiveColors.text2)),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => _Arena(battle: b))),
            ),
        ]),
      );
}

class _Arena extends StatefulWidget {
  final LiveBattleModel battle;
  const _Arena({required this.battle});
  @override
  State<_Arena> createState() => _ArenaState();
}

class _ArenaState extends State<_Arena> {
  late int _a = widget.battle.host1Score, _b = widget.battle.host2Score;
  int _left = 180;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _left--);
      if (_left == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Widget _side(String name, int score, Color color, VoidCallback onSupport) =>
      Expanded(
        child: Container(
          color: color,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.person, size: 72, color: Colors.white54),
            Text(name, style: const TextStyle(color: Colors.white)),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: Text('$score',
                  key: ValueKey(score),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: _left == 0
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      onSupport();
                    },
              child: const Text('ادعم'),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final total = _a + _b;
    final share = total == 0 ? 0.5 : _a / total;
    final time =
        '${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}';
    final result = _a == _b
        ? 'تعادل'
        : 'الفائز: ${_a > _b ? widget.battle.host1Id : widget.battle.host2Id}';
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: Text(_left == 0 ? result : time)),
      body: SafeArea(
        child: Column(children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.5, end: share),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => Directionality(
              textDirection: TextDirection.ltr,
              child: LinearProgressIndicator(
                value: v,
                minHeight: 12,
                color: Colors.white,
                backgroundColor: Colors.white24,
              ),
            ),
          ),
          Expanded(
            child: Row(textDirection: TextDirection.ltr, children: [
              _side(widget.battle.host1Id, _a, const Color(0xFF2C2C2E),
                  () => setState(() => _a += 10)),
              _side(widget.battle.host2Id, _b, const Color(0xFF151516),
                  () => setState(() => _b += 10)),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('معاينة محلية، النقاط غير حقيقية',
                style: TextStyle(color: LiveColors.text2, fontSize: 11)),
          ),
        ]),
      ),
    );
  }
}
