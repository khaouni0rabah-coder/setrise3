import 'dart:async';
import 'dart:math';

import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../models/chat_message.dart';
import '../models/chat_user.dart';
import 'chat_seed_data.dart';

/// Bootstrap snapshot returned when initializing the chat feature.
class ChatBootstrapSnapshot {
  const ChatBootstrapSnapshot({
    required this.currentUserId,
    required this.users,
    required this.conversations,
    required this.messagesByConversation,
    required this.notes,
    required this.calls,
  });

  final String currentUserId;
  final List<ChatUser> users;
  final List<ChatConversation> conversations;
  final Map<String, List<ChatMessage>> messagesByConversation;
  final List<ChatNoteItem> notes;
  final List<ChatCallEntry> calls;
}

/// Abstract persistence & transport contract for the SetRise Chat feature.
///
/// Implement this interface with the host SetRise 3 REST/WebSocket/Firebase
/// backend while keeping controllers and widgets unchanged.
abstract class ChatRepository {
  String get currentUserId;

  Future<ChatBootstrapSnapshot> loadBootstrap();
  Future<List<ChatMessage>> loadMessages(String conversationId);

  /// Sends a message idempotently keyed by [ChatMessage.clientMessageId].
  Future<ChatMessage> sendMessage(ChatMessage message);

  Future<ChatMessage> editMessage({
    required String conversationId,
    required String messageId,
    required String newText,
  });

  Future<void> deleteMessages({
    required String conversationId,
    required Set<String> messageIds,
  });

  Future<void> restoreMessages({
    required String conversationId,
    required List<ChatMessage> messages,
  });

  Future<ChatMessage> toggleReaction({
    required String conversationId,
    required String messageId,
    required String emoji,
    required String userId,
  });

  Future<ChatMessage> votePoll({
    required String conversationId,
    required String messageId,
    required String optionId,
    required String userId,
  });

  Future<ChatMessage> togglePinMessage({
    required String conversationId,
    required String messageId,
  });

  Future<ChatMessage> toggleStarMessage({
    required String conversationId,
    required String messageId,
  });

  Future<void> markConversationRead(String conversationId);
  Future<void> setConversationPinned(String conversationId, bool isPinned);
  Future<void> setConversationMuted(String conversationId, bool isMuted);
  Future<void> saveDraft(String conversationId, String draftText);

  Future<ChatConversation> createConversation({
    required ConversationType type,
    required String title,
    String username = '',
    String bio = '',
    List<String> memberIds = const <String>[],
    bool canPostInChannel = true,
    List<int> avatarSignature = const <int>[0xFF2E333C, 0xFF14171D],
    bool isPublic = false,
    String inviteCode = '',
    String? linkedDiscussionId,
  });

  /// Persists a mutated conversation (members, admins, rights, visibility,
  /// invite code, slow mode...). Upserts, so it also restores a deleted
  /// conversation for undo.
  Future<void> updateConversation(ChatConversation conversation);

  /// Removes a conversation and its messages. Returns the removed
  /// conversation so callers can offer undo, or null if it did not exist.
  Future<ChatConversation?> deleteConversation(String conversationId);

  Future<List<ChatNoteItem>> updateNote({
    required String userId,
    required String text,
  });
}

/// Deterministic in-memory implementation of [ChatRepository].
///
/// Used as the local default when no remote SetRise backend is attached.
/// Preserves full idempotency, undo restoration, and honest error reporting.
class InMemoryChatRepository implements ChatRepository {
  InMemoryChatRepository({
    this.simulatedLatency = const Duration(milliseconds: 90),
    Random? random,
  }) : _random = random ?? Random();

  final Duration simulatedLatency;
  final Random _random;

  final Map<String, ChatUser> _users = <String, ChatUser>{};
  final Map<String, ChatConversation> _conversations = <String, ChatConversation>{};
  final Map<String, List<ChatMessage>> _messages = <String, List<ChatMessage>>{};
  final List<ChatCallEntry> _calls = <ChatCallEntry>[];
  List<ChatNoteItem> _notes = <ChatNoteItem>[];
  bool _initialized = false;

