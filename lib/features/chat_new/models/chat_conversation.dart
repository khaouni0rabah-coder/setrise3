import 'package:flutter/foundation.dart';
import 'chat_enums.dart';
import 'chat_message.dart';

/// Instagram Direct-inspired quick status note anchored above an active user.
@immutable
class ChatNoteItem {
  const ChatNoteItem({
    required this.userId,
    required this.displayName,
    required this.avatarSignature,
    required this.text,
    required this.updatedAt,
    this.avatarUrl,
    this.isVerified = false,
    this.isOnline = false,
    this.isMine = false,
    this.conversationId,
  });

  final String userId;
  final String displayName;
  final List<int> avatarSignature;
  final String text;
  final DateTime updatedAt;
  final String? avatarUrl;
  final bool isVerified;
  final bool isOnline;
  final bool isMine;
  final String? conversationId;

  ChatNoteItem copyWith({
    String? userId,
    String? displayName,
    List<int>? avatarSignature,
    String? text,
    DateTime? updatedAt,
    String? avatarUrl,
    bool? isVerified,
    bool? isOnline,
    bool? isMine,
    String? conversationId,
  }) =>
      ChatNoteItem(
        userId: userId ?? this.userId,
        displayName: displayName ?? this.displayName,
        avatarSignature: avatarSignature ?? this.avatarSignature,
        text: text ?? this.text,
        updatedAt: updatedAt ?? this.updatedAt,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        isVerified: isVerified ?? this.isVerified,
        isOnline: isOnline ?? this.isOnline,
        isMine: isMine ?? this.isMine,
        conversationId: conversationId ?? this.conversationId,
      );
}

