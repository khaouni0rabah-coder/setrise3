// Compatibility facade for older Av* Date widgets.
// Motion durations and core spring constants come from AuroraMotion /
// AuroraPhysics so the app has one motion language.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../app_motion.dart';
import '../app_physics.dart';

class AvMotion {
  AvMotion._();

  static const Duration micro = AuroraMotion.micro;
  static const Duration standard = AuroraMotion.standard;
  static const Duration emphasized = AuroraMotion.emphasized;
  static const Duration bouncy = AuroraMotion.bouncy;
  static const Duration mount = AuroraMotion.passiveMount;
  static const Duration crossfade = AuroraMotion.imageCrossfade;
  static const Duration springCeiling = AuroraMotion.springCeiling;
  static const Duration settleTail = AuroraMotion.springFallback;
  static const Duration skeletonLoop = AuroraMotion.skeletonSweep;

  static const Curve microCurve = AuroraMotion.microCurve;
  static const Curve standardCurve = AuroraMotion.standardCurve;
  static const Curve emphasizedCurve = AuroraMotion.emphasizedCurve;
  static const Curve bouncyCurve = AuroraMotion.bouncyCurve;

  static const SpringDescription feed = AuroraPhysics.feedSnapSpring;
  static const SpringDescription deckBack = AuroraPhysics.swipeSpringBack;
  static const SpringDescription deckFling = SpringDescription(
    mass: 1,
    stiffness: 120,
    damping: 18,
  );

  static const double feedVelocity = AuroraPhysics.feedFlingThreshold;
  static const double deckVelocity = AuroraPhysics.datingFlingVelocity;
  static const double stampStart = 40;
  static const double stampFull = 120;
  static const double rotationDeg = 15;

  static double deckThreshold(double cardW) =>
      AuroraPhysics.datingReleaseThreshold(cardW);
  static double archiveThreshold(double rowW) =>
      AuroraPhysics.archiveThreshold(rowW);
  static double unit(double v) => math.max(0, math.min(1, v));
}

/// Compatibility PageScrollPhysics for older gallery widgets.
class AvSnapPhysics extends PageScrollPhysics {
  final double pageSize;
  final double flingVelocity;

  const AvSnapPhysics({
    required this.pageSize,
    this.flingVelocity = AvMotion.feedVelocity,
    super.parent,
  });

  @override
  AvSnapPhysics applyTo(ScrollPhysics? ancestor) => AvSnapPhysics(
        pageSize: pageSize,
        flingVelocity: flingVelocity,
        parent: buildParent(ancestor),
      );

  @override
  SpringDescription get spring => AuroraPhysics.feedSnapSpring;

  double _target(ScrollMetrics metrics, double velocity) {
    final page = metrics.pixels / pageSize;
    if (velocity.abs() > flingVelocity) {
      return (velocity > 0 ? page.ceilToDouble() : page.floorToDouble()) * pageSize;
    }
    return page.roundToDouble() * pageSize;
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (pageSize <= 0) return super.createBallisticSimulation(position, velocity);
    final atEdge =
        (velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent);
    if (atEdge) return super.createBallisticSimulation(position, velocity);
    final target = _target(position, velocity)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if ((target - position.pixels).abs() < 0.5) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity);
  }
}

class AvScroll {
  AvScroll._();
  static const ScrollPhysics bouncing = AuroraBouncingScrollPhysics();
}

/// §3.1 passive mount — fade + 4px rise. Never scale, never bounce.
class AvMount extends StatelessWidget {
  final Widget child;
  const AvMount({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduceMotion ? Duration.zero : AuroraMotion.passiveMount,
      curve: AuroraMotion.passiveMountCurve,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, AuroraMotion.passiveMountTranslateY * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
