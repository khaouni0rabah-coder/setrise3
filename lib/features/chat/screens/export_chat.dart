import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../theme/colors.dart';

class ExportChatScreen extends StatelessWidget {
  final List<Message> messages;
  const ExportChatScreen({super.key, this.messages = const <Message>[]});

  String _asText() => messages.map((message) {
        final body = message.text ?? message.mediaEmoji ?? '[${message.type.name}]';
        return '[${message.timeText}] ${message.isMe ? 'أنا' : message.senderId}: $body';
      }).join('\n');

  String _asJson() => const JsonEncoder.withIndent('  ').convert(
        messages.map((message) => <String, dynamic>{
          'id': message.id,
          'senderId': message.senderId,
          'type': message.type.name,
          'text': message.text,
          'createdAt': message.createdAt.toIso8601String(),
          'status': message.status.name,
          'isStarred': message.isStarred,
          'reactions': message.reactions
              .map((reaction) => <String, dynamic>{
                    'emoji': reaction.emoji,
                    'count': reaction.count,
                    'mine': reaction.mine,
                  })
              .toList(),
        }).toList(),
      );

  Future<void> _copy(BuildContext context, String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم نسخ تصدير $label إلى الحافظة.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: ChatColors.text),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'تصدير المحادثة',
                    style: TextStyle(
                      color: ChatColors.text,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _Section(
                    title: 'تصدير الرسائل المحلية',
                    children: [
                      ListTile(
                        title: const Text('نسخ TXT', style: TextStyle(color: ChatColors.text)),
                        leading: const Icon(Icons.text_snippet, color: ChatColors.accent),
                        onTap: messages.isEmpty
                            ? null
                            : () => _copy(context, _asText(), 'TXT'),
                      ),
                      ListTile(
                        title: const Text('نسخ JSON', style: TextStyle(color: ChatColors.text)),
                        leading: const Icon(Icons.code, color: ChatColors.text2),
                        onTap: messages.isEmpty
                            ? null
                            : () => _copy(context, _asJson(), 'JSON'),
                      ),
                      ListTile(
                        title: const Text('PDF', style: TextStyle(color: ChatColors.text)),
                        leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                        subtitle: const Text('تصدير PDF غير مضاف بعد', style: TextStyle(color: ChatColors.text2)),
                        enabled: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'التصدير يحتوي الرسائل المحفوظة على هذا الجهاز فقط. لا توجد رسائل سحابية أو محادثات متزامنة في هذه النسخة.',
                    style: const TextStyle(color: ChatColors.text2, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: ChatColors.text2, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(color: ChatColors.surface, borderRadius: BorderRadius.circular(14)),
            child: Column(children: children),
          ),
        ],
      );
}
