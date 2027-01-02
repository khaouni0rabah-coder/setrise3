import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// SetRise motion tokens, spring physics, reduced-motion helpers, and
/// direction-aware route transitions for the Chat feature.
abstract final class ChatMotion {
  /// Routine press, icon swaps, toggles, reaction selection (150ms).
  static const Duration micro = Duration(milliseconds: 150);

  /// Inline reveals, search expand, filter indicator, subtle fades (200ms).
  static const Duration fast = Duration(milliseconds: 200);

  /// Bottom sheets, reply preview bars, context menus (280ms).
  static const Duration standard = Duration(milliseconds: 280);

  /// Route transitions and lightbox chrome reveal (360ms).
  static const Duration emphasized = Duration(milliseconds: 360);

  /// Brief confirmation dwell before settling back to rest (1100ms).
  static const Duration confirmationDwell = Duration(milliseconds: 1100);

  /// Fallback swipe spring settle duration under simple animations.
  static const Duration swipeSpringFallback = Duration(milliseconds: 260);

  static const Curve microCurve = Curves.easeOut;
  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve sheetEnterCurve = Cubic(0.16, 1.0, 0.3, 1.0);

  /// Spring tuned for finger-driven swipe-to-reply and lightbox snap-back.
  static const SpringDescription swipeSpring = SpringDescription(
    mass: 1.0,
    stiffness: 380.0,
    damping: 32.0,
  );

  /// Spring tuned for sheets and micro-reaction pops without loose bounce.
  static const SpringDescription panelSpring = SpringDescription(
    mass: 1.0,
    stiffness: 320.0,
    damping: 28.0,
  );

  /// Tight spring for tactile reaction/like confirmation micro-feedback.
  static const SpringDescription reactionSpring = SpringDescription(
    mass: 0.85,
    stiffness: 420.0,
    damping: 24.0,
  );

  /// Returns true when platform accessibility requests reduced/disabled motion.
  static bool isReducedMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Resolves a duration honoring platform reduced-motion settings.
  static Duration effectiveDuration(BuildContext context, Duration duration) =>
      isReducedMotion(context) ? Duration.zero : duration;

  /// Builds a physics simulation for finger-driven swipe/dismiss snap-back.
  static SpringSimulation createSwipeSpring({
    required double currentOffset,
    double velocity = 0.0,
  }) =>
      SpringSimulation(swipeSpring, currentOffset, 0.0, velocity);
}

/// Smooth, restrained slide+fade route honoring RTL/LTR and reduced motion.
class ChatSlideFadeRoute<T> extends PageRouteBuilder<T> {
  ChatSlideFadeRoute({
    required WidgetBuilder builder,
    super.settings,
    Offset beginOffset = const Offset(0.04, 0.0),
  }) : super(
          transitionDuration: ChatMotion.standard,
          reverseTransitionDuration: ChatMotion.fast,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (ChatMotion.isReducedMotion(context)) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: ChatMotion.emphasizedCurve,
              reverseCurve: ChatMotion.standardCurve,
            );
            final isRtl = Directionality.of(context) == TextDirection.rtl;
            final dx = isRtl ? -beginOffset.dx : beginOffset.dx;
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(dx, beginOffset.dy),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

/// Safe platform haptic wrapper following SetRise Aurora haptic boundaries.
///
/// Fires only at meaningful state transitions (threshold crossing, selection
/// change, confirmed send); degrades silently on unsupported platforms.
abstract final class ChatHaptics {
  static Future<void> selection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> light() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Future<void> medium() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static Future<void> heavy() async {
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
  }
}
