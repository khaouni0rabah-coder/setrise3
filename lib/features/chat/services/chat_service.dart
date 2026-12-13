import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// On-device chat storage for the current prototype.
///
/// This service persists text messages on this device only. It is not a cloud
/// transport, does not provide end-to-end encryption, and does not synchronize
/// with another user or device.
class ChatService {
  static const String _keyPrefix = 'setrise.chat.local.v1.';

  Future<List<Conversation>> fetchInbox() async {
    // The inbox is still populated with clearly documented preview fixtures.
    return Conversation.getMockConversations();
  }

  Future<List<Message>> fetchMessages(String conversationId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_messageKey(conversationId));
    if (raw == null || raw.isEmpty) return <Message>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Message>[];
      return decoded
          .whereType<Map>()
          .map((item) => _messageFromJson(Map<String, dynamic>.from(item)))
          .toList(growable: true);
    } on FormatException {
      return <Message>[];
    } on TypeError {
      return <Message>[];
    }
  }

  Future<void> saveMessages(
    String conversationId,
    List<Message> messages,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(messages.map(_messageToJson).toList());
    await prefs.setString(_messageKey(conversationId), encoded);
  }

  Future<void> sendMessage(
    Message message, {
    String conversationId = 'local-default',
  }) async {
    final messages = await fetchMessages(conversationId);
    if (messages.any((item) => item.id == message.id)) return;
    messages.add(message.copyWith(status: MsgStatus.sent));
    await saveMessages(conversationId, messages);
  }

  String _messageKey(String conversationId) =>
      '$_keyPrefix${Uri.encodeComponent(conversationId)}';

  Map<String, dynamic> _messageToJson(Message message, {int depth = 0}) {
    final reply = depth < 2 && message.replyTo != null
        ? _messageToJson(message.replyTo!, depth: depth + 1)
        : null;
    return <String, dynamic>{
      'id': message.id,
      'senderId': message.senderId,
      'type': message.type.name,
      'text': message.text,
      'mediaEmoji': message.mediaEmoji,
      'fileName': message.fileName,
      'fileExt': message.fileExt,
      'fileSize': message.fileSize,
      'audioDuration': message.audioDuration,
      'locationName': message.locationName,
      'replyTo': reply,
      'status': message.status.name,
      'createdAt': message.createdAt.toIso8601String(),
      'isDeleted': message.isDeleted,
      'isStarred': message.isStarred,
      'isForwarded': message.isForwarded,
      'reactions': message.reactions
          .map((reaction) => <String, dynamic>{
                'emoji': reaction.emoji,
                'count': reaction.count,
                'mine': reaction.mine,
              })
          .toList(),
    };
  }

  Message _messageFromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? MsgType.text.name;
    final statusName = json['status'] as String? ?? MsgStatus.sent.name;
    final replyJson = json['replyTo'];
    final reactionsJson = json['reactions'];
    return Message(
      id: json['id'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      type: MsgType.values.firstWhere(
        (value) => value.name == typeName,
        orElse: () => MsgType.text,
      ),
      text: json['text'] as String?,
      mediaEmoji: json['mediaEmoji'] as String?,
      fileName: json['fileName'] as String?,
      fileExt: json['fileExt'] as String?,
      fileSize: (json['fileSize'] as num?)?.toInt(),
      audioDuration: (json['audioDuration'] as num?)?.toInt(),
      locationName: json['locationName'] as String?,
      replyTo: replyJson is Map
          ? _messageFromJson(Map<String, dynamic>.from(replyJson))
          : null,
      status: MsgStatus.values.firstWhere(
        (value) => value.name == statusName,
        orElse: () => MsgStatus.sent,
      ),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isDeleted: json['isDeleted'] as bool? ?? false,
      isStarred: json['isStarred'] as bool? ?? false,
      isForwarded: json['isForwarded'] as bool? ?? false,
      reactions: reactionsJson is List
          ? reactionsJson.whereType<Map>().map((item) {
              final value = Map<String, dynamic>.from(item);
              return Reaction(
                emoji: value['emoji'] as String? ?? '',
                count: (value['count'] as num?)?.toInt() ?? 1,
                mine: value['mine'] as bool? ?? false,
              );
            }).toList()
          : <Reaction>[],
    );
  }
}
