// Aurora v4 §0 "Fling, don't switch" · §3 durations, springs, physics, ceiling.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class AvMotion {
  AvMotion._();
  static const Duration micro = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration emphasized = Duration(milliseconds: 320);
  static const Duration bouncy = Duration(milliseconds: 550);
  static const Duration mount = Duration(milliseconds: 250);
  static const Duration crossfade = Duration(milliseconds: 200);
  static const Duration springCeiling = Duration(milliseconds: 600);
  static const Duration settleTail = Duration(milliseconds: 80);
  static const Duration skeletonLoop = Duration(milliseconds: 1200);

  static const Curve microCurve = Curves.easeOut;
  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Curves.easeInOutCubic;
  static const Curve bouncyCurve = Curves.elasticOut;

  static const SpringDescription feed = SpringDescription(mass: 1, stiffness: 180, damping: 22);
  static const SpringDescription deckBack = SpringDescription(mass: 1, stiffness: 300, damping: 20);
  static const SpringDescription deckFling = SpringDescription(mass: 1, stiffness: 120, damping: 18);

  static const double feedVelocity = 300;
  static const double deckVelocity = 800;
  static const double stampStart = 40;
  static const double stampFull = 120;
  static const double rotationDeg = 15;

  static double deckThreshold(double cardW) => math.min(cardW * 0.35, 150.0);
  static double archiveThreshold(double rowW) => math.min(rowW * 0.25, 96.0);
  static double unit(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);
}

class AvSnapPhysics extends ScrollPhysics {
  final double pageSize;
  final double flingVelocity;
  const AvSnapPhysics({required this.pageSize,
      this.flingVelocity = AvMotion.feedVelocity, super.parent});

  @override
  AvSnapPhysics applyTo(ScrollPhysics? ancestor) => AvSnapPhysics(
      pageSize: pageSize, flingVelocity: flingVelocity, parent: buildParent(ancestor));

  @override
  SpringDescription get spring => AvMotion.feed;

  double _target(ScrollMetrics m, double v) {
    final page = m.pixels / pageSize;
    if (v.abs() > flingVelocity) {
      return (v > 0 ? page.ceilToDouble() : page.floorToDouble()) * pageSize;
    }
    return page.roundToDouble() * pageSize;
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if (pageSize <= 0) return super.createBallisticSimulation(position, velocity);
    final edge = (velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent);
    if (edge) return super.createBallisticSimulation(position, velocity);
    final target = _target(position, velocity)
        .clamp(position.minScrollExtent, position.maxScrollExtent).toDouble();
    if ((target - position.pixels).abs() < 0.5) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity);
  }
}

class AvScroll {
  AvScroll._();
  static const ScrollPhysics bouncing = BouncingScrollPhysics();
}

/// §3.1 passive mount — fade + 4px rise. Never scale, never bounce.
class AvMount extends StatelessWidget {
  final Widget child;
  const AvMount({super.key, required this.child});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AvMotion.mount,
        curve: AvMotion.standardCurve,
        builder: (_, v, c) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, 4 * (1 - v)), child: c),
        ),
        child: child,
      );
}
