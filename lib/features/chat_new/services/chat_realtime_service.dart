import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/chat_enums.dart';
import '../models/chat_message.dart';

/// Real-time event emitted by a connected chat transport.
sealed class ChatRealtimeEvent {
  const ChatRealtimeEvent({required this.conversationId});
  final String conversationId;
}

final class ChatIncomingMessageEvent extends ChatRealtimeEvent {
  const ChatIncomingMessageEvent({
    required super.conversationId,
    required this.message,
  });

  final ChatMessage message;
}

final class ChatTypingChangedEvent extends ChatRealtimeEvent {
  const ChatTypingChangedEvent({
    required super.conversationId,
    required this.userId,
    required this.isTyping,
    this.isRecording = false,
  });

  final String userId;
  final bool isTyping;
  final bool isRecording;
}

final class ChatPresenceChangedEvent extends ChatRealtimeEvent {
  const ChatPresenceChangedEvent({
    required super.conversationId,
    required this.userId,
    required this.isOnline,
    this.lastSeenAt,
  });

  final String userId;
  final bool isOnline;
  final DateTime? lastSeenAt;
}

final class ChatDeliveryReceiptEvent extends ChatRealtimeEvent {
  const ChatDeliveryReceiptEvent({
    required super.conversationId,
    required this.messageId,
    required this.status,
  });

  final String messageId;
  final MessageDeliveryStatus status;
}

final class ChatReactionUpdatedEvent extends ChatRealtimeEvent {
  const ChatReactionUpdatedEvent({
    required super.conversationId,
    required this.messageId,
    required this.userId,
    required this.emoji,
  });

  final String messageId;
  final String userId;
  final String emoji;
}

/// Real-time synchronization contract.
///
/// Implement with the SetRise 3 WebSocket / SSE / Firebase adapter in production.
abstract class ChatRealtimeService {
  bool get isConnected;
  Stream<ChatRealtimeEvent> get events;

  Future<void> connect();
  Future<void> disconnect();
  void emitLocalTyping(String conversationId, {required bool isTyping});
  void dispose();
}

/// Local offline-first loopback transport used when no remote backend is wired.
///
/// Does not fabricate unsolicited remote messages or false delivery receipts;
/// only forwards explicit local typing notifications when requested.
class LocalChatRealtimeService implements ChatRealtimeService {
  LocalChatRealtimeService();

  final StreamController<ChatRealtimeEvent> _controller =
      StreamController<ChatRealtimeEvent>.broadcast();

  bool _connected = false;
  bool _disposed = false;

  @override
  bool get isConnected => _connected && !_disposed;

  @override
  Stream<ChatRealtimeEvent> get events => _controller.stream;

  @override
  Future<void> connect() async {
    if (_disposed) return;
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
  }

  @override
  void emitLocalTyping(String conversationId, {required bool isTyping}) {
    if (!_connected || _disposed || _controller.isClosed) return;
    _controller.add(
      ChatTypingChangedEvent(
        conversationId: conversationId,
        userId: 'local',
        isTyping: isTyping,
      ),
    );
  }

  /// Allows tests or a connected backend bridge to push a real event into the stream.
  @visibleForTesting
  void pushEvent(ChatRealtimeEvent event) {
    if (!_disposed && !_controller.isClosed) _controller.add(event);
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _connected = false;
    if (!_controller.isClosed) _controller.close();
  }
}