/// Conversation entity covering 1-on-1 direct chats, collaborative groups,
/// and verified broadcast channels.
@immutable
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.type,
    required this.title,
    this.subtitle = '',
    this.username = '',
    this.avatarUrl,
    this.avatarSignature = const <int>[0xFF1F232A, 0xFF111317],
    this.bio = '',
    this.isVerified = false,
    this.isMuted = false,
    this.isPinned = false,
    this.isArchived = false,
    this.unreadCount = 0,
    this.mentionCount = 0,
    this.memberIds = const <String>[],
    this.adminIds = const <String>[],
    this.subscriberCount = 0,
    this.onlineCount = 0,
    this.lastMessage,
    this.typingUserIds = const <String>[],
    this.recordingUserIds = const <String>[],
    this.pinnedMessageIds = const <String>[],
    this.draftText = '',
    this.canPostInChannel = false,
    this.isPublic = false,
    this.inviteCode = '',
    this.linkedDiscussionId,
    this.adminRightsMask = const <String, int>{},
    this.slowModeSeconds = 0,
    this.noteText = '',
    this.noteUpdatedAt,
  });

  final String id;
  final ConversationType type;
  final String title;
  final String subtitle;
  final String username;
  final String? avatarUrl;
  final List<int> avatarSignature;
  final String bio;
  final bool isVerified;
  final bool isMuted;
  final bool isPinned;
  final bool isArchived;
  final int unreadCount;
  final int mentionCount;
  final List<String> memberIds;
  final List<String> adminIds;
  final int subscriberCount;
  final int onlineCount;
  final ChatMessage? lastMessage;
  final List<String> typingUserIds;
  final List<String> recordingUserIds;
  final List<String> pinnedMessageIds;
  final String draftText;
  final bool canPostInChannel;

  /// Group/channel visibility: public communities are findable by
  /// [username]; private ones are reachable only via [inviteCode].
  final bool isPublic;

  /// Local invite code for private groups/channels (see chat_community).
  final String inviteCode;

  /// For channels: id of the linked discussion group, when one exists.
  final String? linkedDiscussionId;

  /// Per-admin rights bitmask (AdminRight bits), keyed by user id.
  /// The owner (first admin) implicitly holds every right.
  final Map<String, int> adminRightsMask;

  /// Group slow mode: minimum seconds between member messages (0 = off).
  final int slowModeSeconds;
  final String noteText;
  final DateTime? noteUpdatedAt;

  bool get isDirect => type == ConversationType.direct;
  bool get isGroup => type == ConversationType.group;
  bool get isChannel => type == ConversationType.channel;
  bool get hasActiveTyping => typingUserIds.isNotEmpty;
  bool get hasActiveRecording => recordingUserIds.isNotEmpty;
  bool get hasPinnedMessages => pinnedMessageIds.isNotEmpty;
  bool get hasNote => noteText.trim().isNotEmpty;
  int get memberCount => memberIds.length;

  bool isCurrentUserAdmin(String currentUserId) =>
      adminIds.contains(currentUserId);

  bool canUserCompose(String currentUserId) =>
      !isChannel || canPostInChannel || isCurrentUserAdmin(currentUserId);

  String get normalizedHandle {
    final clean = username.replaceAll('@', '').trim();
    return clean.isEmpty ? '' : '@$clean';
  }

  String get initials {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return '#';
    final parts = trimmed.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.length == 1) return _takeRunes(parts.first, 2);
    return '${_takeRunes(parts.first, 1)}${_takeRunes(parts.last, 1)}';
  }

  static String _takeRunes(String value, int count) {
    final buf = StringBuffer();
    var n = 0;
    for (final r in value.runes) {
      if (n >= count) break;
      buf.writeCharCode(r);
      n++;
    }
    return buf.toString();
  }

  ChatConversation copyWith({
    String? id,
    ConversationType? type,
    String? title,
    String? subtitle,
    String? username,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    List<int>? avatarSignature,
    String? bio,
    bool? isVerified,
    bool? isMuted,
    bool? isPinned,
    bool? isArchived,
    int? unreadCount,
    int? mentionCount,
    List<String>? memberIds,
    List<String>? adminIds,
    int? subscriberCount,
    int? onlineCount,
    ChatMessage? lastMessage,
    bool clearLastMessage = false,
    List<String>? typingUserIds,
    List<String>? recordingUserIds,
    List<String>? pinnedMessageIds,
    String? draftText,
    bool? canPostInChannel,
    bool? isPublic,
    String? inviteCode,
    String? linkedDiscussionId,
    bool clearLinkedDiscussion = false,
    Map<String, int>? adminRightsMask,
    int? slowModeSeconds,
    String? noteText,
    DateTime? noteUpdatedAt,
    bool clearNote = false,
  }) =>
      ChatConversation(
        id: id ?? this.id,
        type: type ?? this.type,
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        username: username ?? this.username,
        avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
        avatarSignature: avatarSignature ?? this.avatarSignature,
        bio: bio ?? this.bio,
        isVerified: isVerified ?? this.isVerified,
        isMuted: isMuted ?? this.isMuted,
        isPinned: isPinned ?? this.isPinned,
        isArchived: isArchived ?? this.isArchived,
        unreadCount: unreadCount ?? this.unreadCount,
        mentionCount: mentionCount ?? this.mentionCount,
        memberIds: memberIds ?? this.memberIds,
        adminIds: adminIds ?? this.adminIds,
        subscriberCount: subscriberCount ?? this.subscriberCount,
        onlineCount: onlineCount ?? this.onlineCount,
        lastMessage: clearLastMessage ? null : (lastMessage ?? this.lastMessage),
        typingUserIds: typingUserIds ?? this.typingUserIds,
        recordingUserIds: recordingUserIds ?? this.recordingUserIds,
        pinnedMessageIds: pinnedMessageIds ?? this.pinnedMessageIds,
        draftText: draftText ?? this.draftText,
        canPostInChannel: canPostInChannel ?? this.canPostInChannel,
        isPublic: isPublic ?? this.isPublic,
        inviteCode: inviteCode ?? this.inviteCode,
        linkedDiscussionId: clearLinkedDiscussion
            ? null
            : (linkedDiscussionId ?? this.linkedDiscussionId),
        adminRightsMask: adminRightsMask ?? this.adminRightsMask,
        slowModeSeconds: slowModeSeconds ?? this.slowModeSeconds,
        noteText: clearNote ? '' : (noteText ?? this.noteText),
        noteUpdatedAt: clearNote ? null : (noteUpdatedAt ?? this.noteUpdatedAt),
      );
}

/// Call log entry displayed in the Calls hub.
@immutable
class ChatCallEntry {
  const ChatCallEntry({
    required this.id,
    required this.conversationId,
    required this.peerName,
    required this.peerHandle,
    required this.avatarSignature,
    required this.direction,
    required this.mediaKind,
    required this.timestamp,
    this.peerAvatarUrl,
    this.isVerified = false,
    this.duration = Duration.zero,
  });

  final String id;
  final String conversationId;
  final String peerName;
  final String peerHandle;
  final List<int> avatarSignature;
  final ChatCallDirection direction;
  final ChatCallMediaKind mediaKind;
  final DateTime timestamp;
  final String? peerAvatarUrl;
  final bool isVerified;
  final Duration duration;
}
