// lib/features/chat/screens/widgets/reply_preview.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:creator_studio/core/theme/aurora.dart';
import 'package:creator_studio/features/chat/models/chat_models.dart';

class ReplyPreviewBar extends StatelessWidget {
  final ChatMessage replyTo;
  final VoidCallback onCancel;

  const ReplyPreviewBar({super.key, required this.replyTo, required this.onCancel});

  @override
  Widget build(BuildContext context) => Container(
    color: AuroraColors.ofContext(context).surfaceVariant,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(children: [
      Container(width: 3, height: 36,
        decoration: BoxDecoration(
          color: AuroraColors.ofContext(context).secondary,
          borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(replyTo.isMe ? 'أنت' : 'الطرف الآخر',
          style: TextStyle(color: AuroraColors.ofContext(context).secondary, fontSize: 12,
            fontWeight: FontWeight.w700)),
        Text(replyTo.text ?? '📎 Media', maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: AuroraColors.ofContext(context).textSecondary, fontSize: 13)),
      ])),
      CupertinoButton(padding: EdgeInsets.zero, onPressed: onCancel,
        child: Icon(CupertinoIcons.xmark_circle_fill,
          color: AuroraColors.ofContext(context).textSecondary, size: 20)),
    ]));
}

