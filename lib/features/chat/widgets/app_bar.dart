// lib/features/chat/widgets/app_bar.dart
//
// شريط علوي مرن للشات — يدعم title + subtitle + leading + actions
// محدَّث ليتوافق مع معطيات ChatScreen (subtitle + leading)
// الألوان من ChatColors (Aurora aliases) — لا ألوان يدوية.

import 'package:flutter/material.dart';
import '../theme/colors.dart';

class ChatAppBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final VoidCallback? onSearchTap;
  final VoidCallback? onTitleTap;

  const ChatAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.onSearchTap,
    this.onTitleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // زر الرجوع أو أي widget مخصص
          if (leading != null) leading!,

          // عنوان + subtitle قابل للنقر
          Expanded(
            child: GestureDetector(
              onTap: onTitleTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: ChatColors.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: ChatColors.text2,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ),

          // أيقونة البحث (اختيارية)
          if (onSearchTap != null)
            IconButton(
              icon: const Icon(Icons.search, color: ChatColors.accent, size: 24),
              onPressed: onSearchTap,
            ),

          // أزرار إضافية (مكالمة، فيديو, ...)
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}
