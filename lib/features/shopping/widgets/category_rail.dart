import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';

/// شريط فئات أفقي كسول: حالة تحديد واضحة شكلًا ولونًا ونصًا،
/// haptic مرة واحدة عند تغيّر فعلي، وهندسة ثابتة لا تقفز.
class CategoryRail extends StatelessWidget {
  const CategoryRail({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    this.showAll = true,
  });

  final List<ShopCategory> categories;
  final String? selectedId;
  final ValueChanged<String?> onSelected;
  final bool showAll;

  @override
  Widget build(BuildContext context) {
    final count = categories.length + (showAll ? 1 : 0);
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
        physics: const BouncingScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          if (showAll && i == 0) {
            return _CategoryTile(
              name: 'الكل',
              icon: Icons.apps_rounded,
              selected: selectedId == null,
              onTap: () {
                if (selectedId == null) return;
                ShopHaptics.select();
                onSelected(null);
              },
            );
          }
          final cat = categories[i - (showAll ? 1 : 0)];
          return _CategoryTile(
            name: cat.name,
            icon: cat.icon,
            selected: selectedId == cat.id,
            onTap: () {
              if (selectedId == cat.id) return;
              ShopHaptics.select();
              onSelected(cat.id);
            },
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.name,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final micro = ShopMotion.d(context, ShopMotion.micro);
    return Tooltip(
      message: name,
      child: Semantics(
        button: true,
        selected: selected,
        label: name,
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: 72,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: micro,
                    curve: ShopMotion.standardCurve,
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: selected ? p.brandSoft : p.surfaceAlt,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? p.brand : p.outline,
                        width: selected ? 1.6 : 1,
                      ),
                    ),
                    child: Center(
                      child: AnimatedScale(
                        scale: selected ? 1.08 : 1,
                        duration: micro,
                        curve: ShopMotion.pop,
                        child: Icon(
                          icon,
                          size: 24,
                          color:
                              selected ? p.brandDeep : p.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedDefaultTextStyle(
                    duration: micro,
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                          color: selected ? p.ink : p.inkTertiary,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
