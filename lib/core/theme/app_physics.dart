/// Aurora UI v4.0 — Scroll & swipe physics (spec section 3.2).
///
/// "Fling, don't switch": velocity-driven motion that decelerates
/// naturally and settles with a light spring.
library;

import 'package:flutter/material.dart';

/// Aurora scroll/swipe physics tokens and helpers.
class AuroraPhysics {
  AuroraPhysics._();

  /// Vertical video feed snap spring:
  /// SpringDescription(mass: 1, stiffness: 180, damping: 22).
  static const SpringDescription feedSnapSpring = SpringDescription(
    mass: 1,
    stiffness: 180,
    damping: 22,
  );

  /// Fling velocity above this continues to the next index with real
  /// momentum before settling. Below it, springs back with a light
  /// 2–3% overshoot — never an instant snap.
  static const double feedFlingThreshold = 300; // px/s

  /// Dating swipe spring-back:
  /// SpringDescription(mass: 1, stiffness: 300, damping: 20).
  static const SpringDescription swipeSpringBack = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 20,
  );

  /// Dating swipe rotation: (dragX / screenWidth) * 15 degrees, max 15.
  static double swipeRotation(double dragX, double screenWidth) =>
      (dragX / screenWidth) * 15;

  /// LIKE/NOPE stamp opacity: fades in after 40px drag,
  /// opacity = min(dragX / 120, 1).
  static double swipeStampOpacity(double dragX) =>
      dragX < 40 ? 0 : (dragX / 120).clamp(0, 1).toDouble();

  /// Dating swipe release threshold: min(35% of card width, 150px) —
  /// capped so tablets don't require an excessive drag — or release
  /// velocity > 800px/s -> fling-off in the drag's direction and speed.
  static double datingReleaseThreshold(double cardWidth) =>
      cardWidth * 0.35 < 150 ? cardWidth * 0.35 : 150;
  static const double datingFlingVelocity = 800; // px/s

  /// Chat swipe-to-archive threshold: min(25% of row width, 96px) —
  /// same tablet-safe capping.
  static double archiveThreshold(double rowWidth) =>
      rowWidth * 0.25 < 96 ? rowWidth * 0.25 : 96;

  /// Double-tap like heart: clamped 32px from any edge so it never
  /// clips off-screen.
  static const double doubleTapHeartEdgeClamp = 32;
}

/// Vertical video feed physics (spec section 3.2).
///
/// Uses [AuroraPhysics.feedSnapSpring] instead of a default PageView:
/// fling velocity > 300 px/s continues to the next index with real
/// momentum; below that it springs back with a light 2–3% overshoot.
/// Never uses Curves.linear or jumpTo() between videos.
class CustomSnapPhysics extends PageScrollPhysics {
  const CustomSnapPhysics({super.parent});

  @override
  CustomSnapPhysics applyTo(ScrollPhysics? ancestor) {
    return CustomSnapPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => AuroraPhysics.feedSnapSpring;

  @override
  double get minFlingVelocity => AuroraPhysics.feedFlingThreshold;
}

/// Horizontal story rail / Gallery physics: BouncingScrollPhysics
/// (iOS-style elastic edges), not ClampingScrollPhysics.
class AuroraBouncingScrollPhysics extends BouncingScrollPhysics {
  const AuroraBouncingScrollPhysics({super.parent});

  @override
  AuroraBouncingScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return AuroraBouncingScrollPhysics(parent: buildParent(ancestor));
  }
}
