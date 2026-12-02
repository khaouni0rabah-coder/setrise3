enum MsgType { text, image, video, audio, file, location, sticker, poll }
enum MsgStatus { sending, sent, delivered, read }

class Reaction {
  final String emoji;
  int count;
  bool mine;
  Reaction({required this.emoji, this.count = 1, this.mine = false});

  /// alias للتوافق مع الكود القديم
  bool get isMyReaction => mine;
}

class Message {
  final String id;
  final String senderId;
  final MsgType type;
  final String? text;
  final String? mediaEmoji;
  final String? fileName;
  final String? fileExt;
  final int? fileSize;
  final int? audioDuration;
  final String? locationName;
  final Message? replyTo;
  final MsgStatus status;
  final DateTime createdAt;
  final bool isDeleted;
  final bool isStarred;
  final bool isForwarded;
  final List<Reaction> reactions;

  Message({
    required this.id,
    required this.senderId,
    required this.type,
    this.text,
    this.mediaEmoji,
    this.fileName,
    this.fileExt,
    this.fileSize,
    this.audioDuration,
    this.locationName,
    this.replyTo,
    this.status = MsgStatus.sent,
    required this.createdAt,
    this.isDeleted = false,
    this.isStarred = false,
    this.isForwarded = false,
    this.reactions = const [],
  });

  bool get isMe => senderId == 'me';

  /// نص الوقت بصيغة HH:MM
  String get timeText {
    final h = createdAt.hour.toString().padLeft(2, '0');
    final m = createdAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Message copyWith({
    String? id,
    String? senderId,
    MsgType? type,
    String? text,
    String? mediaEmoji,
    String? fileName,
    String? fileExt,
    int? fileSize,
    int? audioDuration,
    String? locationName,
    Message? replyTo,
    MsgStatus? status,
    DateTime? createdAt,
    bool? isDeleted,
    bool? isStarred,
    bool? isForwarded,
    List<Reaction>? reactions,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      type: type ?? this.type,
      text: text ?? this.text,
      mediaEmoji: mediaEmoji ?? this.mediaEmoji,
      fileName: fileName ?? this.fileName,
      fileExt: fileExt ?? this.fileExt,
      fileSize: fileSize ?? this.fileSize,
      audioDuration: audioDuration ?? this.audioDuration,
      locationName: locationName ?? this.locationName,
      replyTo: replyTo ?? this.replyTo,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isStarred: isStarred ?? this.isStarred,
      isForwarded: isForwarded ?? this.isForwarded,
      reactions: reactions ?? this.reactions,
    );
  }

  String get fileSizeText {
    if (fileSize == null) return '';
    if (fileSize! < 1024) return '${fileSize} B';
    if (fileSize! < 1024 * 1024) return '${(fileSize! / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize! / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

enum ConvType { friend, group, channel, broadcast }

class User {
  final String id;
  final String name;
  final String username;
  final String avatar;
  final bool isOnline;
  final String? lastSeen;
  final ConvType type;
  final bool isVerified;

  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.avatar,
    this.isOnline = false,
    this.lastSeen,
    this.type = ConvType.friend,
    this.isVerified = false,
  });

  String get lastSeenText => isOnline ? 'متصل الآن' : (lastSeen ?? 'منذ فترة');
}

class Conversation {
  final String id;
  final User user;
  final ConvType type;
  final String? groupName;
  final String? groupAvatar;
  final int? membersCount;
  final Message? lastMessage;
  final int unread;
  final bool isArchived;
  final bool isMuted;
  final bool isPinned;
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.user,
    required this.type,
    this.groupName,
    this.groupAvatar,
    this.membersCount,
    this.lastMessage,
    this.unread = 0,
    this.isArchived = false,
    this.isMuted = false,
    this.isPinned = false,
    required this.updatedAt,
  });

  /// alias: اسم العرض (يستخدم في widgets/)
  String get name => groupName ?? user.name;

  /// alias: عدد غير المقروء
  int get unreadCount => unread;

  /// alias: حالة الاتصال
  bool get isOnline => user.isOnline;

  /// alias: المستخدم موثَّق
  bool get isVerified => user.isVerified;

  /// alias: نص آخر رسالة
  String? get lastMessageText => lastMessage?.text ?? lastMessage?.mediaEmoji;

  /// alias: وقت آخر رسالة
  DateTime? get lastMessageTime => lastMessage?.createdAt ?? updatedAt;

  /// alias: حالة آخر رسالة
  MsgStatus? get lastMessageStatus => lastMessage?.status;

  String get displayName => groupName ?? user.name;
  String get displayAvatar => groupAvatar ?? user.avatar;
  bool get isGroup => type == ConvType.group;
  bool get isChannel => type == ConvType.channel;

  /// بيانات وهمية للاختبار (للأكواد القديمة التي تستدعي Conversation.getMockConversations())
  static List<Conversation> getMockConversations() {
    return [
      Conversation(
        id: 'c1',
        user: const User(id: 'u1', name: 'Ahmed K.', username: '@ahmed_k', avatar: '🧑', isOnline: true, isVerified: true),
        type: ConvType.friend,
        lastMessage: Message(id: 'm1', senderId: 'u1', type: MsgType.text, text: 'رائع! متى الإطلاق؟', createdAt: DateTime.now().subtract(const Duration(minutes: 5))),
        unread: 2,
        updatedAt: DateTime.now().subtract(const Duration(minutes: 5)),
        isPinned: true,
      ),
      Conversation(
        id: 'c2',
        user: const User(id: 'u2', name: 'Sara M.', username: '@sara_m', avatar: '👩'),
        type: ConvType.friend,
        lastMessage: Message(id: 'm2', senderId: 'me', type: MsgType.image, mediaEmoji: '🖼️', createdAt: DateTime.now().subtract(const Duration(hours: 1))),
        updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      Conversation(
        id: 'c3',
        user: const User(id: 'u3', name: 'Omar T.', username: '@omar_t', avatar: '👨', isOnline: true),
        type: ConvType.group,
        groupName: 'Flutter Devs',
        groupAvatar: '👥',
        membersCount: 120,
        lastMessage: Message(id: 'm3', senderId: 'u3', type: MsgType.text, text: 'لقاء السبت القادم', createdAt: DateTime.now().subtract(const Duration(hours: 3))),
        unread: 5,
        updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
        isMuted: true,
      ),
      Conversation(
        id: 'c4',
        user: const User(id: 'u4', name: 'Lina R.', username: '@lina_r', avatar: '👩‍💻', isVerified: true),
        type: ConvType.channel,
        groupName: 'SetRise Updates',
        groupAvatar: '📢',
        membersCount: 5000,
        lastMessage: Message(id: 'm4', senderId: 'u4', type: MsgType.text, text: 'تحديث جديد متاح!', createdAt: DateTime.now().subtract(const Duration(days: 1))),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}
