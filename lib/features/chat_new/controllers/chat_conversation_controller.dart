import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/chat_repository.dart';
import '../models/chat_enums.dart';
import '../models/chat_media.dart';
import '../models/chat_message.dart';
import '../models/chat_user.dart';
import '../services/chat_search_service.dart';

/// Scoped controller owning one conversation's messages, optimistic sends,
/// retry recovery, multi-selection, pinning, reactions, polls, and in-chat search.
class ChatConversationController extends ChangeNotifier {
  ChatConversationController({
    required String conversationId,
    required ChatRepository repository,
    required ChatSearchService searchService,
    required String currentUserId,
    Random? random,
  })  : _conversationId = conversationId,
        _repository = repository,
        _searchService = searchService,
        _currentUserId = currentUserId,
        _random = random ?? Random();

  final String _conversationId;
  final ChatRepository _repository;
  final ChatSearchService _searchService;
  final String _currentUserId;
  final Random _random;

  final List<ChatMessage> _messages = <ChatMessage>[];
  final Set<String> _selectedMessageIds = <String>{};
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSelectionMode = false;
  String _searchQuery = '';
  List<ChatMessageSearchResult> _searchResults = const <ChatMessageSearchResult>[];
  int _activeSearchResultIndex = 0;
  String? _highlightedMessageId;
  bool _disposed = false;

  String get conversationId => _conversationId;
  String get currentUserId => _currentUserId;
  List<ChatMessage> get messages => List<ChatMessage>.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSelectionMode => _isSelectionMode;
  Set<String> get selectedMessageIds => Set<String>.unmodifiable(_selectedMessageIds);
  int get selectedCount => _selectedMessageIds.length;
  String get searchQuery => _searchQuery;
  List<ChatMessageSearchResult> get searchResults => _searchResults;
  int get activeSearchResultIndex => _activeSearchResultIndex;
  String? get highlightedMessageId => _highlightedMessageId;

  List<ChatMessage> get pinnedMessages =>
      _messages.where((m) => m.isPinned && !m.isDeleted).toList(growable: false);

  List<ChatMessage> get selectedMessages =>
      _messages.where((m) => _selectedMessageIds.contains(m.id)).toList(growable: false);

  List<ChatMediaAttachment> get sharedMediaAttachments {
    final result = <ChatMediaAttachment>[];
    for (final msg in _messages) {
      if (!msg.isDeleted &&
          (msg.kind == MessageKind.image || msg.kind == MessageKind.video)) {
        result.addAll(msg.attachments);
      }
    }
    return List<ChatMediaAttachment>.unmodifiable(result);
  }

  List<ChatMediaAttachment> get sharedFiles {
    final result = <ChatMediaAttachment>[];
    for (final msg in _messages) {
      if (!msg.isDeleted &&
          (msg.kind == MessageKind.file || msg.kind == MessageKind.voice)) {
        result.addAll(msg.attachments);
      }
    }
    return List<ChatMediaAttachment>.unmodifiable(result);
  }

