import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_text_styles.dart';

class TypingIndicator extends StatefulWidget {
  final String userName;
  const TypingIndicator({super.key, required this.userName});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AuroraMotion.typingDot,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextReduceMotion = MediaQuery.of(context).disableAnimations;
    if (nextReduceMotion == _reduceMotion &&
        (_controller.isAnimating || nextReduceMotion)) {
      return;
    }
    _reduceMotion = nextReduceMotion;
    if (_reduceMotion) {
      _controller.stop();
      _controller.value = 0.5;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Dot(value: _controller.value, phase: 0, color: colors.secondary,
                    reduceMotion: _reduceMotion),
                const SizedBox(width: 4),
                _Dot(value: _controller.value, phase: 0.33,
                    color: colors.secondary, reduceMotion: _reduceMotion),
                const SizedBox(width: 4),
                _Dot(value: _controller.value, phase: 0.66,
                    color: colors.secondary, reduceMotion: _reduceMotion),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Text(
            '${widget.userName} يكتب...',
            style: AuroraTextStyles.caption.copyWith(
              color: colors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final double value;
  final double phase;
  final Color color;
  final bool reduceMotion;

  const _Dot({
    required this.value,
    required this.phase,
    required this.color,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    final wave = (math.sin((value + phase) * math.pi * 2) + 1) / 2;
    final scale = reduceMotion ? 1.0 : 0.82 + (wave * 0.48);
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: color.withOpacity(0.65 + wave * 0.35),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
