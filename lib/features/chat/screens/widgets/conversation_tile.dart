// lib/features/chat/screens/widgets/conversation_tile.dart

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:setrise/core/theme/aurora.dart';
import 'package:setrise/features/chat/models/chat_models.dart';

class ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;

  const ConversationTile(
      {super.key, required this.conversation, required this.onTap});

  String _timeAgo(DateTime? d) {
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.inDays >= 7) return '${d.day}/${d.month}';
    if (diff.inDays >= 1) return '${diff.inDays}d';
    if (diff.inHours >= 1) return '${diff.inHours}h';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m';
    return 'now';
  }

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    final hasUnread = c.unreadCount > 0;

    return GestureDetector(
        onTap: onTap,
        child: Container(
            color: AuroraColors.ofContext(context).surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [
              // Avatar
              Stack(children: [
                CircleAvatar(
                    radius: 28,
                    backgroundColor:
                        AuroraColors.ofContext(context).surfaceVariant,
                    child: Text(c.name[0],
                        style: TextStyle(
                            color: AuroraColors.ofContext(context).textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 20))),
                if (c.isOnline)
                  Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                              color: AuroraColors.ofContext(context).success,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color:
                                      AuroraColors.ofContext(context).surface,
                                  width: 2)))),
              ]),
              const SizedBox(width: 12),

              // Info
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      if (c.isPinned)
                        Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Icon(CupertinoIcons.pin_fill,
                                size: 12,
                                color: AuroraColors.ofContext(context)
                                    .textSecondary)),
                      Flexible(
                          child: Text(c.name,
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AuroraColors.ofContext(context)
                                      .textPrimary),
                              overflow: TextOverflow.ellipsis)),
                      if (c.isVerified) ...[
                        const SizedBox(width: 3),
                        Icon(Icons.verified_rounded,
                            color: AuroraColors.ofContext(context).secondary,
                            size: 14)
                      ],
                      const Spacer(),
                      Text(_timeAgo(c.lastMessageTime),
                          style: TextStyle(
                              fontSize: 13,
                              color: hasUnread
                                  ? AuroraColors.ofContext(context).secondary
                                  : AuroraColors.ofContext(context)
                                      .textSecondary)),
                    ]),
                    const SizedBox(height: 3),
                    Row(children: [
                      // Sent status ticks
                      if (c.lastMessageStatus != null) ...[
                        Icon(
                            c.lastMessageStatus == MessageStatus.read
                                ? CupertinoIcons.checkmark_alt
                                : CupertinoIcons.checkmark,
                            size: 13,
                            color: c.lastMessageStatus == MessageStatus.read
                                ? AuroraColors.ofContext(context).secondary
                                : AuroraColors.ofContext(context)
                                    .textSecondary),
                        const SizedBox(width: 3),
                      ],
                      if (c.isMuted)
                        Padding(
                            padding: const EdgeInsets.only(right: 3),
                            child: Icon(CupertinoIcons.bell_slash,
                                size: 13,
                                color: AuroraColors.ofContext(context)
                                    .textSecondary)),
                      Expanded(
                          child: Text(c.lastMessageText ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: hasUnread
                                      ? AuroraColors.ofContext(context)
                                          .textPrimary
                                      : AuroraColors.ofContext(context)
                                          .textSecondary,
                                  fontWeight: hasUnread
                                      ? FontWeight.w500
                                      : FontWeight.normal))),
                      if (hasUnread)
                        Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                                color: c.isMuted
                                    ? AuroraColors.ofContext(context)
                                        .textDisabled
                                    : AuroraColors.ofContext(context).primary,
                                shape: BoxShape.circle),
                            child: Center(
                                child: Text('${c.unreadCount}',
                                    style: TextStyle(
                                        color: AuroraColors.ofContext(context)
                                            .onPrimary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700)))),
                    ]),
                  ])),
            ])));
  }
}