  Future<void> _tick() async {
    if (simulatedLatency > Duration.zero) await Future<void>.delayed(simulatedLatency);
  }

  void _ensureInitialized() {
    if (_initialized) return;
    for (final user in ChatSeedData.buildUsers()) {
      _users[user.id] = user;
    }
    final seededMessages = ChatSeedData.buildMessages();
    for (final conv in ChatSeedData.buildConversations()) {
      final thread = List<ChatMessage>.from(
        seededMessages[conv.id] ?? const <ChatMessage>[],
      );
      _messages[conv.id] = thread;
      _conversations[conv.id] = conv.copyWith(
        lastMessage: thread.isNotEmpty ? thread.last : null,
      );
    }
    _notes = List<ChatNoteItem>.from(ChatSeedData.buildNotes());
    _calls
      ..clear()
      ..addAll(ChatSeedData.buildCalls());
    _initialized = true;
  }

  @override
  String get currentUserId => ChatSeedData.currentUserId;

  @override
  Future<ChatBootstrapSnapshot> loadBootstrap() async {
    await _tick();
    _ensureInitialized();
    final sorted = _sortConversations(_conversations.values.toList());
    return ChatBootstrapSnapshot(
      currentUserId: currentUserId,
      users: List<ChatUser>.unmodifiable(_users.values),
      conversations: List<ChatConversation>.unmodifiable(sorted),
      messagesByConversation: Map<String, List<ChatMessage>>.unmodifiable(
        <String, List<ChatMessage>>{
          for (final e in _messages.entries)
            e.key: List<ChatMessage>.unmodifiable(e.value),
        },
      ),
      notes: List<ChatNoteItem>.unmodifiable(_notes),
      calls: List<ChatCallEntry>.unmodifiable(_calls),
    );
  }

  @override
  Future<List<ChatMessage>> loadMessages(String conversationId) async {
    await _tick();
    _ensureInitialized();
    return List<ChatMessage>.unmodifiable(
      _messages[conversationId] ?? const <ChatMessage>[],
    );
  }

  @override
  Future<ChatMessage> sendMessage(ChatMessage message) async {
    await _tick();
    _ensureInitialized();
    final thread = _messages.putIfAbsent(message.conversationId, () => <ChatMessage>[]);

    // Idempotency guard: update in place when retrying the same clientMessageId.
    final existingIndex =
        thread.indexWhere((m) => m.clientMessageId == message.clientMessageId);
    final accepted = message.copyWith(
      id: existingIndex >= 0
          ? thread[existingIndex].id
          : 'm_${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(9999)}',
      status: MessageDeliveryStatus.sent,
      clearFailureReason: true,
    );
    if (existingIndex >= 0) {
      thread[existingIndex] = accepted;
    } else {
      thread.add(accepted);
    }
    _syncLastMessage(message.conversationId);
    return accepted;
  }

  @override
  Future<ChatMessage> editMessage({
    required String conversationId,
    required String messageId,
    required String newText,
  }) async {
    await _tick();
    _ensureInitialized();
    final thread = _messages[conversationId];
    if (thread == null) throw StateError('Conversation $conversationId not found.');
    final index = thread.indexWhere((m) => m.id == messageId);
    if (index < 0) throw StateError('Message $messageId not found.');
    final updated = thread[index].copyWith(text: newText.trim(), editedAt: DateTime.now());
    thread[index] = updated;
    _syncLastMessage(conversationId);
    return updated;
  }

  @override
  Future<void> deleteMessages({
    required String conversationId,
    required Set<String> messageIds,
  }) async {
    await _tick();
    _ensureInitialized();
    final thread = _messages[conversationId];
    if (thread == null) return;
    thread.removeWhere((m) => messageIds.contains(m.id));
    final conv = _conversations[conversationId];
    if (conv != null) {
      _conversations[conversationId] = conv.copyWith(
        pinnedMessageIds: conv.pinnedMessageIds
            .where((id) => !messageIds.contains(id))
            .toList(growable: false),
        lastMessage: thread.isNotEmpty ? thread.last : null,
        clearLastMessage: thread.isEmpty,
      );
    }
  }