  ChatMessage? findMessageById(String messageId) {
    for (final msg in _messages) {
      if (msg.id == messageId) return msg;
    }
    return null;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  Future<void> loadMessages() async {
    if (_disposed) return;
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();
    try {
      final loaded = await _repository.loadMessages(_conversationId);
      if (_disposed) return;
      _messages
        ..clear()
        ..addAll(loaded);
      _isLoading = false;
      _safeNotify();
    } catch (_) {
      if (_disposed) return;
      _isLoading = false;
      _errorMessage = 'تعذر تحميل الرسائل. تحقق من الاتصال ثم أعد المحاولة.';
      _safeNotify();
    }
  }

  /// Applies an authoritative message pushed via real-time transport without
  /// duplicating existing messages sharing the same [id] or [clientMessageId].
  void applyIncomingMessage(ChatMessage incoming) {
    if (_disposed) return;
    final idx = _messages.indexWhere(
      (m) => m.id == incoming.id || m.clientMessageId == incoming.clientMessageId,
    );
    if (idx >= 0) {
      _messages[idx] = incoming;
    } else {
      _messages.add(incoming);
      _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }
    _safeNotify();
  }

  /// Updates delivery/read status for a message when a transport receipt arrives.
  void applyDeliveryStatus(String messageId, MessageDeliveryStatus status) {
    if (_disposed) return;
    final idx = _messages.indexWhere(
      (m) => m.id == messageId || m.clientMessageId == messageId,
    );
    if (idx < 0 || _messages[idx].status == status) return;
    _messages[idx] = _messages[idx].copyWith(
      status: status,
      clearFailureReason: status.isConfirmed,
    );
    _safeNotify();
  }

  /// Optimistically appends one or more messages with idempotent
  /// [ChatMessage.clientMessageId] keys and reconciles against [ChatRepository].
  Future<List<ChatMessage>> sendPayload({
    required String text,
    List<ChatMediaAttachment> attachments = const <ChatMediaAttachment>[],
    ChatReplyPreview? replyTo,
    ChatPoll? poll,
    ChatLocationAttachment? location,
    ChatContactAttachment? contact,
    ChatStickerItem? sticker,
    MessageKind? explicitKind,
    String? forwardedFromName,
    String? forwardedFromMessageId,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty &&
        attachments.isEmpty &&
        poll == null &&
        location == null &&
        contact == null &&
        sticker == null) {
      return const <ChatMessage>[];
    }

    final resolvedKind = explicitKind ??
        _inferKind(
          attachments: attachments,
          poll: poll,
          location: location,
          contact: contact,
          sticker: sticker,
        );

    // Telegram/Instagram-style album batching: group multi-image batches into one
    // album bubble, while mixed media types dispatch sequentially.
    final allImages = resolvedKind == MessageKind.image && attachments.length > 1;
    final batches = <List<ChatMediaAttachment>>[];
    if (allImages || attachments.isEmpty) {
      batches.add(attachments);
    } else {
      for (final att in attachments) {
        batches.add(<ChatMediaAttachment>[att]);
      }
    }

    final created = <ChatMessage>[];
    for (var i = 0; i < batches.length; i++) {
      final batch = batches[i];
      final batchKind = batch.isEmpty
          ? resolvedKind
          : switch (batch.first.type) {
              MediaAssetType.image => MessageKind.image,
              MediaAssetType.video => MessageKind.video,
              MediaAssetType.videoNote => MessageKind.videoNote,
              MediaAssetType.audio => MessageKind.voice,
              MediaAssetType.document => MessageKind.file,
            };
      final clientMessageId =
          'cm_${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(99999)}_$i';
      final optimistic = ChatMessage(
        id: clientMessageId,
        clientMessageId: clientMessageId,
        conversationId: _conversationId,
        senderId: _currentUserId,
        kind: batch.isEmpty ? resolvedKind : batchKind,
        text: i == batches.length - 1 ? trimmed : '',
        createdAt: DateTime.now().add(Duration(milliseconds: i)),
        status: MessageDeliveryStatus.sending,
        replyTo: i == 0 ? replyTo : null,
        forwardedFromName: forwardedFromName,
        forwardedFromMessageId: forwardedFromMessageId,
        attachments: List<ChatMediaAttachment>.unmodifiable(batch),
        poll: poll,
        location: location,
        contact: contact,
        sticker: sticker,
      );

      _messages.add(optimistic);
      _safeNotify();
      created.add(optimistic);

      await _dispatchOutgoing(optimistic);
    }
    return created;
  }

  /// Retries a failed message in place using the exact same [clientMessageId].
  Future<void> retryMessage(String messageId) async {
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index < 0) return;
    final target = _messages[index].copyWith(
      status: MessageDeliveryStatus.sending,
      clearFailureReason: true,
    );
    _messages[index] = target;
    _safeNotify();
    await _dispatchOutgoing(target);
  }

