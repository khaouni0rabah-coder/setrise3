import 'package:flutter/material.dart';
import 'creator_tier.dart';

class CreatorStyle {
  final Color color;
  final double width;
  final bool glow;
  const CreatorStyle(
      {this.color = Colors.white, this.width = 2, this.glow = false});

  static final ValueNotifier<Map<String, CreatorStyle>> saved =
      ValueNotifier({});
  static CreatorStyle of(String id) =>
      saved.value[id] ?? CreatorStyle(color: CreatorStats.of(id).tier.color);
  static void save(String id, CreatorStyle s) =>
      saved.value = {...saved.value, id: s};
}

class CreatorStyleSheet extends StatefulWidget {
  final String userId;
  const CreatorStyleSheet({super.key, required this.userId});
  @override
  State<CreatorStyleSheet> createState() => _CreatorStyleSheetState();
}

class _CreatorStyleSheetState extends State<CreatorStyleSheet> {
  @override
  Widget build(BuildContext context) {
    final style = CreatorStyle.of(widget.userId);
    final tier = CreatorStats.of(widget.userId).tier;
    void set({Color? color, double? width, bool? glow}) => setState(() =>
        CreatorStyle.save(
            widget.userId,
            CreatorStyle(
                color: color ?? style.color,
                width: width ?? style.width,
                glow: glow ?? style.glow)));

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: style.color, width: style.width),
            boxShadow: [
              if (style.glow)
                BoxShadow(color: style.color, blurRadius: 24),
            ],
          ),
          child: const Icon(Icons.person, color: Colors.white, size: 44),
        ),
        const SizedBox(height: 20),
        Wrap(spacing: 12, children: [
          for (final t in CreatorTier.values)
            IconButton(
              tooltip: t.index > tier.index ? 'يحتاج ${t.label}' : t.label,
              onPressed:
                  t.index > tier.index ? null : () => set(color: t.color),
              icon: Icon(
                  t.index > tier.index ? Icons.lock : Icons.circle,
                  color: t.index > tier.index ? Colors.white24 : t.color,
                  size: 32),
            ),
        ]),
        Slider(
            min: 1,
            max: 6,
            value: style.width,
            activeColor: Colors.white,
            onChanged: (v) => set(width: v)),
        SwitchListTile(
          title: const Text('توهج (للنجوم)',
              style: TextStyle(color: Colors.white)),
          value: style.glow,
          onChanged:
              tier == CreatorTier.star ? (v) => set(glow: v) : null,
        ),
      ]),
    );
  }
}
