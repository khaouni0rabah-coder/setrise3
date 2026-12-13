// lib/features/chat/screens/conversations_screen.dart
// ✅ قائمة المحادثات — يُستدعى من BottomNav

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';
import 'package:setrise/features/chat/models/chat_models.dart';
import 'chat.dart';
import 'package:setrise/features/chat/screens/widgets/conversation_tile.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  final _convos = Conversation.getMockConversations();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Conversation> get _filtered => _query.isEmpty ? _convos
      : _convos.where((c) => c.name.toLowerCase().contains(_query)).toList();


  Future<void> _startNewLocalChat() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('محادثة محلية جديدة'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'اسم جهة الاتصال',
            hintText: 'مثال: صديق',
          ),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || name == null || name.trim().isEmpty) return;

    final id = 'local_${DateTime.now().microsecondsSinceEpoch}';
    final user = User(
      id: id,
      name: name.trim(),
      username: '@local_${id.substring(6)}',
      avatar: '👤',
      type: ConvType.friend,
    );
    final conversation = Conversation(
      id: id,
      user: user,
      type: ConvType.friend,
      updatedAt: DateTime.now(),
    );
    setState(() {
      _convos.insert(0, conversation);
      _query = '';
      _searchCtrl.clear();
    });
    _openChat(conversation);
  }

  void _openChat(Conversation c) {
    Navigator.push(context, CupertinoPageRoute(
      builder: (_) => ChatScreen(conversation: c)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuroraColors.ofContext(context).background,
      body: CustomScrollView(slivers: [
        // ── Header ───────────────────────────────────────
        CupertinoSliverNavigationBar(
          backgroundColor: AuroraColors.ofContext(context).background,
          largeTitle: const Text('Messages'),
          trailing: CupertinoButton(padding: EdgeInsets.zero,
            onPressed: _startNewLocalChat,
            child: Icon(CupertinoIcons.pencil_circle_fill,
              color: AuroraColors.ofContext(context).secondary, size: 28))),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'محادثات معاينة محلية: الرسائل النصية تُحفظ على هذا الجهاز فقط ولا تصل إلى مستخدم آخر.',
              style: TextStyle(color: AuroraColors.ofContext(context).textSecondary, fontSize: 11),
            ),
          ),
        ),

        // ── Search ────────────────────────────────────────
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: CupertinoSearchTextField(
            controller: _searchCtrl,
            placeholder: 'Search',
            onChanged: (v) => setState(() => _query = v.toLowerCase())))),

        // ── Pinned & Conversations ────────────────────────
        SliverList(delegate: SliverChildBuilderDelegate(
          (_, i) {
            final c = _filtered[i];
            return Column(children: [
              ConversationTile(conversation: c, onTap: () => _openChat(c)),
              Divider(height: 0.5, indent: 72, color: AuroraColors.ofContext(context).divider),
            ]);
          },
          childCount: _filtered.length)),

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ]),
    );
  }
}

