import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/mock_viewers.dart';

class LiveTapLayer extends StatefulWidget {
  final Widget child;
  const LiveTapLayer({super.key, required this.child});
  @override
  State<LiveTapLayer> createState() => _LiveTapLayerState();
}

class _LiveTapLayerState extends State<LiveTapLayer> {
  final Map<int, Offset> _hearts = {};
  int _id = 0, _combo = 0, _likes = 0;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  void _tap(TapDownDetails d) {
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 900),
        () => setState(() => _combo = 0));
    setState(() {
      _combo++;
      _likes++;
      if (_hearts.length < 30) _hearts[_id++] = d.localPosition;
    });
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _tap,
        child: Stack(fit: StackFit.expand, children: [
          widget.child,
          for (final e in _hearts.entries)
            Positioned(
              key: ValueKey(e.key),
              left: e.value.dx - 24,
              top: e.value.dy - 24,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 800),
                onEnd: () => setState(() => _hearts.remove(e.key)),
                builder: (_, t, __) => Opacity(
                  opacity: 1 - t,
                  child: Transform.translate(
                    offset: Offset(sin(t * 6 + e.key) * 16, -120 * t),
                    child: Icon(Icons.favorite,
                        size: 36 + 16 * t, color: Colors.white),
                  ),
                ),
              ),
            ),
          if (_likes > 0)
            Align(
              alignment: const Alignment(0.85, 0.1),
              child: Text(
                _combo > 1 ? 'x$_combo\n♥ $_likes' : '♥ $_likes',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900),
              ),
            ),
        ]),
      );
}

/// شريط دخول المشاهدين (أسماء تجريبية).
class LiveJoinBanner extends StatefulWidget {
  const LiveJoinBanner({super.key});
  @override
  State<LiveJoinBanner> createState() => _LiveJoinBannerState();
}

class _LiveJoinBannerState extends State<LiveJoinBanner> {
  late final Timer _timer;
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
        const Duration(seconds: 4), (_) => setState(() => _i++));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = mockViewers[_i % mockViewers.length];
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (c, a) => SlideTransition(
          position:
              Tween(begin: const Offset(1, 0), end: Offset.zero).animate(a),
          child: FadeTransition(opacity: a, child: c)),
      child: Container(
        key: ValueKey(_i),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
            color: Colors.white24, borderRadius: BorderRadius.circular(20)),
        child: Text('${v.avatar} ${v.userName} دخل البث',
            style: const TextStyle(color: Colors.white, fontSize: 11)),
      ),
    );
  }
}
