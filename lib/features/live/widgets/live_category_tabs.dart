import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// تبويبات تصفية البثوث: الكل، الشائع، القريب، الألعاب، الدردشة.
class LiveCategoryTabs extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const LiveCategoryTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const tabs = <(String, IconData)>[
    ('الكل', Icons.grid_view_rounded),
    ('الشائع', Icons.local_fire_department_outlined),
    ('القريب', Icons.place_outlined),
    ('الألعاب', Icons.sports_esports_outlined),
    ('الدردشة', Icons.forum_outlined),
    ('الموسيقى', Icons.music_note_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (label, icon) = tabs[i];
          final active = selected == label;
          return Semantics(
            button: true,
            selected: active,
            label: label,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(label);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: active ? Colors.white : Colors.white10,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: active ? Colors.white : Colors.white14,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: active ? Colors.black : Colors.white70,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        color: active ? Colors.black : Colors.white70,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// بحث فوري في البثوث بالعنوان أو اسم المضيف أو الصنف.
class LiveSearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const LiveSearchField({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: TextField(
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'ابحث عن بث أو مضيف أو صنف',
          hintStyle: const TextStyle(color: Colors.white54),
          prefixIcon: const Icon(Icons.search, color: Colors.white54),
          filled: true,
          fillColor: Colors.white10,
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(999),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(999),
            borderSide: const BorderSide(color: Colors.white38),
          ),
        ),
      ),
    );
  }
}
