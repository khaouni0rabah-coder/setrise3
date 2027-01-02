import '../models/chat_message.dart';
import 'chat_media_service.dart';

/// Formats single messages or multi-selection batches for clipboard copy,
/// forwarding previews, and structured text sharing.
abstract final class ChatExportService {
  static String formatMessageForCopy(
    ChatMessage message, {
    required String senderName,
  }) {
    final buffer = StringBuffer();
    final time = ChatMediaService.formatTimeOfDay(message.createdAt);
    buffer.write('[$time] $senderName: ');
    final body = ChatMessage.snippetFor(
      kind: message.kind,
      text: message.text,
      attachments: message.attachments,
      poll: message.poll,
      location: message.location,
      contact: message.contact,
      sticker: message.sticker,
      isDeleted: message.isDeleted,
    );
    buffer.write(body);
    return buffer.toString();
  }

  static String formatBatchForForward({
    required List<ChatMessage> messages,
    required String Function(String senderId) resolveSenderName,
    String? senderComment,
  }) {
    final buffer = StringBuffer();
    if (senderComment != null && senderComment.trim().isNotEmpty) {
      buffer.writeln(senderComment.trim());
      buffer.writeln();
    }
    final ordered = List<ChatMessage>.from(messages)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final msg in ordered) {
      final sender = resolveSenderName(msg.senderId);
      final text = ChatMessage.snippetFor(
        kind: msg.kind,
        text: msg.text,
        attachments: msg.attachments,
        poll: msg.poll,
        location: msg.location,
        contact: msg.contact,
        sticker: msg.sticker,
        isDeleted: msg.isDeleted,
      );
      buffer.writeln('• $sender: $text');
    }
    return buffer.toString().trim();
  }

  static String buildForwardPreviewSnippet(List<ChatMessage> messages) {
    if (messages.isEmpty) return '';
    if (messages.length == 1) {
      final m = messages.first;
      return ChatMessage.snippetFor(
        kind: m.kind,
        text: m.text,
        attachments: m.attachments,
        poll: m.poll,
        location: m.location,
        contact: m.contact,
        sticker: m.sticker,
        isDeleted: m.isDeleted,
      );
    }
    final mediaCount = messages.where((m) => m.kind.isMedia).length;
    if (mediaCount == messages.length) return '${messages.length} وسائط محددة';
    return '${messages.length} رسائل محددة';
  }
}
