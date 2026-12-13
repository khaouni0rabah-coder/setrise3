// lib/features/chat/screens/widgets/chat_app_bar.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';
import 'package:setrise/features/chat/models/chat_models.dart';
import 'package:setrise/features/chat/screens/call.dart';
import 'package:setrise/features/chat/screens/profile.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Conversation conversation;
  final VoidCallback onSearchTap;

  const ChatAppBar({
    super.key, required this.conversation, required this.onSearchTap});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AuroraColors.ofContext(context).surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 0,
      leading: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => Navigator.pop(context),
        child: Row(children: [
          SizedBox(width: 4),
          Icon(CupertinoIcons.chevron_left, color: AuroraColors.ofContext(context).secondary, size: 20),
          Text('Back', style: TextStyle(color: AuroraColors.ofContext(context).secondary, fontSize: 16)),
        ])),
      leadingWidth: 80,
      title: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProfileScreen(user: conversation.user)),
        ),
        child: Row(children: [
          Stack(children: [
            CircleAvatar(radius: 18,
              backgroundColor: AuroraColors.ofContext(context).surfaceVariant,
              child: Text(conversation.name[0],
                style: TextStyle(color: AuroraColors.ofContext(context).textPrimary,
                  fontWeight: FontWeight.w700))),
            if (conversation.isOnline)
              Positioned(bottom: 0, right: 0,
                child: Container(width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: AuroraColors.ofContext(context).success, shape: BoxShape.circle,
                    border: Border.all(color: AuroraColors.ofContext(context).surface, width: 1.5)))),
          ]),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(conversation.name,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,
                  color: AuroraColors.ofContext(context).textPrimary), overflow: TextOverflow.ellipsis)),
              if (conversation.isVerified) ...[
                const SizedBox(width: 4),
                Icon(Icons.verified_rounded, color: AuroraColors.ofContext(context).secondary, size: 14)],
            ]),
            Text(conversation.isOnline ? 'Online' : 'Last seen recently',
              style: TextStyle(fontSize: 12, color: AuroraColors.ofContext(context).textSecondary)),
          ])),
        ])),
      actions: [
        CupertinoButton(padding: EdgeInsets.zero,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CallScreen(user: conversation.user, isVideo: false),
            ),
          ),
          child: Icon(CupertinoIcons.phone_fill,
            color: AuroraColors.ofContext(context).secondary, size: 22)),
        CupertinoButton(padding: EdgeInsets.zero,
          onPressed: onSearchTap,
          child: Icon(CupertinoIcons.search,
            color: AuroraColors.ofContext(context).secondary, size: 22)),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(preferredSize: const Size.fromHeight(0.5),
        child: Divider(height: 0.5, thickness: 0.5,
          color: AuroraColors.ofContext(context).divider.withOpacity(0.1))),
    );
  }
}

