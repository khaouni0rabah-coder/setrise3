import 'dart:async';

import 'package:flutter/material.dart';

import '../data/chat_repository.dart';
import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../models/chat_message.dart';
import '../models/chat_user.dart';
import '../services/chat_media_service.dart';
import '../services/chat_realtime_service.dart';
import '../services/chat_search_service.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import 'chat_conversation_controller.dart';

/// Root authoritative controller for the SetRise Chat feature.
///
/// Coordinates inbox state, folders, Instagram Direct notes, call history,
/// active theme/layout preferences, conversation controllers, and single-active
/// media playback without requiring third-party state libraries.
class ChatController extends ChangeNotifier {
  ChatController({
    required ChatRepository repository,
    ChatMediaService? mediaService,
    ChatSearchService? searchService,
    ChatRealtimeService? realtimeService,
    ThemeMode initialThemeMode = ThemeMode.dark,
    ChatLayoutStyle initialLayoutStyle = ChatLayoutStyle.telegram,
    ChatWallpaperStyle initialWallpaperStyle = ChatWallpaperStyle.architecturalGrid,
    Locale initialLocale = const Locale('ar'),
  })  : _repository = repository,
        mediaService = mediaService ?? ChatMediaService(),
        searchService = searchService ?? const ChatSearchService(),
        realtimeService = realtimeService ?? LocalChatRealtimeService(),
        _themeMode = initialThemeMode,
        _layoutStyle = initialLayoutStyle,
        _wallpaperStyle = initialWallpaperStyle,
        _locale = initialLocale;

  final ChatRepository _repository;
  final ChatMediaService mediaService;
  final ChatSearchService searchService;
  final ChatRealtimeService realtimeService;

  final Map<String, ChatUser> _users = <String, ChatUser>{};
  final Map<String, ChatConversation> _conversations = <String, ChatConversation>{};
  final Map<String, List<ChatMessage>> _messagesByConversation =
      <String, List<ChatMessage>>{};
  final Map<String, ChatConversationController> _threadControllers =
      <String, ChatConversationController>{};
  final List<ChatNoteItem> _notes = <ChatNoteItem>[];
  final List<ChatCallEntry> _calls = <ChatCallEntry>[];

  String _currentUserId = '';
  ChatFolderFilter _selectedFolder = ChatFolderFilter.all;
  String _searchQuery = '';
  String? _activeConversationId;
  ThemeMode _themeMode;
  ChatLayoutStyle _layoutStyle;
  ChatWallpaperStyle _wallpaperStyle;
  Locale _locale;
  bool _isBootstrapping = false;
  bool _isInitialized = false;
  String? _bootstrapError;
  StreamSubscription<ChatRealtimeEvent>? _realtimeSub;
  bool _disposed = false;

  String get currentUserId => _currentUserId;
  ChatUser? get currentUser => _users[_currentUserId];
  List<ChatUser> get users => List<ChatUser>.unmodifiable(_users.values);
  List<ChatNoteItem> get notes => List<ChatNoteItem>.unmodifiable(_notes);
  List<ChatCallEntry> get calls => List<ChatCallEntry>.unmodifiable(_calls);
  ChatFolderFilter get selectedFolder => _selectedFolder;
  String get searchQuery => _searchQuery;
  bool get hasActiveSearch => _searchQuery.trim().isNotEmpty;
  String? get activeConversationId => _activeConversationId;
  ThemeMode get themeMode => _themeMode;
  ChatLayoutStyle get layoutStyle => _layoutStyle;
  ChatWallpaperStyle get wallpaperStyle => _wallpaperStyle;
  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode.toLowerCase() == 'ar';
  bool get isBootstrapping => _isBootstrapping;
  bool get isInitialized => _isInitialized;
  String? get bootstrapError => _bootstrapError;

  ChatThemeData get chatTheme => ChatThemeData(
        palette:
            _themeMode == ThemeMode.light ? ChatPalette.light : ChatPalette.dark,
        layoutStyle: _layoutStyle,
        wallpaperStyle: _wallpaperStyle,
      );