  @override
  Future<void> restoreMessages({
    required String conversationId,
    required List<ChatMessage> messages,
  }) async {
    await _tick();
    _ensureInitialized();
    final thread = _messages.putIfAbsent(conversationId, () => <ChatMessage>[]);
    final existingIds = thread.map((m) => m.id).toSet();
    for (final msg in messages) {
      if (!existingIds.contains(msg.id)) thread.add(msg);
    }
    thread.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _syncLastMessage(conversationId);
  }

  @override
  Future<ChatMessage> toggleReaction({
    required String conversationId,
    required String messageId,
    required String emoji,
    required String userId,
  }) async {
    await _tick();
    _ensureInitialized();
    final thread = _messages[conversationId];
    if (thread == null) throw StateError('Conversation $conversationId not found.');
    final index = thread.indexWhere((m) => m.id == messageId);
    if (index < 0) throw StateError('Message $messageId not found.');
    final updated = thread[index].toggleReaction(emoji, userId);
    thread[index] = updated;
    return updated;
  }

  @override
  Future<ChatMessage> votePoll({
    required String conversationId,
    required String messageId,
    required String optionId,
    required String userId,
  }) async {
    await _tick();
    _ensureInitialized();
    final thread = _messages[conversationId];
    if (thread == null) throw StateError('Conversation $conversationId not found.');
    final index = thread.indexWhere((m) => m.id == messageId);
    if (index < 0) throw StateError('Message $messageId not found.');
    final updated = thread[index].votePoll(optionId, userId);
    thread[index] = updated;
    return updated;
  }

  @override
  Future<ChatMessage> togglePinMessage({
    required String conversationId,
    required String messageId,
  }) async {
    await _tick();
    _ensureInitialized();
    final thread = _messages[conversationId];
    final conv = _conversations[conversationId];
    if (thread == null || conv == null) {
      throw StateError('Conversation $conversationId not found.');
    }
    final index = thread.indexWhere((m) => m.id == messageId);
    if (index < 0) throw StateError('Message $messageId not found.');
    final nextPinned = !thread[index].isPinned;
    final updated = thread[index].copyWith(isPinned: nextPinned);
    thread[index] = updated;
    final pins = List<String>.from(conv.pinnedMessageIds);
    if (nextPinned) {
      if (!pins.contains(messageId)) pins.add(messageId);
    } else {
      pins.remove(messageId);
    }
    _conversations[conversationId] = conv.copyWith(pinnedMessageIds: pins);
    return updated;
  }

  @override
  Future<ChatMessage> toggleStarMessage({
    required String conversationId,
    required String messageId,
  }) async {
    await _tick();
    _ensureInitialized();
    final thread = _messages[conversationId];
    if (thread == null) throw StateError('Conversation $conversationId not found.');
    final index = thread.indexWhere((m) => m.id == messageId);
    if (index < 0) throw StateError('Message $messageId not found.');
    final updated = thread[index].copyWith(isStarred: !thread[index].isStarred);
    thread[index] = updated;
    return updated;
  }

  @override
  Future<void> markConversationRead(String conversationId) async {
    await _tick();
    _ensureInitialized();
    final conv = _conversations[conversationId];
    if (conv == null) return;
    _conversations[conversationId] = conv.copyWith(unreadCount: 0, mentionCount: 0);
  }

  @override
  Future<void> setConversationPinned(String conversationId, bool isPinned) async {
    await _tick();
    _ensureInitialized();
    final conv = _conversations[conversationId];
    if (conv != null) _conversations[conversationId] = conv.copyWith(isPinned: isPinned);
  }

  @override
  Future<void> setConversationMuted(String conversationId, bool isMuted) async {
    await _tick();
    _ensureInitialized();
    final conv = _conversations[conversationId];
    if (conv != null) _conversations[conversationId] = conv.copyWith(isMuted: isMuted);
  }

  @override
  Future<void> saveDraft(String conversationId, String draftText) async {
    _ensureInitialized();
    final conv = _conversations[conversationId];
    if (conv != null) _conversations[conversationId] = conv.copyWith(draftText: draftText);
  }

