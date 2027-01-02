import 'package:flutter/foundation.dart';
import 'chat_enums.dart';
import 'chat_media.dart';

/// Aggregated emoji reaction attached to a [ChatMessage].
@immutable
class ChatReaction {
  const ChatReaction({required this.emoji, required this.userIds});

  final String emoji;
  final List<String> userIds;

  int get count => userIds.length;
  bool reactedBy(String userId) => userIds.contains(userId);

  ChatReaction copyWith({String? emoji, List<String>? userIds}) => ChatReaction(
        emoji: emoji ?? this.emoji,
        userIds: userIds ?? this.userIds,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'emoji': emoji,
        'userIds': userIds,
      };

  factory ChatReaction.fromJson(Map<String, dynamic> json) => ChatReaction(
        emoji: json['emoji'] as String? ?? '',
        userIds: (json['userIds'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList(growable: false) ??
            const <String>[],
      );
}

/// Compact snapshot of the parent message shown inside a reply bubble or
/// pinned message banner without copying the entire thread object.
@immutable
class ChatReplyPreview {
  const ChatReplyPreview({
    required this.messageId,
    required this.senderId,
    required this.senderName,
    required this.snippet,
    required this.kind,
    this.thumbnailUrl,
    this.proceduralSeed,
  });

  final String messageId;
  final String senderId;
  final String senderName;
  final String snippet;
  final MessageKind kind;
  final String? thumbnailUrl;
  final int? proceduralSeed;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'messageId': messageId,
        'senderId': senderId,
        'senderName': senderName,
        'snippet': snippet,
        'kind': kind.name,
        'thumbnailUrl': thumbnailUrl,
        'proceduralSeed': proceduralSeed,
      };

  factory ChatReplyPreview.fromJson(Map<String, dynamic> json) {
    final kindName = json['kind'] as String? ?? MessageKind.text.name;
    return ChatReplyPreview(
      messageId: json['messageId'] as String? ?? '',
      senderId: json['senderId'] as String? ?? '',
      senderName: json['senderName'] as String? ?? '',
      snippet: json['snippet'] as String? ?? '',
      kind: MessageKind.values.firstWhere(
        (e) => e.name == kindName,
        orElse: () => MessageKind.text,
      ),
      thumbnailUrl: json['thumbnailUrl'] as String?,
      proceduralSeed: (json['proceduralSeed'] as num?)?.toInt(),
    );
  }
}

/// Complete immutable message entity supporting text, media albums, inline
/// videos, circular video notes, voice waveforms, documents, polls, locations,
/// contacts, stickers, replies, forwards, reactions, edits, and retry states.
@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.clientMessageId,
    required this.conversationId,
    required this.senderId,
    required this.kind,
    required this.createdAt,
    this.text = '',
    this.editedAt,
    this.status = MessageDeliveryStatus.sent,
    this.replyTo,
    this.forwardedFromName,
    this.forwardedFromMessageId,
    this.attachments = const <ChatMediaAttachment>[],
    this.reactions = const <ChatReaction>[],
    this.poll,
    this.location,
    this.contact,
    this.sticker,
    this.isPinned = false,
    this.isStarred = false,
    this.isDeleted = false,
    this.viewCount = 0,
    this.failureReason,
  });

  final String id;
  final String clientMessageId;
  final String conversationId;
  final String senderId;
  final MessageKind kind;
  final String text;
  final DateTime createdAt;
  final DateTime? editedAt;
  final MessageDeliveryStatus status;
  final ChatReplyPreview? replyTo;
  final String? forwardedFromName;
  final String? forwardedFromMessageId;
  final List<ChatMediaAttachment> attachments;
  final List<ChatReaction> reactions;
  final ChatPoll? poll;
  final ChatLocationAttachment? location;
  final ChatContactAttachment? contact;
  final ChatStickerItem? sticker;
  final bool isPinned;
  final bool isStarred;
  final bool isDeleted;
  final int viewCount;
  final String? failureReason;

  bool get isEdited => editedAt != null;
  bool get isOptimistic => id == clientMessageId;
  bool get isForwarded =>
      forwardedFromName != null && forwardedFromName!.trim().isNotEmpty;
  bool get hasAttachments => attachments.isNotEmpty;
  bool get hasReactions => reactions.isNotEmpty;
  bool get canEdit =>
      kind == MessageKind.text && !isDeleted && status.isConfirmed;
  bool get canRetry => status.isFailed && !isDeleted;

  ChatMediaAttachment? get primaryAttachment =>
      attachments.isNotEmpty ? attachments.first : null;

  ChatMessage copyWith({
    String? id,
    String? clientMessageId,
    String? conversationId,
    String? senderId,
    MessageKind? kind,
    String? text,
    DateTime? createdAt,
    DateTime? editedAt,
    bool clearEditedAt = false,
    MessageDeliveryStatus? status,
    ChatReplyPreview? replyTo,
    bool clearReplyTo = false,
    String? forwardedFromName,
    bool clearForwardedFromName = false,
    String? forwardedFromMessageId,
    bool clearForwardedFromMessageId = false,
    List<ChatMediaAttachment>? attachments,
    List<ChatReaction>? reactions,
    ChatPoll? poll,
    bool clearPoll = false,
    ChatLocationAttachment? location,
    bool clearLocation = false,
    ChatContactAttachment? contact,
    bool clearContact = false,
    ChatStickerItem? sticker,
    bool clearSticker = false,
    bool? isPinned,
    bool? isStarred,
    bool? isDeleted,
    int? viewCount,
    String? failureReason,
    bool clearFailureReason = false,
  }) =>
      ChatMessage(
        id: id ?? this.id,
        clientMessageId: clientMessageId ?? this.clientMessageId,
        conversationId: conversationId ?? this.conversationId,
        senderId: senderId ?? this.senderId,
        kind: kind ?? this.kind,
        text: text ?? this.text,
        createdAt: createdAt ?? this.createdAt,
        editedAt: clearEditedAt ? null : (editedAt ?? this.editedAt),
        status: status ?? this.status,
        replyTo: clearReplyTo ? null : (replyTo ?? this.replyTo),
        forwardedFromName: clearForwardedFromName
            ? null
            : (forwardedFromName ?? this.forwardedFromName),
        forwardedFromMessageId: clearForwardedFromMessageId
            ? null
            : (forwardedFromMessageId ?? this.forwardedFromMessageId),
        attachments: attachments ?? this.attachments,
        reactions: reactions ?? this.reactions,
        poll: clearPoll ? null : (poll ?? this.poll),
        location: clearLocation ? null : (location ?? this.location),
        contact: clearContact ? null : (contact ?? this.contact),
        sticker: clearSticker ? null : (sticker ?? this.sticker),
        isPinned: isPinned ?? this.isPinned,
        isStarred: isStarred ?? this.isStarred,
        isDeleted: isDeleted ?? this.isDeleted,
        viewCount: viewCount ?? this.viewCount,
        failureReason:
            clearFailureReason ? null : (failureReason ?? this.failureReason),
      );

  ChatMessage toggleReaction(String emoji, String userId) {
    final next = <ChatReaction>[];
    var found = false;
    for (final reaction in reactions) {
      if (reaction.emoji == emoji) {
        found = true;
        final users = List<String>.from(reaction.userIds);
        if (users.contains(userId)) {
          users.remove(userId);
        } else {
          users.add(userId);
        }
        if (users.isNotEmpty) next.add(reaction.copyWith(userIds: users));
      } else {
        final filtered = reaction.userIds.where((u) => u != userId).toList();
        if (filtered.isNotEmpty) {
          next.add(reaction.copyWith(userIds: filtered));
        }
      }
    }
    if (!found) next.add(ChatReaction(emoji: emoji, userIds: <String>[userId]));
    return copyWith(reactions: List<ChatReaction>.unmodifiable(next));
  }

  ChatMessage votePoll(String optionId, String userId) {
    final current = poll;
    if (current == null || current.isClosed) return this;
    final updatedOptions = <ChatPollOption>[];
    for (final option in current.options) {
      final voters = List<String>.from(option.voterIds);
      if (option.id == optionId) {
        if (voters.contains(userId)) {
          voters.remove(userId);
        } else {
          if (!current.allowMultipleAnswers) voters.clear();
          voters.add(userId);
        }
      } else if (!current.allowMultipleAnswers) {
        voters.remove(userId);
      }
      updatedOptions.add(option.copyWith(voterIds: List<String>.unmodifiable(voters)));
    }
    return copyWith(poll: current.copyWith(options: updatedOptions));
  }

  static String snippetFor({
    required MessageKind kind,
    required String text,
    List<ChatMediaAttachment> attachments = const <ChatMediaAttachment>[],
    ChatPoll? poll,
    ChatLocationAttachment? location,
    ChatContactAttachment? contact,
    ChatStickerItem? sticker,
    bool isDeleted = false,
  }) {
    if (isDeleted) return 'تم حذف الرسالة';
    final trimmed = text.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return switch (kind) {
      MessageKind.image => attachments.length > 1
          ? 'ألبوم صور (${attachments.length})'
          : 'صورة',
      MessageKind.video => 'فيديو',
      MessageKind.videoNote => 'رسالة فيديو دائرية',
      MessageKind.voice => 'رسالة صوتية',
      MessageKind.file => attachments.isNotEmpty
          ? (attachments.first.fileName ?? 'ملف مرفق')
          : 'ملف',
      MessageKind.poll =>
        poll != null ? 'استطلاع: ${poll.question}' : 'استطلاع رأي',
      MessageKind.location =>
        location != null ? 'موقع: ${location.title}' : 'موقع جغرافي',
      MessageKind.contact =>
        contact != null ? 'جهة اتصال: ${contact.displayName}' : 'جهة اتصال',
      MessageKind.sticker =>
        sticker != null ? 'ملصق ${sticker.label}' : 'ملصق',
      MessageKind.text || MessageKind.system => trimmed,
    };
  }
}
