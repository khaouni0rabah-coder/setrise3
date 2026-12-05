import 'package:flutter/material.dart';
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
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(context, 0, Icons.home_outlined, Icons.home, 'Home'),
            _navItem(context, 1, Icons.chat_bubble_outline,
                Icons.chat_bubble, 'Chat'),
            _createButton(context),
            _navItem(context, 3, Icons.notifications_none,
                Icons.notifications, 'Alerts',
                showBadge: showAlertBadge),
            _navItem(context, 4, Icons.person_outline, Icons.person, 'Profile'),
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
    // فوق صفحة الفيديو الأيقونات بيضاء، وفي باقي الصفحات حسب الثيم
    final onVideo = selectedIndex == 0;
    final color = onVideo
        ? (selected ? Colors.white : Colors.white70)
        : (selected ? colors.primary : colors.textSecondary);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkResponse(
        onTap: () => onTap(index),
        child: SizedBox(
          width: 56,
          height: 56,
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  selected ? active : inactive,
                  color: color,
                  size: 28,
                  shadows: onVideo
                      ? const [Shadow(color: Colors.black54, blurRadius: 6)]
                      : null,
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
      ),
    );
  }

  Widget _createButton(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Semantics(
      button: true,
      label: 'Create',
      child: InkResponse(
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
              child: Icon(Icons.add, color: colors.onPrimary, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}
