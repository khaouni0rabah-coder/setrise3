import 'package:flutter/material.dart';

import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';

/// شريط بحث المتجر: حقل + زر فلاتر بعداد نشط + لوحة اقتراحات منسدلة.
/// التأجيل وإلغاء الطلبات القديمة مسؤولية ShopController — هذا الودجت
/// عرضي بالكامل ويعكس حالته بأمانة.
class ShopSearchBar extends StatelessWidget {
  const ShopSearchBar({
    super.key,
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.onFilterTap,
    this.filterCount = 0,
    this.suggestions = const [],
    this.showSuggestions = false,
    this.onSuggestionTap,
    this.autoFocus = false,
    this.hintText = 'ابحث عن منتج، ماركة، فئة…',
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;
  final int filterCount;
  final List<String> suggestions;
  final bool showSuggestions;
  final ValueChanged<String>? onSuggestionTap;
  final bool autoFocus;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final fast = ShopMotion.d(context, ShopMotion.fast);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    final field = ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          autofocus: autoFocus,
          textInputAction: TextInputAction.search,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: text.bodyMedium!.copyWith(color: p.ink),
          decoration: InputDecoration(
            hintText: hintText,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            prefixIcon: const Icon(Icons.search_rounded, size: 22),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'مسح البحث',
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      controller.clear();
                      onClear?.call();
                    },
                  ),
          ),
        );
      },
    );

    final filterButton = onFilterTap == null
        ? null
        : SizedBox(
            width: 48,
            height: 48,
            child: Material(
              color: filterCount > 0 ? p.brandSoft : p.surface,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  ShopHaptics.select();
                  onFilterTap!();
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.tune_rounded,
                        color: filterCount > 0 ? p.brandDeep : p.inkSecondary),
                    if (filterCount > 0)
                      PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey(filterCount),
                          tween: Tween(begin: 0.5, end: 1),
                          duration: ShopMotion.d(context, ShopMotion.standard),
                          curve: ShopMotion.pop,
                          builder: (context, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: p.deal,
                              shape: BoxShape.circle,
                              border: Border.all(color: p.surface, width: 1.5),
                            ),
                            child: Center(
                              child: Text(
                                '$filterCount',
                                style: const TextStyle(
                                  fontSize: 9,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );

    final panel = AnimatedSize(
      duration: fast,
      curve: ShopMotion.enter,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: fast,
        child: showSuggestions && suggestions.isNotEmpty
            ? Container(
                key: const ValueKey('suggestions'),
                margin: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.outline),
                  boxShadow: [
                    BoxShadow(
                      color: p.scrim.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: suggestions.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, indent: 44, color: p.outline),
                  itemBuilder: (context, i) {
                    final s = suggestions[i];
                    return InkWell(
                      onTap: () => onSuggestionTap?.call(s),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 11),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded,
                                size: 16, color: p.inkTertiary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    text.bodyMedium!.copyWith(color: p.ink),
                              ),
                            ),
                            Icon(
                              rtl
                                  ? Icons.north_east_rounded
                                  : Icons.north_west_rounded,
                              size: 14,
                              color: p.inkTertiary,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              )
            : const SizedBox.shrink(key: ValueKey('no-suggestions')),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: field),
            if (filterButton != null) ...[
              const SizedBox(width: 8),
              filterButton,
            ],
          ],
        ),
        panel,
      ],
    );
  }
}