  Future<void> _dispatchOutgoing(ChatMessage optimistic) async {
    try {
      final accepted = await _repository.sendMessage(optimistic);
      if (_disposed) return;
      final idx = _messages.indexWhere(
        (m) => m.clientMessageId == optimistic.clientMessageId,
      );
      if (idx >= 0) {
        _messages[idx] = accepted;
      } else {
        _messages.add(accepted);
      }
      _safeNotify();
    } catch (_) {
      if (_disposed) return;
      final idx = _messages.indexWhere(
        (m) => m.clientMessageId == optimistic.clientMessageId,
      );
      if (idx >= 0) {
        _messages[idx] = _messages[idx].copyWith(
          status: MessageDeliveryStatus.failed,
          failureReason: 'تعذر إرسال الرسالة — اضغط إعادة المحاولة',
        );
        _safeNotify();
      }
    }
  }

  Future<bool> editMessage(String messageId, String newText) async {
    final trimmed = newText.trim();
    if (trimmed.isEmpty) return false;
    final idx = _messages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return false;
    final previous = _messages[idx];
    _messages[idx] = previous.copyWith(text: trimmed, editedAt: DateTime.now());
    _safeNotify();
    try {
      final saved = await _repository.editMessage(
        conversationId: _conversationId,
        messageId: messageId,
        newText: trimmed,
      );
      if (_disposed) return false;
      _replaceMessage(saved);
      return true;
    } catch (_) {
      if (_disposed) return false;
      _replaceMessage(previous);
      return false;
    }
  }

  Future<List<ChatMessage>> deleteMessages(Set<String> messageIds) async {
    if (messageIds.isEmpty) return const <ChatMessage>[];
    final removed =
        _messages.where((m) => messageIds.contains(m.id)).toList(growable: false);
    _messages.removeWhere((m) => messageIds.contains(m.id));
    _selectedMessageIds.removeAll(messageIds);
    if (_selectedMessageIds.isEmpty) _isSelectionMode = false;
    _safeNotify();
    try {
      await _repository.deleteMessages(
        conversationId: _conversationId,
        messageIds: messageIds,
      );
    } catch (_) {
      if (_disposed) return const <ChatMessage>[];
      await _repository.restoreMessages(
        conversationId: _conversationId,
        messages: removed,
      );
      _messages.addAll(removed);
      _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      _errorMessage = 'تعذر حذف الرسائل. تمت استعادتها.';
      _safeNotify();
    }
    return removed;
  }

  Future<void> restoreDeletedMessages(List<ChatMessage> removed) async {
    if (removed.isEmpty) return;
    await _repository.restoreMessages(
      conversationId: _conversationId,
      messages: removed,
    );
    if (_disposed) return;
    final existing = _messages.map((m) => m.id).toSet();
    for (final msg in removed) {
      if (!existing.contains(msg.id)) _messages.add(msg);
    }
    _messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    _safeNotify();
  }

  Future<void> toggleReaction(String messageId, String emoji) async {
    final idx = _messages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return;
    final previous = _messages[idx];
    _messages[idx] = previous.toggleReaction(emoji, _currentUserId);
    _safeNotify();
    try {
      final saved = await _repository.toggleReaction(
        conversationId: _conversationId,
        messageId: messageId,
        emoji: emoji,
        userId: _currentUserId,
      );
      if (_disposed) return;
      _replaceMessage(saved);
    } catch (_) {
      if (_disposed) return;
      _replaceMessage(previous);
    }
  }

  Future<void> votePoll(String messageId, String optionId) async {
    final idx = _messages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return;
    final previous = _messages[idx];
    _messages[idx] = previous.votePoll(optionId, _currentUserId);
    _safeNotify();
    try {
      final saved = await _repository.votePoll(
        conversationId: _conversationId,
        messageId: messageId,
        optionId: optionId,
        userId: _currentUserId,
      );
      if (_disposed) return;
      _replaceMessage(saved);
    } catch (_) {
      if (_disposed) return;
      _replaceMessage(previous);
    }
  }

  Future<void> togglePin(String messageId) async {
    final idx = _messages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return;
    final previous = _messages[idx];
    _messages[idx] = previous.copyWith(isPinned: !previous.isPinned);
    _safeNotify();
    try {
      final saved = await _repository.togglePinMessage(
        conversationId: _conversationId,
        messageId: messageId,
      );
      if (_disposed) return;
      _replaceMessage(saved);
    } catch (_) {
      if (_disposed) return;
      _replaceMessage(previous);
    }
  }

