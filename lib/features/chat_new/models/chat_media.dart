import 'package:flutter/foundation.dart';
import 'chat_enums.dart';

/// Immutable media attachment referenced by a [ChatMessage].
///
/// Reserves [width], [height], and [aspectRatio] up front so media grids and
/// video frames avoid layout jumps before decode. When [url] and [localPath]
/// are both null, [proceduralSeed] identifies a deterministic editorial preview
/// canvas while no external storage adapter is connected.
@immutable
class ChatMediaAttachment {
  const ChatMediaAttachment({
    required this.id,
    required this.type,
    this.url,
    this.thumbnailUrl,
    this.localPath,
    this.width = 1080,
    this.height = 1350,
    this.duration = Duration.zero,
    this.fileSizeBytes,
    this.fileName,
    this.mimeType,
    this.waveformSamples = const <double>[],
    this.proceduralSeed = 1,
    this.caption = '',
    this.isMutedByDefault = true,
  });

  final String id;
  final MediaAssetType type;
  final String? url, thumbnailUrl, localPath, fileName, mimeType;
  final double width, height;
  final Duration duration;
  final int? fileSizeBytes;
  final List<double> waveformSamples;
  final int proceduralSeed;
  final String caption;
  final bool isMutedByDefault;

  /// Collision-safe Hero tag derived from message + asset identity.
  String heroTag(String messageId) => 'setrise_chat_media_${messageId}_$id';

  double get aspectRatio =>
      (width <= 0 || height <= 0) ? (4 / 3) : (width / height).clamp(0.55, 2.2);

  bool get hasRemoteUrl => url != null && url!.trim().isNotEmpty;
  bool get hasLocalFile => localPath != null && localPath!.trim().isNotEmpty;
  bool get isImage => type == MediaAssetType.image;
  bool get isVideo =>
      type == MediaAssetType.video || type == MediaAssetType.videoNote;
  bool get isAudio => type == MediaAssetType.audio;
  bool get isDocument => type == MediaAssetType.document;

  factory ChatMediaAttachment.fromDraft(ChatDraftAttachment draft) =>
      draft.toMediaAttachment();

  ChatMediaAttachment copyWith({
    String? id,
    MediaAssetType? type,
    String? url,
    bool clearUrl = false,
    String? thumbnailUrl,
    bool clearThumbnailUrl = false,
    String? localPath,
    bool clearLocalPath = false,
    double? width,
    double? height,
    Duration? duration,
    int? fileSizeBytes,
    String? fileName,
    String? mimeType,
    List<double>? waveformSamples,
    int? proceduralSeed,
    String? caption,
    bool? isMutedByDefault,
  }) =>
      ChatMediaAttachment(
        id: id ?? this.id,
        type: type ?? this.type,
        url: clearUrl ? null : (url ?? this.url),
        thumbnailUrl: clearThumbnailUrl ? null : (thumbnailUrl ?? this.thumbnailUrl),
        localPath: clearLocalPath ? null : (localPath ?? this.localPath),
        width: width ?? this.width,
        height: height ?? this.height,
        duration: duration ?? this.duration,
        fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
        fileName: fileName ?? this.fileName,
        mimeType: mimeType ?? this.mimeType,
        waveformSamples: waveformSamples ?? this.waveformSamples,
        proceduralSeed: proceduralSeed ?? this.proceduralSeed,
        caption: caption ?? this.caption,
        isMutedByDefault: isMutedByDefault ?? this.isMutedByDefault,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id, 'type': type.name, 'url': url, 'thumbnailUrl': thumbnailUrl,
        'localPath': localPath, 'width': width, 'height': height,
        'durationMs': duration.inMilliseconds, 'fileSizeBytes': fileSizeBytes,
        'fileName': fileName, 'mimeType': mimeType,
        'waveformSamples': waveformSamples, 'proceduralSeed': proceduralSeed,
        'caption': caption, 'isMutedByDefault': isMutedByDefault,
      };