  int get totalUnreadCount {
    var total = 0;
    for (final conv in _conversations.values) {
      if (!conv.isArchived && !conv.isMuted) total += conv.unreadCount;
    }
    return total;
  }

  List<ChatConversation> get allConversations {
    final list = _conversations.values.toList();
    _sortConversations(list);
    return List<ChatConversation>.unmodifiable(list);
  }

  List<ChatConversation> get visibleConversations {
    if (hasActiveSearch) {
      return searchService.searchConversations(
        conversations: allConversations,
        messagesByConversation: _messagesByConversation,
        users: _users,
        query: _searchQuery,
      );
    }
    return searchService.filterByFolder(
      conversations: allConversations,
      folder: _selectedFolder,
    );
  }

  int unreadForFolder(ChatFolderFilter folder) =>
      searchService.unreadCountForFolder(
        conversations: allConversations,
        folder: folder,
      );

  ChatConversation? conversationById(String? conversationId) =>
      conversationId == null ? null : _conversations[conversationId];

  ChatUser? userById(String userId) => _users[userId];

  String resolveSenderName(String senderId, {String fallback = 'مستخدم'}) =>
      _users[senderId]?.displayName ?? fallback;

  ChatUser? peerUserFor(ChatConversation conversation) {
    if (!conversation.isDirect) return null;
    for (final id in conversation.memberIds) {
      if (id != _currentUserId && _users.containsKey(id)) return _users[id];
    }
    return null;
  }

  List<ChatUser> membersFor(ChatConversation conversation) => conversation
      .memberIds
      .map((id) => _users[id])
      .whereType<ChatUser>()
      .toList(growable: false);

  Future<void> bootstrap() async {
    if (_disposed || _isBootstrapping) return;
    _isBootstrapping = true;
    _bootstrapError = null;
    _safeNotify();

    try {
      await realtimeService.connect();
      _realtimeSub ??= realtimeService.events.listen(_handleRealtimeEvent);
      final snapshot = await _repository.loadBootstrap();
      if (_disposed) return;

      _currentUserId = snapshot.currentUserId;
      _users
        ..clear()
        ..addEntries(snapshot.users.map((u) => MapEntry(u.id, u)));
      _conversations
        ..clear()
        ..addEntries(snapshot.conversations.map((c) => MapEntry(c.id, c)));
      _messagesByConversation
        ..clear()
        ..addAll(snapshot.messagesByConversation.map(
          (key, value) => MapEntry(key, List<ChatMessage>.from(value)),
        ));
      _notes
        ..clear()
        ..addAll(snapshot.notes);
      _calls
        ..clear()
        ..addAll(snapshot.calls);

      _isBootstrapping = false;
      _isInitialized = true;
      _safeNotify();
    } catch (_) {
      if (_disposed) return;
      _isBootstrapping = false;
      _bootstrapError = 'تعذر تهيئة المحادثات. حاول مرة أخرى.';
      _safeNotify();
    }
  }

  /// Returns a scoped [ChatConversationController] for [conversationId],
  /// wiring draft persistence and inbox preview synchronization automatically.
  ChatConversationController controllerFor(String conversationId) {
    final existing = _threadControllers[conversationId];
    if (existing != null) return existing;

    final controller = ChatConversationController(
      conversationId: conversationId,
      repository: _repository,
      searchService: searchService,
      currentUserId: _currentUserId,
    );

    controller.addListener(() {
      _syncInboxAfterThreadMutation(conversationId, controller);
    });

    _threadControllers[conversationId] = controller;
    return controller;
  }

  void selectFolder(ChatFolderFilter folder) {
    if (_selectedFolder == folder) return;
    _selectedFolder = folder;
    _safeNotify();
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _safeNotify();
  }

  void setActiveConversation(String? conversationId) {
    if (_activeConversationId == conversationId) return;
    _activeConversationId = conversationId;
    if (conversationId != null) unawaited(markConversationRead(conversationId));
    _safeNotify();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _safeNotify();
  }

