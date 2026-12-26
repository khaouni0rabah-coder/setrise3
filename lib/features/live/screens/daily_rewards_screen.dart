import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

class DailyRewardsScreen extends StatefulWidget {
  const DailyRewardsScreen({super.key});
  @override
  State<DailyRewardsScreen> createState() => _DailyRewardsScreenState();
}

class _DailyRewardsScreenState extends State<DailyRewardsScreen> {
  static const _rewards = [10, 20, 30, 40, 50, 70, 100];
  bool _claimed = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: LiveColors.bg,
        appBar: AppBar(
          backgroundColor: LiveColors.bg,
          foregroundColor: Colors.white,
          title: const Text('المكافآت اليومية'),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Expanded(
                child: GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: [
                    for (var i = 0; i < _rewards.length; i++) _day(i),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: Colors.white24,
                    minimumSize: const Size.fromHeight(52)),
                onPressed: _claimed
                    ? null
                    : () {
                        HapticFeedback.mediumImpact();
                        setState(() => _claimed = true);
                      },
                child: Text(_claimed ? 'تمت المعاينة' : 'استلم مكافأة اليوم'),
              ),
              const SizedBox(height: 8),
              const Text('معاينة محلية، لا تُضاف عملات للرصيد',
                  style: TextStyle(color: Colors.white60, fontSize: 11)),
            ]),
          ),
        ),
      );

  Widget _day(int i) {
    final today = i == 0;
    final done = today && _claimed;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: done ? Colors.white : Colors.white10,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: today ? Colors.white : Colors.white12),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          switchInCurve: Curves.elasticOut,
          transitionBuilder: (child, a) =>
              ScaleTransition(scale: a, child: child),
          child: Icon(done ? Icons.check_circle : Icons.card_giftcard,
              key: ValueKey(done),
              size: 32,
              color: done ? Colors.black : Colors.white),
        ),
        const SizedBox(height: 6),
        Text('اليوم ${i + 1}',
            style: TextStyle(
                color: done ? Colors.black : Colors.white, fontSize: 12)),
        Text('${_rewards[i]} 🪙',
            style: TextStyle(
                color: done ? Colors.black54 : Colors.white60, fontSize: 12)),
      ]),
    );
  }
}