  Future<void> toggleStar(String messageId) async {
    final idx = _messages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return;
    final previous = _messages[idx];
    _messages[idx] = previous.copyWith(isStarred: !previous.isStarred);
    _safeNotify();
    try {
      final saved = await _repository.toggleStarMessage(
        conversationId: _conversationId,
        messageId: messageId,
      );
      if (_disposed) return;
      _replaceMessage(saved);
    } catch (_) {
      if (_disposed) return;
      _replaceMessage(previous);
    }
  }

  /// Persists a forwarded batch with sender attribution preserved inside the repository.
  Future<void> receiveForwardedMessages({
    required List<ChatMessage> originals,
    required Map<String, ChatUser> users,
  }) async {
    for (final original in originals) {
      final sender = users[original.senderId]?.displayName ?? 'رسالة سابقة';
      await sendPayload(
        text: original.text,
        attachments: original.attachments,
        poll: original.poll,
        location: original.location,
        contact: original.contact,
        sticker: original.sticker,
        explicitKind: original.kind,
        forwardedFromName: sender,
        forwardedFromMessageId: original.id,
      );
    }
  }

  void enterSelectionMode([String? initialMessageId]) {
    _isSelectionMode = true;
    if (initialMessageId != null) _selectedMessageIds.add(initialMessageId);
    _safeNotify();
  }

  void toggleMessageSelection(String messageId) {
    if (!_isSelectionMode) _isSelectionMode = true;
    if (_selectedMessageIds.contains(messageId)) {
      _selectedMessageIds.remove(messageId);
      if (_selectedMessageIds.isEmpty) _isSelectionMode = false;
    } else {
      _selectedMessageIds.add(messageId);
    }
    _safeNotify();
  }

  void exitSelectionMode() {
    if (!_isSelectionMode && _selectedMessageIds.isEmpty) return;
    _isSelectionMode = false;
    _selectedMessageIds.clear();
    _safeNotify();
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _searchResults = _searchService.searchInThread(messages: _messages, query: query);
    _activeSearchResultIndex = 0;
    _highlightedMessageId =
        _searchResults.isNotEmpty ? _searchResults.first.messageId : null;
    _safeNotify();
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = const <ChatMessageSearchResult>[];
    _activeSearchResultIndex = 0;
    _highlightedMessageId = null;
    _safeNotify();
  }

  String? stepSearchResult(int delta) {
    if (_searchResults.isEmpty) return null;
    _activeSearchResultIndex =
        (_activeSearchResultIndex + delta) % _searchResults.length;
    if (_activeSearchResultIndex < 0) {
      _activeSearchResultIndex += _searchResults.length;
    }
    _highlightedMessageId = _searchResults[_activeSearchResultIndex].messageId;
    _safeNotify();
    return _highlightedMessageId;
  }

  void highlightMessage(String? messageId) {
    _highlightedMessageId = messageId;
    _safeNotify();
  }

  MessageKind _inferKind({
    required List<ChatMediaAttachment> attachments,
    ChatPoll? poll,
    ChatLocationAttachment? location,
    ChatContactAttachment? contact,
    ChatStickerItem? sticker,
  }) {
    if (poll != null) return MessageKind.poll;
    if (location != null) return MessageKind.location;
    if (contact != null) return MessageKind.contact;
    if (sticker != null) return MessageKind.sticker;
    if (attachments.isNotEmpty) {
      return switch (attachments.first.type) {
        MediaAssetType.image => MessageKind.image,
        MediaAssetType.video => MessageKind.video,
        MediaAssetType.videoNote => MessageKind.videoNote,
        MediaAssetType.audio => MessageKind.voice,
        MediaAssetType.document => MessageKind.file,
      };
    }
    return MessageKind.text;
  }

  void _replaceMessage(ChatMessage updated) {
    final idx = _messages.indexWhere((m) => m.id == updated.id);
    if (idx >= 0) {
      _messages[idx] = updated;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    super.dispose();
  }
}