  void toggleThemeMode() => setThemeMode(
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
      );

  void setLayoutStyle(ChatLayoutStyle style) {
    if (_layoutStyle == style) return;
    _layoutStyle = style;
    _safeNotify();
  }

  void setWallpaperStyle(ChatWallpaperStyle style) {
    if (_wallpaperStyle == style) return;
    _wallpaperStyle = style;
    _safeNotify();
  }

  void setLocale(Locale nextLocale) {
    if (_locale == nextLocale) return;
    _locale = nextLocale;
    _safeNotify();
  }

  Future<void> markConversationRead(String conversationId) async {
    final conv = _conversations[conversationId];
    if (conv == null || (conv.unreadCount == 0 && conv.mentionCount == 0)) return;
    _conversations[conversationId] = conv.copyWith(unreadCount: 0, mentionCount: 0);
    _safeNotify();
    try {
      await _repository.markConversationRead(conversationId);
    } catch (_) {}
  }

  Future<void> toggleConversationPinned(String conversationId) async {
    final conv = _conversations[conversationId];
    if (conv == null) return;
    final next = !conv.isPinned;
    _conversations[conversationId] = conv.copyWith(isPinned: next);
    _safeNotify();
    try {
      await _repository.setConversationPinned(conversationId, next);
    } catch (_) {
      if (_disposed) return;
      _conversations[conversationId] = conv;
      _safeNotify();
    }
  }

  Future<void> toggleConversationMuted(String conversationId) async {
    final conv = _conversations[conversationId];
    if (conv == null) return;
    final next = !conv.isMuted;
    _conversations[conversationId] = conv.copyWith(isMuted: next);
    _safeNotify();
    try {
      await _repository.setConversationMuted(conversationId, next);
    } catch (_) {
      if (_disposed) return;
      _conversations[conversationId] = conv;
      _safeNotify();
    }
  }

  Future<void> saveDraft(String conversationId, String text) async {
    final conv = _conversations[conversationId];
    if (conv == null || conv.draftText == text) return;
    _conversations[conversationId] = conv.copyWith(draftText: text);
    _safeNotify();
    await _repository.saveDraft(conversationId, text);
  }

