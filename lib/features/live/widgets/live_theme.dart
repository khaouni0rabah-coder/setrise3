import 'package:flutter/material.dart';

/// لون المستخدم: يظهر على العناصر المفعّلة فقط.
class LiveTheme {
  static final accent = ValueNotifier<Color>(Colors.white);

  static const colors = [
    Colors.white,
    Color(0xFF2EC4B6),
    Color(0xFF4CC9F0),
    Color(0xFF8B7CFF),
    Color(0xFFFF6B8A),
    Color(0xFFFFB454),
  ];
}

/// أيقونة بدون خلفية، بظل خفيف وحركة ضغط.
class LiveIcon extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  const LiveIcon(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap,
      this.active = false});
  @override
  State<LiveIcon> createState() => _LiveIconState();
}

class _LiveIconState extends State<LiveIcon> {
  bool _down = false;

  void _press(bool value) => setState(() => _down = value);

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _press(true),
        onPointerUp: (_) => _press(false),
        onPointerCancel: (_) => _press(false),
        child: IconButton(
          tooltip: widget.label,
          onPressed: widget.onTap,
          icon: AnimatedScale(
            scale: _down ? 0.82 : 1,
            duration: const Duration(milliseconds: 120),
            child: ValueListenableBuilder<Color>(
              valueListenable: LiveTheme.accent,
              builder: (_, c, __) => Icon(
                widget.icon,
                size: 27,
                color: widget.active ? c : Colors.white,
                shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
              ),
            ),
          ),
        ),
      );
}

class LiveThemePicker extends StatelessWidget {
  const LiveThemePicker({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: ValueListenableBuilder<Color>(
          valueListenable: LiveTheme.accent,
          builder: (_, selected, __) => Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final c in LiveTheme.colors)
                GestureDetector(
                  onTap: () => LiveTheme.accent.value = c,
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: c,
                    child: c == selected
                        ? const Icon(Icons.check, color: Colors.black)
                        : null,
                  ),
                ),
            ],
          ),
        ),
      );
}