  @override
  Future<ChatConversation> createConversation({
    required ConversationType type,
    required String title,
    String username = '',
    String bio = '',
    List<String> memberIds = const <String>[],
    bool canPostInChannel = true,
    List<int> avatarSignature = const <int>[0xFF2E333C, 0xFF14171D],
    bool isPublic = false,
    String inviteCode = '',
    String? linkedDiscussionId,
  }) async {
    await _tick();
    _ensureInitialized();
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) throw ArgumentError('Conversation title cannot be empty.');
    final id = 'c_${DateTime.now().microsecondsSinceEpoch}';
    final members = <String>{currentUserId, ...memberIds}.toList(growable: false);
    final conv = ChatConversation(
      id: id,
      type: type,
      title: cleanTitle,
      username: username.trim(),
      bio: bio.trim(),
      subtitle: switch (type) {
        ConversationType.direct => 'محادثة مباشرة',
        ConversationType.group => 'مجموعة · ${members.length} أعضاء',
        ConversationType.channel => 'قناة جديدة · مشترك واحد',
      },
      avatarSignature: avatarSignature,
      memberIds: members,
      adminIds: <String>[currentUserId],
      subscriberCount: type == ConversationType.channel ? members.length : 0,
      onlineCount: 1,
      canPostInChannel: canPostInChannel,
      isPublic: isPublic,
      inviteCode: inviteCode,
      linkedDiscussionId: linkedDiscussionId,
    );
    _conversations[id] = conv;
    _messages[id] = <ChatMessage>[];
    return conv;
  }

  @override
  Future<void> updateConversation(ChatConversation conversation) async {
    await _tick();
    _ensureInitialized();
    _conversations[conversation.id] = conversation;
    _messages.putIfAbsent(conversation.id, () => <ChatMessage>[]);
  }

  @override
  Future<ChatConversation?> deleteConversation(String conversationId) async {
    await _tick();
    _ensureInitialized();
    final removed = _conversations.remove(conversationId);
    if (removed != null) _messages.remove(conversationId);
    return removed;
  }

  @override
  Future<List<ChatNoteItem>> updateNote({
    required String userId,
    required String text,
  }) async {
    await _tick();
    _ensureInitialized();
    final clean = text.trim();
    final existingIndex = _notes.indexWhere((n) => n.userId == userId);
    if (clean.isEmpty) {
      if (existingIndex >= 0) _notes.removeAt(existingIndex);
      return List<ChatNoteItem>.unmodifiable(_notes);
    }

    final user = _users[userId];
    final item = ChatNoteItem(
      userId: userId,
      displayName: userId == currentUserId ? 'ملاحظتك' : (user?.displayName ?? 'مستخدم'),
      avatarSignature: user?.avatarSignature ?? const <int>[0xFF262B33, 0xFF0F1216],
      text: clean,
      updatedAt: DateTime.now(),
      avatarUrl: user?.avatarUrl,
      isVerified: user?.isVerified ?? false,
      isOnline: user?.isOnline ?? true,
      isMine: userId == currentUserId,
      conversationId: _findDirectConversationIdFor(userId),
    );
    if (existingIndex >= 0) {
      _notes[existingIndex] = item;
    } else {
      _notes.insert(0, item);
    }
    return List<ChatNoteItem>.unmodifiable(_notes);
  }

  String? _findDirectConversationIdFor(String peerUserId) {
    for (final conv in _conversations.values) {
      if (conv.isDirect && conv.memberIds.contains(peerUserId)) return conv.id;
    }
    return null;
  }

  void _syncLastMessage(String conversationId) {
    final conv = _conversations[conversationId];
    final thread = _messages[conversationId];
    if (conv == null) return;
    _conversations[conversationId] = (thread == null || thread.isEmpty)
        ? conv.copyWith(clearLastMessage: true)
        : conv.copyWith(lastMessage: thread.last);
  }

  List<ChatConversation> _sortConversations(List<ChatConversation> items) {
    items.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      final aTime = a.lastMessage?.createdAt;
      final bTime = b.lastMessage?.createdAt;
      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;
      return bTime.compareTo(aTime);
    });
    return items;
  }
}
