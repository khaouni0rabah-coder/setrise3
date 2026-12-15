import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';

class TopBar extends StatelessWidget {
  final bool panelOpen;
  final VoidCallback onSetRizeTap;
  final VoidCallback onMenuTap;
  final String activeTabName;
  final bool showSearchIcon;
  final VoidCallback? onSearchTap;

  const TopBar({
    super.key,
    required this.panelOpen,
    required this.onSetRizeTap,
    required this.onMenuTap,
    required this.activeTabName,
    this.showSearchIcon = true,
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = activeTabName == 'SetRize'
        ? 'SetRize'
        : 'SetRize $activeTabName';
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final motionDuration = reduceMotion ? Duration.zero : AuroraMotion.standard;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Row(
        children: [
          _TopBarIconButton(
            icon: Icons.menu_rounded,
            label: 'Menu',
            onPressed: onMenuTap,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: AnimatedScale(
              scale: panelOpen ? 0.97 : 1,
              duration: motionDuration,
              curve: AuroraMotion.standardCurve,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onSetRizeTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: AnimatedSwitcher(
                            duration: motionDuration,
                            switchInCurve: AuroraMotion.standardCurve,
                            switchOutCurve: AuroraMotion.standardCurve,
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.12),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            ),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Set',
                                    style: AuroraTextStyles.titleMedium.copyWith(
                                      color: AuroraColors.ofContext(context).textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Rise',
                                    style: AuroraTextStyles.brand(
                                      context,
                                      AuroraTextStyles.titleMedium.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (activeTabName != 'SetRize')
                                    TextSpan(
                                      text: ' $activeTabName',
                                      style: AuroraTextStyles.titleMedium.copyWith(
                                        color: AuroraColors.ofContext(context).textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              key: ValueKey<String>(displayText),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        AnimatedRotation(
                          turns: panelOpen ? 0.5 : 0,
                          duration: motionDuration,
                          curve: AuroraMotion.standardCurve,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AuroraColors.ofContext(context).textPrimary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
          if (showSearchIcon && onSearchTap != null)
            _TopBarIconButton(
              icon: Icons.search_rounded,
              label: 'Search',
              onPressed: onSearchTap!,
            ),
        ],
      ),
    );
  }
}

class _TopBarIconButton extends StatelessWidget {
  const _TopBarIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon, color: AuroraColors.ofContext(context).textPrimary, size: 26),
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
      splashRadius: 22,
    );
  }
}
