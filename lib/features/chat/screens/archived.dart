// lib/features/chat/screens/archived.dart
//
// شاشة المحادثات المؤرشفة — تعرض المحادثات التي أرشيفها المستخدم
// تم إنشاؤها لأن inbox.dart يستوردها لكنها كانت مفقودة

import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../models/models.dart';
import '../data/conversations.dart';
import '../widgets/tile.dart';
import 'chat.dart';

class ArchivedScreen extends StatefulWidget {
  const ArchivedScreen({super.key});

  @override
  State<ArchivedScreen> createState() => _ArchivedScreenState();
}

class _ArchivedScreenState extends State<ArchivedScreen> {
  late List<Conversation> _archived;

  @override
  void initState() {
    super.initState();
    // محاكاة: نضع علامة isArchived على أول محادثتين كمحادثات مؤرشفة
    _archived = mockConversations().where((c) => c.isArchived).toList();
    if (_archived.isEmpty) {
      // إن لم توجد بيانات مؤرشفة، نعرض محادثة وهمية للعرض
      _archived = mockConversations().take(1).map((c) => Conversation(
        id: c.id,
        user: c.user,
        type: c.type,
        groupName: c.groupName,
        groupAvatar: c.groupAvatar,
        membersCount: c.membersCount,
        lastMessage: c.lastMessage,
        unread: 0,
        isArchived: true,
        isMuted: c.isMuted,
        isPinned: c.isPinned,
        updatedAt: c.updatedAt,
      )).toList();
    }
  }

  void _openChat(Conversation conv) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(conversation: conv)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // شريط علوي
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: ChatColors.text),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'المؤرشفة',
                    style: TextStyle(
                      color: ChatColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  if (_archived.isNotEmpty)
                    Text(
                      '${_archived.length}',
                      style: const TextStyle(color: ChatColors.text2, fontSize: 13),
                    ),
                ],
              ),
            ),
            // قائمة المحادثات المؤرشفة
            Expanded(
              child: _archived.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.archive_outlined, size: 64, color: ChatColors.text2),
                          SizedBox(height: 12),
                          Text('لا توجد محادثات مؤرشفة',
                              style: TextStyle(color: ChatColors.text2)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _archived.length,
                      itemBuilder: (ctx, i) => ConversationTile(
                        conversation: _archived[i],
                        onTap: () => _openChat(_archived[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
