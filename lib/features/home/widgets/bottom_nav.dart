import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';

/// Aurora bottom navigation used by [MainScreen].
///
/// Navigation indices and callbacks intentionally remain unchanged:
/// 0 Home, 1 Chat, 2 Create, 3 Alerts, 4 Profile.
class BottomNav extends StatelessWidget {
  final Function(int) onTap;
  final bool showAlertBadge;
  final int selectedIndex;

  const BottomNav({
    super.key,
    required this.onTap,
    this.showAlertBadge = false,
    this.selectedIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(context, 0, Icons.home_outlined, Icons.home, 'Home'),
            _navItem(
              context,
              1,
              Icons.chat_bubble_outline,
              Icons.chat_bubble,
              'Chat',
            ),
            _createButton(context),
            _navItem(
              context,
              3,
              Icons.notifications_none,
              Icons.notifications,
              'Alerts',
              showBadge: showAlertBadge,
            ),
            _navItem(
              context,
              4,
              Icons.person_outline,
              Icons.person,
              'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    BuildContext context,
    int index,
    IconData inactive,
    IconData active,
    String label, {
    bool showBadge = false,
  }) {
    final colors = AuroraColors.ofContext(context);
    final selected = selectedIndex == index;
    // The video feed keeps navigation icons white over the media surface.
    final onVideo = selectedIndex == 0;
    final color = onVideo
        ? (selected ? Colors.white : Colors.white70)
        : (selected ? colors.brandViolet : colors.textSecondary);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final motionDuration = reduceMotion ? Duration.zero : AuroraMotion.standard;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: _PressScale(
        onTap: () => onTap(index),
        pressedScale: 0.94,
        borderRadius: BorderRadius.circular(28),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              SizedBox(
                width: 32,
                height: 30,
                child: Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedSwitcher(
                        duration: motionDuration,
                        switchInCurve: AuroraMotion.standardCurve,
                        switchOutCurve: AuroraMotion.standardCurve,
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: Icon(
                          selected ? active : inactive,
                          key: ValueKey<bool>(selected),
                          color: color,
                          size: 28,
                          shadows: onVideo
                              ? const [
                                  Shadow(
                                    color: Colors.black54,
                                    blurRadius: 6,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      if (showBadge)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: colors.error,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: onVideo
                                    ? Colors.black.withOpacity(0.65)
                                    : colors.background,
                                width: 1.2,
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                '3',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: motionDuration,
                curve: AuroraMotion.standardCurve,
                width: selected ? 14 : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: selected ? color : Colors.transparent,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _createButton(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Semantics(
      button: true,
      label: 'Create',
      child: _PressScale(
        onTap: () => onTap(2),
        pressedScale: 0.93,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Center(
            child: Container(
              width: 52,
              height: 40,
              decoration: BoxDecoration(
                color: colors.brandViolet,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.onBrandViolet.withOpacity(0.16),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.add_rounded,
                color: colors.onBrandViolet,
                size: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small reusable press response for navigation targets.
/// The tap callback is invoked exactly as before; this only adds feedback.
class _PressScale extends StatefulWidget {
  const _PressScale({
    required this.onTap,
    required this.child,
    required this.borderRadius,
    this.pressedScale = 0.96,
  });

  final VoidCallback onTap;
  final Widget child;
  final BorderRadius borderRadius;
  final double pressedScale;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return AnimatedScale(
      scale: _pressed ? widget.pressedScale : 1,
      duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
      curve: AuroraMotion.microCurve,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: widget.borderRadius,
          onHighlightChanged: (value) {
            if (_pressed != value) setState(() => _pressed = value);
          },
          child: widget.child,
        ),
      ),
    );
  }
}