  /// Opens or creates a 1-on-1 direct conversation with [peerUserId].
  Future<ChatConversation?> openOrCreateDirectChat(String peerUserId) async {
    for (final conv in _conversations.values) {
      if (conv.isDirect && conv.memberIds.contains(peerUserId)) return conv;
    }
    final peer = _users[peerUserId];
    if (peer == null) return null;
    final created = await _repository.createConversation(
      type: ConversationType.direct,
      title: peer.displayName,
      username: peer.username,
      bio: peer.bio,
      memberIds: <String>[_currentUserId, peerUserId],
    );
    if (_disposed) return created;
    _conversations[created.id] = created;
    _messagesByConversation[created.id] = <ChatMessage>[];
    _safeNotify();
    return created;
  }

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
    final created = await _repository.createConversation(
      type: type,
      title: title,
      username: username,
      bio: bio,
      memberIds: memberIds,
      canPostInChannel: canPostInChannel,
      avatarSignature: avatarSignature,
      isPublic: isPublic,
      inviteCode: inviteCode,
      linkedDiscussionId: linkedDiscussionId,
    );
    if (_disposed) return created;
    _conversations[created.id] = created;
    _messagesByConversation[created.id] = <ChatMessage>[];
    _selectedFolder = switch (type) {
      ConversationType.direct => ChatFolderFilter.personal,
      ConversationType.group => ChatFolderFilter.groups,
      ConversationType.channel => ChatFolderFilter.channels,
    };
    _safeNotify();
    return created;
  }

  /// True when another conversation already uses [username] (case-insensitive).
  /// Local check only — a backend must arbitrate real uniqueness later.
  bool isUsernameTaken(String username, {String? excludingId}) {
    final clean = username.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();
    if (clean.isEmpty) return false;
    return _conversations.values.any(
      (conv) =>
          conv.id != excludingId &&
          conv.username.trim().toLowerCase() == clean,
    );
  }

  /// Applies a mutated conversation (community admin operations) locally
  /// first, then persists it. Rolls back if persistence fails.
  Future<void> updateConversation(ChatConversation updated) async {
    final previous = _conversations[updated.id];
    _conversations[updated.id] = updated;
    _safeNotify();
    try {
      await _repository.updateConversation(updated);
    } catch (_) {
      if (_disposed) return;
      if (previous == null) {
        _conversations.remove(updated.id);
      } else {
        _conversations[updated.id] = previous;
      }
      _safeNotify();
      rethrow;
    }
  }

  /// Deletes a conversation locally and in the repository.
  /// Returns the removed conversation so the UI can offer undo.
  Future<ChatConversation?> deleteConversation(String conversationId) async {
    final removed = _conversations.remove(conversationId);
    if (removed == null) return null;
    if (_activeConversationId == conversationId) {
      _activeConversationId = null;
    }
    _safeNotify();
    try {
      await _repository.deleteConversation(conversationId);
    } catch (_) {
      if (_disposed) return removed;
      _conversations[conversationId] = removed;
      _safeNotify();
      rethrow;
    }
    return removed;
  }

  /// Restores a previously deleted/left conversation (undo).
  /// Note: repository messages deleted with it are not resurrected;
  /// the in-memory thread cache in this controller is kept as-is.
  Future<void> restoreConversation(ChatConversation conversation) async {
    _conversations[conversation.id] = conversation;
    _messagesByConversation.putIfAbsent(
      conversation.id,
      () => <ChatMessage>[],
    );
    _safeNotify();
    await _repository.updateConversation(conversation);
  }

  Future<void> updateNote(String text) async {
    final updated = await _repository.updateNote(userId: _currentUserId, text: text);
    if (_disposed) return;
    _notes
      ..clear()
      ..addAll(updated);
    _safeNotify();
  }

  /// Broadcasts a text message or media payload from outside the room
  /// (for example, replying directly to an Instagram Note).
  Future<void> quickSendText({
    required String conversationId,
    required String text,
    ChatReplyPreview? replyTo,
  }) async {
    final ctrl = controllerFor(conversationId);
    if (ctrl.messages.isEmpty && !_messagesByConversation.containsKey(conversationId)) {
      await ctrl.loadMessages();
    }
    await ctrl.sendPayload(text: text, replyTo: replyTo);
  }

  /// Logs a local outgoing call entry when the user taps voice/video call.
  void recordOutgoingCall({
    required String conversationId,
    required ChatCallMediaKind mediaKind,
  }) {
    final conv = _conversations[conversationId];
    if (conv == null) return;
    _calls.insert(
      0,
      ChatCallEntry(
        id: 'call_${DateTime.now().microsecondsSinceEpoch}',
        conversationId: conversationId,
        peerName: conv.title,
        peerHandle: conv.isDirect
            ? conv.normalizedHandle
            : '${conv.memberIds.length} مشاركين',
        avatarSignature: conv.avatarSignature,
        direction: ChatCallDirection.outgoing,
        mediaKind: mediaKind,
        timestamp: DateTime.now(),
        isVerified: conv.isVerified,
      ),
    );
    _safeNotify();
  }

  /// Forwards one or more messages into each selected target conversation.
  Future<int> forwardMessages({
    required List<ChatMessage> messages,
    required Set<String> targetConversationIds,
    required Map<String, ChatUser> users,
    String? senderComment,
  }) async {
    if (messages.isEmpty || targetConversationIds.isEmpty) return 0;
    var deliveredTargets = 0;
    for (final targetId in targetConversationIds) {
      final ctrl = controllerFor(targetId);
      if (ctrl.messages.isEmpty && !_messagesByConversation.containsKey(targetId)) {
        await ctrl.loadMessages();
      }
      await ctrl.receiveForwardedMessages(originals: messages, users: users);
      if (senderComment != null && senderComment.trim().isNotEmpty) {
        await ctrl.sendPayload(text: senderComment.trim());
      }
      deliveredTargets++;
    }
    return deliveredTargets;
  }

  void _syncInboxAfterThreadMutation(
    String conversationId,
    ChatConversationController controller,
  ) {
    if (_disposed) return;
    final conv = _conversations[conversationId];
    if (conv == null) return;
    final latestMessages = controller.messages;
    _messagesByConversation[conversationId] = List<ChatMessage>.from(latestMessages);
    final lastMsg = latestMessages.isNotEmpty ? latestMessages.last : null;
    final pinnedIds = controller.pinnedMessages.map((m) => m.id).toList();
    _conversations[conversationId] = conv.copyWith(
      lastMessage: lastMsg,
      clearLastMessage: lastMsg == null,
      pinnedMessageIds: pinnedIds,
    );
    _safeNotify();
  }

  void _handleRealtimeEvent(ChatRealtimeEvent event) {
    if (_disposed) return;
    final conv = _conversations[event.conversationId];
    if (conv == null) return;

    switch (event) {
      case ChatTypingChangedEvent():
        final typing = List<String>.from(conv.typingUserIds);
        final recording = List<String>.from(conv.recordingUserIds);
        if (event.isRecording) {
          if (event.isTyping && !recording.contains(event.userId)) {
            recording.add(event.userId);
          } else if (!event.isTyping) {
            recording.remove(event.userId);
          }
        } else {
          if (event.isTyping && !typing.contains(event.userId)) {
            typing.add(event.userId);
          } else if (!event.isTyping) {
            typing.remove(event.userId);
          }
        }
        _conversations[event.conversationId] = conv.copyWith(
          typingUserIds: typing,
          recordingUserIds: recording,
        );
        _safeNotify();

      case ChatPresenceChangedEvent():
        final user = _users[event.userId];
        if (user != null) {
          _users[event.userId] = user.copyWith(
            isOnline: event.isOnline,
            lastSeenAt: event.lastSeenAt,
          );
          _safeNotify();
        }

      case ChatIncomingMessageEvent():
        final ctrl = _threadControllers[event.conversationId];
        if (ctrl != null) {
          ctrl.applyIncomingMessage(event.message);
        } else {
          final thread = _messagesByConversation.putIfAbsent(
            event.conversationId,
            () => <ChatMessage>[],
          );
          if (!thread.any((m) => m.id == event.message.id)) {
            thread.add(event.message);
          }
          final isActive = _activeConversationId == event.conversationId;
          _conversations[event.conversationId] = conv.copyWith(
            lastMessage: event.message,
            unreadCount: isActive ? 0 : conv.unreadCount + 1,
          );
          _safeNotify();
        }

      case ChatDeliveryReceiptEvent():
        final ctrl = _threadControllers[event.conversationId];
        if (ctrl != null) {
          ctrl.applyDeliveryStatus(event.messageId, event.status);
        } else {
          final thread = _messagesByConversation[event.conversationId];
          if (thread == null) return;
          final idx = thread.indexWhere((m) => m.id == event.messageId);
          if (idx >= 0) {
            thread[idx] = thread[idx].copyWith(status: event.status);
            _safeNotify();
          }
        }

      case ChatReactionUpdatedEvent():
        final ctrl = _threadControllers[event.conversationId];
        final target = ctrl?.findMessageById(event.messageId);
        if (ctrl != null && target != null) {
          unawaited(ctrl.toggleReaction(event.messageId, event.emoji));
        }
    }
  }

  void _sortConversations(List<ChatConversation> items) {
    items.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      final aTime = a.lastMessage?.createdAt;
      final bTime = b.lastMessage?.createdAt;
      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;
      return bTime.compareTo(aTime);
    });
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _realtimeSub?.cancel();
    _realtimeSub = null;
    for (final ctrl in _threadControllers.values) {
      ctrl.dispose();
    }
    _threadControllers.clear();
    mediaService.dispose();
    realtimeService.dispose();
    super.dispose();
  }
}
