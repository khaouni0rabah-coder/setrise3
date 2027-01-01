import 'package:flutter/foundation.dart';

import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../models/chat_message.dart';
import '../models/chat_user.dart';

/// Match summary for an in-conversation or cross-conversation message search.
@immutable
class ChatMessageSearchResult {
  const ChatMessageSearchResult({
    required this.messageId,
    required this.snippet,
    required this.matchIndex,
    this.conversationId,
  });

  final String messageId;
  final String snippet;
  final int matchIndex;
  final String? conversationId;
}

/// Fast local filtering & search service across inbox conversations, folders,
/// and individual message threads.
class ChatSearchService {
  const ChatSearchService();

  List<ChatConversation> filterByFolder({
    required List<ChatConversation> conversations,
    required ChatFolderFilter folder,
  }) =>
      conversations.where((conv) {
        if (conv.isArchived) return false;
        return switch (folder) {
          ChatFolderFilter.all => true,
          ChatFolderFilter.personal => conv.type == ConversationType.direct,
          ChatFolderFilter.groups => conv.type == ConversationType.group,
          ChatFolderFilter.channels => conv.type == ConversationType.channel,
          ChatFolderFilter.unread => conv.unreadCount > 0,
        };
      }).toList(growable: false);

  int unreadCountForFolder({
    required List<ChatConversation> conversations,
    required ChatFolderFilter folder,
  }) {
    var count = 0;
    for (final conv in conversations) {
      if (conv.isArchived) continue;
      final matches = switch (folder) {
        ChatFolderFilter.all => true,
        ChatFolderFilter.personal => conv.type == ConversationType.direct,
        ChatFolderFilter.groups => conv.type == ConversationType.group,
        ChatFolderFilter.channels => conv.type == ConversationType.channel,
        ChatFolderFilter.unread => conv.unreadCount > 0,
      };
      if (matches && conv.unreadCount > 0) count += conv.unreadCount;
    }
    return count;
  }

  List<ChatConversation> searchConversations({
    required List<ChatConversation> conversations,
    required Map<String, List<ChatMessage>> messagesByConversation,
    required Map<String, ChatUser> users,
    required String query,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return conversations;

    final results = <ChatConversation>[];
    for (final conv in conversations) {
      if (conv.isArchived) continue;
      final matchesHeader = conv.title.toLowerCase().contains(normalized) ||
          conv.username.toLowerCase().contains(normalized) ||
          conv.subtitle.toLowerCase().contains(normalized);
      if (matchesHeader) {
        results.add(conv);
        continue;
      }
      final thread = messagesByConversation[conv.id];
      if (thread != null && thread.any((m) => _messageMatches(m, normalized))) {
        results.add(conv);
        continue;
      }
      if (conv.isDirect) {
        for (final memberId in conv.memberIds) {
          final user = users[memberId];
          if (user != null &&
              (user.displayName.toLowerCase().contains(normalized) ||
                  user.username.toLowerCase().contains(normalized))) {
            results.add(conv);
            break;
          }
        }
      }
    }
    return results;
  }

  List<ChatMessageSearchResult> searchInThread({
    required List<ChatMessage> messages,
    required String query,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const <ChatMessageSearchResult>[];

    final results = <ChatMessageSearchResult>[];
    for (final msg in messages) {
      if (msg.isDeleted) continue;
      if (_messageMatches(msg, normalized)) {
        results.add(
          ChatMessageSearchResult(
            messageId: msg.id,
            conversationId: msg.conversationId,
            snippet: ChatMessage.snippetFor(
              kind: msg.kind,
              text: msg.text,
              attachments: msg.attachments,
              poll: msg.poll,
              location: msg.location,
              contact: msg.contact,
              sticker: msg.sticker,
              isDeleted: msg.isDeleted,
            ),
            matchIndex: results.length,
          ),
        );
      }
    }
    return List<ChatMessageSearchResult>.unmodifiable(results);
  }

  /// Searches across all loaded threads and returns ordered global hits.
  List<ChatMessageSearchResult> searchAllMessages({
    required Map<String, List<ChatMessage>> messagesByConversation,
    required String query,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const <ChatMessageSearchResult>[];
    final results = <ChatMessageSearchResult>[];
    for (final entry in messagesByConversation.entries) {
      for (final msg in entry.value) {
        if (msg.isDeleted || !_messageMatches(msg, normalized)) continue;
        results.add(
          ChatMessageSearchResult(
            messageId: msg.id,
            conversationId: entry.key,
            snippet: ChatMessage.snippetFor(
              kind: msg.kind,
              text: msg.text,
              attachments: msg.attachments,
              poll: msg.poll,
              location: msg.location,
              contact: msg.contact,
              sticker: msg.sticker,
              isDeleted: msg.isDeleted,
            ),
            matchIndex: results.length,
          ),
        );
      }
    }
    return List<ChatMessageSearchResult>.unmodifiable(results);
  }

  bool _messageMatches(ChatMessage message, String normalized) {
    if (message.text.toLowerCase().contains(normalized)) return true;
    if (message.replyTo?.snippet.toLowerCase().contains(normalized) ?? false) {
      return true;
    }
    if (message.sticker?.label.toLowerCase().contains(normalized) ?? false) {
      return true;
    }
    for (final att in message.attachments) {
      if (att.caption.toLowerCase().contains(normalized) ||
          (att.fileName?.toLowerCase().contains(normalized) ?? false)) {
        return true;
      }
    }
    if (message.poll?.question.toLowerCase().contains(normalized) ?? false) {
      return true;
    }
    if (message.location?.title.toLowerCase().contains(normalized) ?? false) {
      return true;
    }
    if (message.contact?.displayName.toLowerCase().contains(normalized) ?? false) {
      return true;
    }
    return false;
  }
}
