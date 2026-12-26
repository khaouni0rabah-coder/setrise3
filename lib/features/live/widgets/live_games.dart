import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LiveWheel extends StatefulWidget {
  final bool isHost;
  const LiveWheel({super.key, required this.isHost});
  @override
  State<LiveWheel> createState() => _LiveWheelState();
}

class _LiveWheelState extends State<LiveWheel> {
  static const _items = ['أغنية', 'سؤال', 'تحدي', 'رقصة', 'قصة', 'هدية'];
  final _random = Random();
  double _turns = 0;
  String? _result;
  bool _spinning = false;
  int _index = 0;

  void _spin() {
    HapticFeedback.mediumImpact();
    _index = _random.nextInt(_items.length);
    setState(() {
      _spinning = true;
      _result = null;
      // المؤشر بالأعلى، فنوقف العنصر المختار تحته
      _turns = _turns.ceil() + 5 - _index / _items.length;
    });
  }

  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.arrow_drop_down, color: Colors.white, size: 40),
        AnimatedRotation(
          turns: _turns,
          duration: const Duration(seconds: 4),
          curve: Curves.easeOutQuart,
          onEnd: () => setState(() {
            _spinning = false;
            _result = _items[_index];
          }),
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white10,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Stack(children: [
              for (var i = 0; i < _items.length; i++)
                Transform.rotate(
                  angle: 2 * pi * i / _items.length,
                  child: Align(
                    alignment: const Alignment(0, -0.8),
                    child: Text(_items[i],
                        style: const TextStyle(color: Colors.white)),
                  ),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Text(_result ?? '',
            style: const TextStyle(color: Colors.white, fontSize: 22)),
        if (widget.isHost)
          FilledButton(
              onPressed: _spinning ? null : _spin, child: const Text('دوّر')),
        const SizedBox(height: 16),
      ]);
}

class LivePoll extends StatefulWidget {
  const LivePoll({super.key});
  @override
  State<LivePoll> createState() => _LivePollState();
}

class _LivePollState extends State<LivePoll> {
  static const _options = ['أغنية', 'تحدي', 'أسئلة وأجوبة'];
  final _votes = [0, 0, 0];
  int? _mine;

  @override
  Widget build(BuildContext context) {
    final total = _votes.fold(0, (a, b) => a + b);
    const white = TextStyle(color: Colors.white);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('شنو نسوي بعدين؟', style: white),
        for (var i = 0; i < _options.length; i++)
          ListTile(
            title: Text(_options[i], style: white),
            trailing: Text(
                '${total == 0 ? 0 : _votes[i] * 100 ~/ total}%',
                style: white),
            subtitle: TweenAnimationBuilder<double>(
              tween: Tween(end: total == 0 ? 0 : _votes[i] / total),
              duration: const Duration(milliseconds: 400),
              builder: (_, v, __) => LinearProgressIndicator(
                  value: v,
                  color: Colors.white,
                  backgroundColor: Colors.white24),
            ),
            selected: _mine == i,
            onTap: () => setState(() {
              if (_mine != null) _votes[_mine!]--;
              _mine = i;
              _votes[i]++;
            }),
          ),
      ]),
    );
  }
}
