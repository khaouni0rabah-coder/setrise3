/// Aurora UI v4.0 — Motion & Scroll Physics (spec section 3).
///
/// Golden rule: **"Fling, don't switch."** Content continues moving after
/// the finger lifts, based on velocity, decelerates naturally, then settles
/// with a light spring — never an abrupt stop.
library;

import 'dart:async';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Aurora motion tokens (spec section 3.1).
class AuroraMotion {
  AuroraMotion._();

  /// Micro: button press, icon toggle. 150ms easeOut.
  static const Duration micro = Duration(milliseconds: 150);
  static const Curve microCurve = Curves.easeOut;

  /// Standard: card open, element appears. 220ms easeOutCubic.
  static const Duration standard = Duration(milliseconds: 220);
  static const Curve standardCurve = Curves.easeOutCubic;

  /// Emphasized: full-screen open, Hero. 320ms easeInOutCubic.
  static const Duration emphasized = Duration(milliseconds: 320);
  static const Curve emphasizedCurve = Curves.easeInOutCubic;

  /// Bouncy: like, success, confirmation. 550ms elasticOut.
  static const Duration bouncy = Duration(milliseconds: 550);
  static const Curve bouncyCurve = Curves.elasticOut;

  /// Passive content mount (feed item/card appears): 250ms,
  /// fade 0 -> 1 + translateY 4px -> 0, easeOutCubic.
  /// Never scale/bounce.
  static const Duration passiveMount = Duration(milliseconds: 250);
  static const Curve passiveMountCurve = Curves.easeOutCubic;
  static const double passiveMountTranslateY = 4;

  /// Image placeholder -> loaded crossfade. 200ms linear, no movement.
  static const Duration imageCrossfade = Duration(milliseconds: 200);

  /// Snap-back (swipe returns to place): spring physics, 600ms hard
  /// ceiling (see [AuroraSpringTimeout]).
  static const Duration springCeiling = Duration(milliseconds: 600);

  /// Cross-fade used when a spring has not settled by the ceiling:
  /// 80ms easeOut tween to the final resting value — invisible to the
  /// user, purely a safeguard.
  static const Duration springFallback = Duration(milliseconds: 80);
  static const Curve springFallbackCurve = Curves.easeOut;

  /// Double-tap like heart: scales 0 -> 1.3 -> 1.0, elasticOut, 600ms.
  static const Duration doubleTapLike = Duration(milliseconds: 600);

  /// Typing indicator: each dot scales 1 -> 1.4 -> 1 over 900ms,
  /// offset by 150ms per dot, infinite loop while active.
  static const Duration typingDot = Duration(milliseconds: 900);
  static const Duration typingDotOffset = Duration(milliseconds: 150);

  /// Story live badge gentle pulse: every 1.5s.
  static const Duration livePulse = Duration(milliseconds: 1500);

  /// Person card online dot pulse: scale 1 -> 1.4 -> 1 every 2s.
  static const Duration onlinePulse = Duration(seconds: 2);

  /// Skeleton shimmer sweep: 1200ms linear, infinite.
  static const Duration skeletonSweep = Duration(milliseconds: 1200);
}

/// Spring animation timeout safety net (spec section 3.3).
///
/// A pure physics spring has no guaranteed end time. Every spring-driven
/// snap-back or fling gets a 600ms hard ceiling; if not settled by then,
/// cross-fade to an 80ms easeOut tween to the final resting value.
class AuroraSpringTimeout {
  AuroraSpringTimeout._();

  /// Watches [isSettled] and, after [AuroraMotion.springCeiling], calls
  /// [onTimeout] once if the spring has still not settled. Returns a
  /// [VoidCallback] that cancels the watch. Call it from dispose.
  static VoidCallback watch({
    required ValueListenable<bool> isSettled,
    required VoidCallback onTimeout,
  }) {
    var done = false;
    Timer? timer;
    void check() {
      if (done) return;
      if (isSettled.value) {
        done = true;
        timer?.cancel();
        return;
      }
      timer = Timer(AuroraMotion.springCeiling, () {
        if (done) return;
        done = true;
        if (!isSettled.value) onTimeout();
      });
    }

    isSettled.addListener(check);
    check();
    return () {
      done = true;
      timer?.cancel();
      isSettled.removeListener(check);
    };
  }
}
