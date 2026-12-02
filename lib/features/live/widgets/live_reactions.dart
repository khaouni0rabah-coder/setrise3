import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// أزرار تفاعل سريع في غرفة البث (إعجاب/تعليق/مشاركة قلب).
class LiveReactions extends StatelessWidget {
  final VoidCallback onLike;
  final VoidCallback onComment;

  const LiveReactions({super.key, required this.onLike, required this.onComment});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _btn(Icons.favorite, LiveColors.accent, onLike),
      const SizedBox(width: 10),
      _btn(Icons.chat_bubble, LiveColors.text2, onComment),
    ],
  );

  Widget _btn(IconData icon, Color color, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        color: LiveColors.surface.withOpacity(0.8), shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    ),
  );
}
