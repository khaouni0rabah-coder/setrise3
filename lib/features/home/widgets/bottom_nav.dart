import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:setrise/core/theme/aurora.dart';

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
    final colors = AuroraColors.ofContext(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: AuroraGlass.navBlur,
              sigmaY: AuroraGlass.navBlur,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: colors.surface.withOpacity(AuroraGlass.navFillOpacity),
                border: Border(
                  top: BorderSide(color: colors.divider.withOpacity(0.60)),
                ),
              ),
              child: SizedBox(
                height: 56,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _navItem(
                      context,
                      0,
                      Icons.home_outlined,
                      Icons.home,
                      'Home',
                    ),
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
            ),
          ),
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
    final selected = selectedIndex == index;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: () => onTap(index),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    selected ? active : inactive,
                    color: selected
                        ? AuroraColors.ofContext(context).primary
                        : AuroraColors.ofContext(context).textSecondary,
                    size: AuroraIcons.navSize,
                  ),
                  if (showBadge)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AuroraColors.ofContext(context).error,
                          shape: BoxShape.circle,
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
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? AuroraColors.ofContext(context).primary
                      : AuroraColors.ofContext(context).textSecondary,
                  fontSize: 10,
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
      child: InkWell(
        onTap: () => onTap(2),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Center(
            child: Container(
              width: 52,
              height: 40,
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                child: Icon(Icons.add, color: colors.onPrimary, size: 24),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