  factory ChatMediaAttachment.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? MediaAssetType.image.name;
    return ChatMediaAttachment(
      id: json['id'] as String? ?? '',
      type: MediaAssetType.values.firstWhere(
        (e) => e.name == typeName,
        orElse: () => MediaAssetType.image,
      ),
      url: json['url'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      localPath: json['localPath'] as String?,
      width: (json['width'] as num?)?.toDouble() ?? 1080,
      height: (json['height'] as num?)?.toDouble() ?? 1350,
      duration: Duration(milliseconds: (json['durationMs'] as num?)?.toInt() ?? 0),
      fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt(),
      fileName: json['fileName'] as String?,
      mimeType: json['mimeType'] as String?,
      waveformSamples: (json['waveformSamples'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList(growable: false) ??
          const <double>[],
      proceduralSeed: (json['proceduralSeed'] as num?)?.toInt() ?? 1,
      caption: json['caption'] as String? ?? '',
      isMutedByDefault: json['isMutedByDefault'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatMediaAttachment &&
          other.id == id &&
          other.type == type &&
          other.url == url &&
          other.thumbnailUrl == thumbnailUrl &&
          other.localPath == localPath &&
          other.width == width &&
          other.height == height &&
          other.duration == duration &&
          other.fileSizeBytes == fileSizeBytes &&
          other.fileName == fileName &&
          other.mimeType == mimeType &&
          other.proceduralSeed == proceduralSeed &&
          other.caption == caption &&
          other.isMutedByDefault == isMutedByDefault;

  @override
  int get hashCode => Object.hash(
        id, type, url, thumbnailUrl, localPath, width, height, duration,
        fileSizeBytes, fileName, mimeType, proceduralSeed, caption, isMutedByDefault,
      );
}

/// Single selectable option in an interactive chat poll.
@immutable
class ChatPollOption {
  const ChatPollOption({
    required this.id,
    required this.label,
    this.voterIds = const <String>[],
  });

  final String id, label;
  final List<String> voterIds;

  int get voteCount => voterIds.length;

  ChatPollOption copyWith({String? id, String? label, List<String>? voterIds}) =>
      ChatPollOption(
        id: id ?? this.id,
        label: label ?? this.label,
        voterIds: voterIds ?? this.voterIds,
      );

  Map<String, dynamic> toJson() =>
      <String, dynamic>{'id': id, 'label': label, 'voterIds': voterIds};

  factory ChatPollOption.fromJson(Map<String, dynamic> json) => ChatPollOption(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        voterIds: (json['voterIds'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList(growable: false) ??
            const <String>[],
      );
}

/// Interactive poll attached to a chat or channel message.
@immutable
class ChatPoll {
  const ChatPoll({
    required this.id,
    required this.question,
    required this.options,
    this.allowMultipleAnswers = false,
    this.isAnonymous = true,
    this.isClosed = false,
  });

  final String id, question;
  final List<ChatPollOption> options;
  final bool allowMultipleAnswers, isAnonymous, isClosed;

  int get totalVotes {
    var total = 0;
    for (final option in options) {
      total += option.voteCount;
    }
    return total;
  }

  bool hasVoted(String userId) =>
      options.any((option) => option.voterIds.contains(userId));

  ChatPoll copyWith({
    String? id,
    String? question,
    List<ChatPollOption>? options,
    bool? allowMultipleAnswers,
    bool? isAnonymous,
    bool? isClosed,
  }) =>
      ChatPoll(
        id: id ?? this.id,
        question: question ?? this.question,
        options: options ?? this.options,
        allowMultipleAnswers: allowMultipleAnswers ?? this.allowMultipleAnswers,
        isAnonymous: isAnonymous ?? this.isAnonymous,
        isClosed: isClosed ?? this.isClosed,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id, 'question': question,
        'options': options.map((e) => e.toJson()).toList(growable: false),
        'allowMultipleAnswers': allowMultipleAnswers,
        'isAnonymous': isAnonymous, 'isClosed': isClosed,
      };

  factory ChatPoll.fromJson(Map<String, dynamic> json) => ChatPoll(
        id: json['id'] as String? ?? '',
        question: json['question'] as String? ?? '',
        options: (json['options'] as List<dynamic>?)
                ?.map((e) => ChatPollOption.fromJson(e as Map<String, dynamic>))
                .toList(growable: false) ??
            const <ChatPollOption>[],
        allowMultipleAnswers: json['allowMultipleAnswers'] as bool? ?? false,
        isAnonymous: json['isAnonymous'] as bool? ?? true,
        isClosed: json['isClosed'] as bool? ?? false,
      );
}

/// Shared location pin card.
@immutable
class ChatLocationAttachment {
  const ChatLocationAttachment({
    required this.title,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.liveMinutesRemaining,
  });

  final String title, address;
  final double latitude, longitude;
  final int? liveMinutesRemaining;

  bool get isLive => (liveMinutesRemaining ?? 0) > 0;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title, 'address': address, 'latitude': latitude,
        'longitude': longitude, 'liveMinutesRemaining': liveMinutesRemaining,
      };

  factory ChatLocationAttachment.fromJson(Map<String, dynamic> json) =>
      ChatLocationAttachment(
        title: json['title'] as String? ?? '',
        address: json['address'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
        liveMinutesRemaining: (json['liveMinutesRemaining'] as num?)?.toInt(),
      );
}

/// Shared contact card inside chat.
@immutable
class ChatContactAttachment {
  const ChatContactAttachment({
    required this.displayName,
    required this.phoneNumber,
    this.handle = '',
    this.avatarUrl,
  });

  final String displayName, phoneNumber, handle;
  final String? avatarUrl;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'displayName': displayName, 'phoneNumber': phoneNumber,
        'handle': handle, 'avatarUrl': avatarUrl,
      };

  factory ChatContactAttachment.fromJson(Map<String, dynamic> json) =>
      ChatContactAttachment(
        displayName: json['displayName'] as String? ?? '',
        phoneNumber: json['phoneNumber'] as String? ?? '',
        handle: json['handle'] as String? ?? '',
        avatarUrl: json['avatarUrl'] as String?,
      );
}

/// Expressive sticker card for Instagram/Telegram-style sticker sending.
@immutable
class ChatStickerItem {
  const ChatStickerItem({
    required this.id,
    required this.label,
    required this.glyph,
    required this.subtitle,
    this.assetUrl,
  });

  final String id, label, glyph, subtitle;
  final String? assetUrl;
}

/// Staged attachment held in the composer tray prior to sending.
@immutable
class ChatDraftAttachment {
  const ChatDraftAttachment({
    required this.id,
    required this.type,
    this.url,
    this.localPath,
    this.width = 1080,
    this.height = 1080,
    this.duration = Duration.zero,
    this.fileSizeBytes,
    this.fileName,
    this.mimeType,
    this.proceduralSeed = 1,
    this.caption = '',
    this.waveformSamples = const <double>[],
  });

  final String id;
  final MediaAssetType type;
  final String? url, localPath, fileName, mimeType;
  final double width, height;
  final Duration duration;
  final int? fileSizeBytes;
  final int proceduralSeed;
  final String caption;
  final List<double> waveformSamples;

  ChatMediaAttachment toMediaAttachment() => ChatMediaAttachment(
        id: id, type: type, url: url, localPath: localPath,
        width: width, height: height, duration: duration,
        fileSizeBytes: fileSizeBytes, fileName: fileName, mimeType: mimeType,
        waveformSamples: waveformSamples, proceduralSeed: proceduralSeed,
        caption: caption,
      );
}
