import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../models/chat_media.dart';
import '../models/chat_message.dart';
import '../models/chat_user.dart';

/// Deterministic seed dataset used when running the standalone local repository
/// without an attached SetRise 3 backend.
///
/// All entities use stable IDs so profiles, replies, reactions, forwards, and
/// media Hero tags remain consistent across the inbox, room, and info screens.
abstract final class ChatSeedData {
  static const String currentUserId = 'u_me';

  static DateTime _ago({int days = 0, int hours = 0, int minutes = 0}) =>
      DateTime.now().subtract(Duration(days: days, hours: hours, minutes: minutes));

  static List<ChatUser> buildUsers() {
    final now = DateTime.now();
    return <ChatUser>[
      ChatUser(
        id: currentUserId,
        displayName: 'أنت (كريم المنصور)',
        username: 'karim.dev',
        avatarSignature: const <int>[0xFF262B33, 0xFF0F1216],
        isVerified: true,
        isOnline: true,
        bio: 'Flutter & Motion Engineer · SetRise 3',
        isCreator: true,
        roleLabel: 'المالك',
      ),
      ChatUser(
        id: 'u_lina',
        displayName: 'لينا الحسن',
        username: 'lina.ui',
        avatarSignature: const <int>[0xFF323741, 0xFF16191F],
        isVerified: true,
        isOnline: true,
        bio: 'Product Designer · أنظمة التصميم والحركة',
        isCreator: true,
        roleLabel: 'مصممة رئيسية',
      ),
      ChatUser(
        id: 'u_omar',
        displayName: 'عمر الراشد',
        username: 'omar.motion',
        avatarSignature: const <int>[0xFF2B3038, 0xFF12151A],
        isOnline: true,
        lastSeenAt: now,
        bio: 'Motion & Rive Systems · القاهرة / دبي',
        roleLabel: 'مهندس حركة',
      ),
      ChatUser(
        id: 'u_sara',
        displayName: 'سارة العتيبي',
        username: 'sara.arch',
        avatarSignature: const <int>[0xFF383E48, 0xFF181B21],
        isVerified: true,
        isOnline: false,
        lastSeenAt: _ago(minutes: 18),
        bio: 'Senior Flutter Architect · الأداء والوسائط',
        roleLabel: 'مديرة تقنية',
      ),
      ChatUser(
        id: 'u_tariq',
        displayName: 'Tariq Nabil',
        username: 'tariq.vfx',
        avatarSignature: const <int>[0xFF2A2E35, 0xFF111317],
        isOnline: false,
        lastSeenAt: _ago(hours: 2),
        bio: 'Filmmaker & Colorist · Visual Stories',
        isCreator: true,
      ),
      ChatUser(
        id: 'u_nour',
        displayName: 'نور الدين شاكر',
        username: 'nour.sound',
        avatarSignature: const <int>[0xFF30353E, 0xFF14171D],
        isOnline: true,
        lastSeenAt: now,
        bio: 'Audio Engineer & Podcast Host',
      ),
      ChatUser(
        id: 'u_maya',
        displayName: 'Maya Al-Rashid',
        username: 'maya.studio',
        avatarSignature: const <int>[0xFF343942, 0xFF15181E],
        isVerified: true,
        isOnline: false,
        lastSeenAt: _ago(minutes: 45),
        bio: 'Creative Director · Editorial & Social',
      ),
      ChatUser(
        id: 'u_zaid',
        displayName: 'زيد القحطاني',
        username: 'zaid.devops',
        avatarSignature: const <int>[0xFF272B33, 0xFF101216],
        isOnline: false,
        lastSeenAt: _ago(days: 1, hours: 3),
        bio: 'Realtime Infrastructure · WebSocket & Edge',
      ),
    ];
  }

  static List<ChatNoteItem> buildNotes() => <ChatNoteItem>[
        ChatNoteItem(
          userId: currentUserId,
          displayName: 'ملاحظتك',
          avatarSignature: const <int>[0xFF262B33, 0xFF0F1216],
          text: 'أعمل على تصميم الرسائل v2.6',
          updatedAt: _ago(minutes: 12),
          isVerified: true,
          isOnline: true,
          isMine: true,
          conversationId: 'c_lina',
        ),
        ChatNoteItem(
          userId: 'u_lina',
          displayName: 'لينا',
          avatarSignature: const <int>[0xFF323741, 0xFF16191F],
          text: 'النسخة الجديدة من الحركة صارت جاهزة ✦',
          updatedAt: _ago(minutes: 6),
          isVerified: true,
          isOnline: true,
          conversationId: 'c_lina',
        ),
        ChatNoteItem(
          userId: 'u_omar',
          displayName: 'عمر',
          avatarSignature: const <int>[0xFF2B3038, 0xFF12151A],
          text: 'مراجعة Spring Physics الآن',
          updatedAt: _ago(minutes: 24),
          isOnline: true,
          conversationId: 'c_omar',
        ),
        ChatNoteItem(
          userId: 'u_nour',
          displayName: 'نور',
          avatarSignature: const <int>[0xFF30353E, 0xFF14171D],
          text: 'تسجيل حلقة صوتية مباشرة 🎙',
          updatedAt: _ago(minutes: 42),
          isOnline: true,
          conversationId: 'c_nour',
        ),
        ChatNoteItem(
          userId: 'u_tariq',
          displayName: 'Tariq',
          avatarSignature: const <int>[0xFF2A2E35, 0xFF111317],
          text: 'Color grading reel tonight',
          updatedAt: _ago(hours: 1),
          isVerified: true,
          conversationId: 'c_tariq',
        ),
      ];

  static List<ChatConversation> buildConversations() => <ChatConversation>[
        ChatConversation(
          id: 'c_lina', type: ConversationType.direct, title: 'لينا الحسن',
          username: 'lina.ui', avatarSignature: const <int>[0xFF323741, 0xFF16191F],
          bio: 'Product Designer · أنظمة التصميم والحركة',
          isVerified: true, isPinned: true, unreadCount: 2, onlineCount: 1,
          memberIds: const <String>[currentUserId, 'u_lina'],
          pinnedMessageIds: const <String>['m_lina_2'],
          noteText: 'النسخة الجديدة من الحركة صارت جاهزة ✦',
          noteUpdatedAt: _ago(minutes: 6),
        ),
        ChatConversation(
          id: 'c_setrise_eng', type: ConversationType.group,
          title: 'فريق تطوير SetRise 3', subtitle: 'مجموعة عمل · 8 أعضاء',
          username: 'setrise_core_team', avatarSignature: const <int>[0xFF2F343D, 0xFF14171C],
          bio: 'قناة التنسيق التقنية لفريق Flutter والواجهات والوسائط في SetRise.',
          isVerified: true, isPinned: true, unreadCount: 5, mentionCount: 1,
          memberIds: const <String>[currentUserId, 'u_lina', 'u_omar', 'u_sara', 'u_zaid', 'u_nour'],
          adminIds: const <String>[currentUserId, 'u_sara'],
          onlineCount: 4, pinnedMessageIds: const <String>['m_eng_2', 'm_eng_5'],
        ),
        ChatConversation(
          id: 'c_setrise_channel', type: ConversationType.channel,
          title: 'SetRise الإصدارات الرسمية', subtitle: 'قناة رسمية · تحديثات المنصة',
          username: 'setrise_official', avatarSignature: const <int>[0xFF252930, 0xFF0D0F12],
          bio: 'القناة الرسمية لإعلانات SetRise، التحديثات الأسبوعية، وأبرز المزايا الجديدة.',
          isVerified: true, isPinned: true, unreadCount: 3,
          subscriberCount: 48200, onlineCount: 1340,
          memberIds: const <String>[currentUserId, 'u_lina', 'u_sara', 'u_maya', 'u_tariq'],
          adminIds: const <String>[currentUserId, 'u_maya'],
          canPostInChannel: true, pinnedMessageIds: const <String>['m_ch_1'],
        ),
        ChatConversation(
          id: 'c_omar', type: ConversationType.direct, title: 'عمر الراشد',
          username: 'omar.motion', avatarSignature: const <int>[0xFF2B3038, 0xFF12151A],
          bio: 'Motion & Rive Systems · القاهرة / دبي',
          unreadCount: 1, onlineCount: 1,
          memberIds: const <String>[currentUserId, 'u_omar'],
          noteText: 'مراجعة Spring Physics الآن', noteUpdatedAt: _ago(minutes: 24),
        ),
        ChatConversation(
          id: 'c_visual_lab', type: ConversationType.channel,
          title: 'مختبر الصورة والسينما', subtitle: 'قناة بصرية · صور وفيديو',
          username: 'visual_cinema_lab', avatarSignature: const <int>[0xFF363B44, 0xFF16191E],
          bio: 'مساحة يومية لمشاركة لقطات السينما، التلوين الطبيعي، واختبارات الفيديو.',
          isVerified: true, isMuted: false, unreadCount: 0,
          subscriberCount: 19650, onlineCount: 412,
          memberIds: const <String>[currentUserId, 'u_tariq', 'u_maya', 'u_lina'],
          adminIds: const <String>['u_tariq'], canPostInChannel: false,
        ),
        ChatConversation(
          id: 'c_sara', type: ConversationType.direct, title: 'سارة العتيبي',
          username: 'sara.arch', avatarSignature: const <int>[0xFF383E48, 0xFF181B21],
          bio: 'Senior Flutter Architect · الأداء والوسائط',
          isVerified: true, unreadCount: 0,
          memberIds: const <String>[currentUserId, 'u_sara'],
        ),
        ChatConversation(
          id: 'c_nour', type: ConversationType.direct, title: 'نور الدين شاكر',
          username: 'nour.sound', avatarSignature: const <int>[0xFF30353E, 0xFF14171D],
          bio: 'Audio Engineer & Podcast Host', unreadCount: 0, onlineCount: 1,
          memberIds: const <String>[currentUserId, 'u_nour'],
          noteText: 'تسجيل حلقة صوتية مباشرة 🎙', noteUpdatedAt: _ago(minutes: 42),
        ),
        ChatConversation(
          id: 'c_maya', type: ConversationType.direct, title: 'Maya Al-Rashid',
          username: 'maya.studio', avatarSignature: const <int>[0xFF343942, 0xFF15181E],
          bio: 'Creative Director · Editorial & Social',
          isVerified: true, isMuted: true, unreadCount: 0,
          memberIds: const <String>[currentUserId, 'u_maya'],
        ),
        ChatConversation(
          id: 'c_tariq', type: ConversationType.direct, title: 'Tariq Nabil',
          username: 'tariq.vfx', avatarSignature: const <int>[0xFF2A2E35, 0xFF111317],
          bio: 'Filmmaker & Colorist · Visual Stories',
          isVerified: true, unreadCount: 0,
          memberIds: const <String>[currentUserId, 'u_tariq'],
          noteText: 'Color grading reel tonight', noteUpdatedAt: _ago(hours: 1),
        ),
      ];

  static Map<String, List<ChatMediaAttachment>> _buildWaveforms() =>
      <String, List<ChatMediaAttachment>>{
        'voice_lina': <ChatMediaAttachment>[
          const ChatMediaAttachment(
            id: 'att_v_lina_1', type: MediaAssetType.audio,
            duration: Duration(seconds: 28), fileSizeBytes: 224000,
            mimeType: 'audio/ogg', proceduralSeed: 11,
            waveformSamples: <double>[
              0.22, 0.45, 0.72, 0.64, 0.35, 0.58, 0.91, 0.84, 0.42, 0.31,
              0.54, 0.76, 0.88, 0.67, 0.49, 0.38, 0.62, 0.95, 0.79, 0.53,
              0.28, 0.44, 0.68, 0.81, 0.63, 0.39, 0.25, 0.51, 0.74, 0.60,
              0.41, 0.29, 0.55, 0.71, 0.48, 0.32,
            ],
          ),
        ],
        'voice_nour': <ChatMediaAttachment>[
          const ChatMediaAttachment(
            id: 'att_v_nour_1', type: MediaAssetType.audio,
            duration: Duration(seconds: 43), fileSizeBytes: 348000,
            mimeType: 'audio/ogg', proceduralSeed: 17,
            waveformSamples: <double>[
              0.18, 0.34, 0.61, 0.85, 0.92, 0.74, 0.48, 0.36, 0.52, 0.79,
              0.88, 0.66, 0.41, 0.29, 0.45, 0.73, 0.94, 0.86, 0.57, 0.38,
              0.49, 0.82, 0.90, 0.68, 0.44, 0.33, 0.59, 0.77, 0.62, 0.37,
              0.26, 0.51, 0.69, 0.54, 0.31, 0.22,
            ],
          ),
        ],
      };

  static Map<String, List<ChatMessage>> buildMessages() {
    final waveforms = _buildWaveforms();
    final now = DateTime.now();

    ChatReplyPreview replyOf(ChatMessage m, String senderName) => ChatReplyPreview(
          messageId: m.id, senderId: m.senderId, senderName: senderName,
          snippet: ChatMessage.snippetFor(
            kind: m.kind, text: m.text, attachments: m.attachments,
            poll: m.poll, location: m.location, contact: m.contact, sticker: m.sticker,
          ),
          kind: m.kind, thumbnailUrl: m.primaryAttachment?.thumbnailUrl,
          proceduralSeed: m.primaryAttachment?.proceduralSeed,
        );

    // Direct chat: Lina
    final lina1 = ChatMessage(
      id: 'm_lina_1', clientMessageId: 'cm_lina_1', conversationId: 'c_lina',
      senderId: 'u_lina', kind: MessageKind.text, status: MessageDeliveryStatus.read,
      text: 'أهلاً كريم! جهزت لك لقطات شاشة لواجهة الرسائل الجديدة بدمج سلاسة Instagram Direct مع أدوات تيليجرام الكاملة.',
      createdAt: _ago(hours: 2, minutes: 15),
      reactions: const <ChatReaction>[ChatReaction(emoji: '🔥', userIds: <String>[currentUserId])],
    );
    final lina2 = ChatMessage(
      id: 'm_lina_2', clientMessageId: 'cm_lina_2', conversationId: 'c_lina',
      senderId: 'u_lina', kind: MessageKind.image, status: MessageDeliveryStatus.read,
      text: 'ألبوم مراجعات التصميم: الوضع الداكن، شريط الملاحظات السريعة، وتخطيط الألبومات الرباعية.',
      createdAt: _ago(hours: 2, minutes: 10), isPinned: true,
      attachments: const <ChatMediaAttachment>[
        ChatMediaAttachment(id: 'att_lina_img_1', type: MediaAssetType.image, width: 1200, height: 1500, proceduralSeed: 101, caption: 'الوضع الداكن · Obsidian Monochrome'),
        ChatMediaAttachment(id: 'att_lina_img_2', type: MediaAssetType.image, width: 1200, height: 1500, proceduralSeed: 102, caption: 'عرض الألبومات والوسائط'),
        ChatMediaAttachment(id: 'att_lina_img_3', type: MediaAssetType.image, width: 1200, height: 1200, proceduralSeed: 103, caption: 'تفاصيل الأزرار التفاعلية'),
        ChatMediaAttachment(id: 'att_lina_img_4', type: MediaAssetType.image, width: 1200, height: 1200, proceduralSeed: 104, caption: 'مؤشرات القراءة والرد السريع'),
      ],
      reactions: const <ChatReaction>[
        ChatReaction(emoji: '🤍', userIds: <String>[currentUserId, 'u_lina']),
        ChatReaction(emoji: '⚡', userIds: <String>['u_omar']),
      ],
    );
    final lina3 = ChatMessage(
      id: 'm_lina_3', clientMessageId: 'cm_lina_3', conversationId: 'c_lina',
      senderId: currentUserId, kind: MessageKind.text, status: MessageDeliveryStatus.read,
      text: 'شغل نظيف جداً! التباعدات والخطوط واضحة، وأزرار التفاعل ثابتة بدون أي قفزة في الحجم.',
      createdAt: _ago(hours: 1, minutes: 52), replyTo: replyOf(lina2, 'لينا الحسن'),
    );
    final lina4 = ChatMessage(
      id: 'm_lina_4', clientMessageId: 'cm_lina_4', conversationId: 'c_lina',
      senderId: 'u_lina', kind: MessageKind.voice, status: MessageDeliveryStatus.read,
      createdAt: _ago(minutes: 36), attachments: waveforms['voice_lina']!,
    );
    final lina5 = ChatMessage(
      id: 'm_lina_5', clientMessageId: 'cm_lina_5', conversationId: 'c_lina',
      senderId: 'u_lina', kind: MessageKind.videoNote, status: MessageDeliveryStatus.delivered,
      createdAt: _ago(minutes: 11),
      attachments: const <ChatMediaAttachment>[
        ChatMediaAttachment(id: 'att_lina_vnote_1', type: MediaAssetType.videoNote, width: 640, height: 640, duration: Duration(seconds: 14), proceduralSeed: 109),
      ],
    );

    // Group: SetRise Engineering
    final eng1 = ChatMessage(
      id: 'm_eng_1', clientMessageId: 'cm_eng_1', conversationId: 'c_setrise_eng',
      senderId: 'u_zaid', kind: MessageKind.text, status: MessageDeliveryStatus.read,
      text: 'تم تحديث طبقة التزامن اللحظي وإضافة معرّف clientMessageId لكل رسالة صادرة لمنع التكرار عند إعادة المحاولة.',
      createdAt: _ago(hours: 5),
    );
    final eng2 = ChatMessage(
      id: 'm_eng_2', clientMessageId: 'cm_eng_2', conversationId: 'c_setrise_eng',
      senderId: 'u_sara', kind: MessageKind.text, status: MessageDeliveryStatus.read,
      text: 'تذكير هندسي: كل أزرار الإرسال والتسجيل تحافظ على مساحة 44×44 ثابتة، وكل حركة سحب للرد تطلق اهتزازاً خفيفاً مرة واحدة فقط عند تجاوز العتبة.',
      createdAt: _ago(hours: 4, minutes: 20), isPinned: true,
      reactions: const <ChatReaction>[ChatReaction(emoji: '👏', userIds: <String>[currentUserId, 'u_lina', 'u_omar'])],
    );
    final eng3 = ChatMessage(
      id: 'm_eng_3', clientMessageId: 'cm_eng_3', conversationId: 'c_setrise_eng',
      senderId: 'u_omar', kind: MessageKind.video, status: MessageDeliveryStatus.read,
      text: 'اختبار حركة Swipe-to-Reply والـ Lightbox مع السحب للأسفل للإغلاق.',
      createdAt: _ago(hours: 3, minutes: 10),
      attachments: const <ChatMediaAttachment>[
        ChatMediaAttachment(id: 'att_eng_vid_1', type: MediaAssetType.video, width: 1280, height: 720, duration: Duration(seconds: 32), fileSizeBytes: 8420000, mimeType: 'video/mp4', proceduralSeed: 204, caption: 'تسجيل حركة الواجهة 120Hz'),
      ],
      reactions: const <ChatReaction>[
        ChatReaction(emoji: '🔥', userIds: <String>[currentUserId, 'u_sara']),
        ChatReaction(emoji: '💯', userIds: <String>['u_zaid']),
      ],
    );
    final eng4 = ChatMessage(
      id: 'm_eng_4', clientMessageId: 'cm_eng_4', conversationId: 'c_setrise_eng',
      senderId: 'u_lina', kind: MessageKind.file, status: MessageDeliveryStatus.read,
      text: 'حزمة التوثيق الكاملة لمهارات الواجهة v2.6.0 جاهزة للربط.',
      createdAt: _ago(hours: 2, minutes: 5),
      attachments: const <ChatMediaAttachment>[
        ChatMediaAttachment(id: 'att_eng_file_1', type: MediaAssetType.document, fileName: 'SETRISE_AI_PACKAGE_v2.6.0.json', fileSizeBytes: 317440, mimeType: 'application/json', proceduralSeed: 208),
      ],
    );
    final eng5 = ChatMessage(
      id: 'm_eng_5', clientMessageId: 'cm_eng_5', conversationId: 'c_setrise_eng',
      senderId: currentUserId, kind: MessageKind.poll, status: MessageDeliveryStatus.read,
      createdAt: _ago(minutes: 48), isPinned: true,
      poll: ChatPoll(
        id: 'poll_eng_release',
        question: 'ما الأسلوب الافتراضي المفضل لعرض فقاعات الدردشة؟',
        isAnonymous: false,
        options: const <ChatPollOption>[
          ChatPollOption(id: 'opt_tg', label: 'نمط تيليجرام الغني (مجلدات + ألبومات + قنوات)', voterIds: <String>[currentUserId, 'u_sara', 'u_zaid']),
          ChatPollOption(id: 'opt_ig', label: 'نمط Instagram Direct الأنيق (ملاحظات + فقاعات مسطحة)', voterIds: <String>['u_lina', 'u_omar']),
          ChatPollOption(id: 'opt_hybrid', label: 'هجين قابل للتبديل الفوري من الإعدادات', voterIds: <String>['u_nour']),
        ],
      ),
    );
    final eng6 = ChatMessage(
      id: 'm_eng_6', clientMessageId: 'cm_eng_6', conversationId: 'c_setrise_eng',
      senderId: 'u_sara', kind: MessageKind.text, status: MessageDeliveryStatus.delivered,
      text: '@karim.dev ممتاز — خلينا نخلي التبديل بين نمط تيليجرام ونمط إنستقرام فوري بدون إعادة بناء الشجرة كلها.',
      createdAt: _ago(minutes: 19), replyTo: replyOf(eng5, 'أنت (كريم المنصور)'),
    );

    // Channel: SetRise Official
    final ch1 = ChatMessage(
      id: 'm_ch_1', clientMessageId: 'cm_ch_1', conversationId: 'c_setrise_channel',
      senderId: 'u_maya', kind: MessageKind.text, status: MessageDeliveryStatus.read,
      text: 'إطلاق تحديث الرسائل v2.6: دعم كامل للمجموعات، القنوات الرسمية، ألبومات الصور عالية الدقة، الملاحظات الصوتية مع التحكم بالسرعة، الرسائل الدائرية، والتصميم الأحادي الهادئ للوضعين الداكن والفاتح.',
      createdAt: _ago(days: 1, hours: 2), isPinned: true, viewCount: 31420,
      reactions: const <ChatReaction>[
        ChatReaction(emoji: '🔥', userIds: <String>[currentUserId, 'u_lina', 'u_omar', 'u_sara']),
        ChatReaction(emoji: '🤍', userIds: <String>['u_tariq', 'u_nour']),
        ChatReaction(emoji: '🚀', userIds: <String>['u_zaid']),
      ],
    );
    final ch2 = ChatMessage(
      id: 'm_ch_2', clientMessageId: 'cm_ch_2', conversationId: 'c_setrise_channel',
      senderId: 'u_maya', kind: MessageKind.image, status: MessageDeliveryStatus.read,
      text: 'معرض لمحات من النظام البصري الجديد: تباين مدروس، ألوان طبيعية للصور والفيديو، وحركة سلسة تحترم إعداد تقليل الحركة.',
      createdAt: _ago(hours: 6), viewCount: 18940,
      attachments: const <ChatMediaAttachment>[
        ChatMediaAttachment(id: 'att_ch_img_1', type: MediaAssetType.image, width: 1600, height: 1000, proceduralSeed: 301, caption: 'تصميم الشاشة الرئيسية للمحادثات'),
        ChatMediaAttachment(id: 'att_ch_img_2', type: MediaAssetType.image, width: 1600, height: 1000, proceduralSeed: 302, caption: 'معاينة الوسائط بملء الشاشة'),
      ],
      reactions: const <ChatReaction>[
        ChatReaction(emoji: '👏', userIds: <String>[currentUserId, 'u_lina']),
        ChatReaction(emoji: '✨', userIds: <String>['u_omar', 'u_tariq']),
      ],
    );
    final ch3 = ChatMessage(
      id: 'm_ch_3', clientMessageId: 'cm_ch_3', conversationId: 'c_setrise_channel',
      senderId: currentUserId, kind: MessageKind.poll, status: MessageDeliveryStatus.read,
      createdAt: _ago(hours: 1, minutes: 15), viewCount: 9420,
      poll: ChatPoll(
        id: 'poll_ch_next',
        question: 'أي ميزة تريدون توسيعها في التحديث القادم؟',
        options: const <ChatPollOption>[
          ChatPollOption(id: 'opt_live', label: 'غرف البث المباشر الصوتية داخل القنوات', voterIds: <String>['u_lina', 'u_nour', 'u_omar', 'u_zaid']),
          ChatPollOption(id: 'opt_translate', label: 'الترجمة الفورية للرسائل العربية والإنجليزية', voterIds: <String>['u_sara', 'u_tariq']),
          ChatPollOption(id: 'opt_folders', label: 'مجلدات محادثات مخصصة غير محدودة', voterIds: <String>[currentUserId, 'u_maya', 'u_nour']),
        ],
      ),
      reactions: const <ChatReaction>[ChatReaction(emoji: '🚀', userIds: <String>['u_lina', 'u_zaid'])],
    );

    // Omar DM
    final omar1 = ChatMessage(
      id: 'm_omar_1', clientMessageId: 'cm_omar_1', conversationId: 'c_omar',
      senderId: 'u_omar', kind: MessageKind.sticker, status: MessageDeliveryStatus.read,
      createdAt: _ago(hours: 1, minutes: 40),
      sticker: const ChatStickerItem(id: 'stk_ship_it', label: 'إطلاق فوري', glyph: '✦', subtitle: 'SHIP · 120Hz'),
    );
    final omar2 = ChatMessage(
      id: 'm_omar_2', clientMessageId: 'cm_omar_2', conversationId: 'c_omar',
      senderId: currentUserId, kind: MessageKind.text, status: MessageDeliveryStatus.read,
      text: 'استلمت الملصق! جرب السحب يميناً على أي رسالة للرد السريع أو الضغط المطول لقائمة التفاعلات.',
      createdAt: _ago(hours: 1, minutes: 22),
    );
    final omar3 = ChatMessage(
      id: 'm_omar_3', clientMessageId: 'cm_omar_3', conversationId: 'c_omar',
      senderId: 'u_omar', kind: MessageKind.text, status: MessageDeliveryStatus.delivered,
      text: 'حركة الرجوع بالنابض (Spring) ناعمة جداً حتى لو سحبت الرسالة ثم ألغيت قبل العتبة.',
      createdAt: _ago(minutes: 24),
      reactions: const <ChatReaction>[ChatReaction(emoji: '⚡', userIds: <String>[currentUserId])],
    );

    // Visual Lab Channel
    final lab1 = ChatMessage(
      id: 'm_lab_1', clientMessageId: 'cm_lab_1', conversationId: 'c_visual_lab',
      senderId: 'u_tariq', kind: MessageKind.video, status: MessageDeliveryStatus.read,
      text: 'لقطة تجريبية من تصوير الأمس — التلوين الطبيعي يحافظ على عمق الأسود وتفاصيل الإضاءة.',
      createdAt: _ago(hours: 9), viewCount: 8420,
      attachments: const <ChatMediaAttachment>[
        ChatMediaAttachment(id: 'att_lab_vid_1', type: MediaAssetType.video, width: 1920, height: 1080, duration: Duration(seconds: 47), fileSizeBytes: 14600000, mimeType: 'video/mp4', proceduralSeed: 401, caption: 'Reel 04 · Natural Monochrome & Warm Light'),
      ],
      reactions: const <ChatReaction>[ChatReaction(emoji: '🤍', userIds: <String>[currentUserId, 'u_maya', 'u_lina'])],
    );
    final lab2 = ChatMessage(
      id: 'm_lab_2', clientMessageId: 'cm_lab_2', conversationId: 'c_visual_lab',
      senderId: 'u_tariq', kind: MessageKind.image, status: MessageDeliveryStatus.read,
      text: 'ثلاثية الإضاءة المعمارية من الجلسة المسائية.',
      createdAt: _ago(hours: 4), viewCount: 6180,
      attachments: const <ChatMediaAttachment>[
        ChatMediaAttachment(id: 'att_lab_img_1', type: MediaAssetType.image, width: 1200, height: 1600, proceduralSeed: 402, caption: 'اللقطة الأولى — تباين الظل'),
        ChatMediaAttachment(id: 'att_lab_img_2', type: MediaAssetType.image, width: 1200, height: 1200, proceduralSeed: 403, caption: 'اللقطة الثانية — هندسة الضوء'),
        ChatMediaAttachment(id: 'att_lab_img_3', type: MediaAssetType.image, width: 1200, height: 1200, proceduralSeed: 404, caption: 'اللقطة الثالثة — تفصيل المعدن'),
      ],
    );

    // Sara DM
    final sara1 = ChatMessage(
      id: 'm_sara_1', clientMessageId: 'cm_sara_1', conversationId: 'c_sara',
      senderId: 'u_sara', kind: MessageKind.location, status: MessageDeliveryStatus.read,
      text: 'نلتقي هنا لمراجعة الأداء على الأجهزة المتوسطة.',
      createdAt: _ago(days: 1),
      location: const ChatLocationAttachment(
        title: 'استوديو SetRise — مركز الابتكار',
        address: 'طريق الملك فهد، الرياض', latitude: 24.7136, longitude: 46.6753,
      ),
    );
    final sara2 = ChatMessage(
      id: 'm_sara_2', clientMessageId: 'cm_sara_2', conversationId: 'c_sara',
      senderId: currentUserId, kind: MessageKind.text, status: MessageDeliveryStatus.read,
      text: 'تمام يا سارة، سأجهز قائمة فحص RTL و LTR واختبار لوحة المفاتيح قبل الاجتماع.',
      createdAt: _ago(hours: 22), replyTo: replyOf(sara1, 'سارة العتيبي'),
    );

    // Nour, Maya, Tariq DMs
    final nour1 = ChatMessage(
      id: 'm_nour_1', clientMessageId: 'cm_nour_1', conversationId: 'c_nour',
      senderId: 'u_nour', kind: MessageKind.voice, status: MessageDeliveryStatus.read,
      createdAt: _ago(hours: 3, minutes: 40), attachments: waveforms['voice_nour']!,
      reactions: const <ChatReaction>[ChatReaction(emoji: '🎙️', userIds: <String>[currentUserId])],
    );
    final maya1 = ChatMessage(
      id: 'm_maya_1', clientMessageId: 'cm_maya_1', conversationId: 'c_maya',
      senderId: 'u_maya', kind: MessageKind.contact, status: MessageDeliveryStatus.read,
      createdAt: _ago(days: 2),
      contact: const ChatContactAttachment(
        displayName: 'استوديو الإنتاج البصري',
        phoneNumber: '+971 50 842 1904', handle: '@setrise.studio',
      ),
    );
    final tariq1 = ChatMessage(
      id: 'm_tariq_1', clientMessageId: 'cm_tariq_1', conversationId: 'c_tariq',
      senderId: 'u_tariq', kind: MessageKind.text, status: MessageDeliveryStatus.read,
      text: 'Hey Karim, just pushed the updated editorial stills for the direct thread preview.',
      createdAt: _ago(hours: 7),
    );
    final tariq2 = ChatMessage(
      id: 'm_tariq_2', clientMessageId: 'cm_tariq_2', conversationId: 'c_tariq',
      senderId: currentUserId, kind: MessageKind.text, status: MessageDeliveryStatus.read,
      text: 'Looks crisp Tariq — Hero transitions and pinch-to-zoom are live in the lightbox now.',
      createdAt: now.subtract(const Duration(hours: 6, minutes: 45)),
    );

    return <String, List<ChatMessage>>{
      'c_lina': <ChatMessage>[lina1, lina2, lina3, lina4, lina5],
      'c_setrise_eng': <ChatMessage>[eng1, eng2, eng3, eng4, eng5, eng6],
      'c_setrise_channel': <ChatMessage>[ch1, ch2, ch3],
      'c_omar': <ChatMessage>[omar1, omar2, omar3],
      'c_visual_lab': <ChatMessage>[lab1, lab2],
      'c_sara': <ChatMessage>[sara1, sara2],
      'c_nour': <ChatMessage>[nour1],
      'c_maya': <ChatMessage>[maya1],
      'c_tariq': <ChatMessage>[tariq1, tariq2],
    };
  }

  static List<ChatCallEntry> buildCalls() => <ChatCallEntry>[
        ChatCallEntry(
          id: 'call_1', conversationId: 'c_lina', peerName: 'لينا الحسن',
          peerHandle: '@lina.ui', avatarSignature: const <int>[0xFF323741, 0xFF16191F],
          direction: ChatCallDirection.incoming, mediaKind: ChatCallMediaKind.video,
          timestamp: _ago(minutes: 40), isVerified: true,
          duration: const Duration(minutes: 14, seconds: 22),
        ),
        ChatCallEntry(
          id: 'call_2', conversationId: 'c_setrise_eng', peerName: 'فريق تطوير SetRise 3',
          peerHandle: '5 مشاركين', avatarSignature: const <int>[0xFF2F343D, 0xFF14171C],
          direction: ChatCallDirection.outgoing, mediaKind: ChatCallMediaKind.voice,
          timestamp: _ago(hours: 4), isVerified: true,
          duration: const Duration(minutes: 38, seconds: 5),
        ),
        ChatCallEntry(
          id: 'call_3', conversationId: 'c_omar', peerName: 'عمر الراشد',
          peerHandle: '@omar.motion', avatarSignature: const <int>[0xFF2B3038, 0xFF12151A],
          direction: ChatCallDirection.missed, mediaKind: ChatCallMediaKind.video,
          timestamp: _ago(hours: 9),
        ),
        ChatCallEntry(
          id: 'call_4', conversationId: 'c_nour', peerName: 'نور الدين شاكر',
          peerHandle: '@nour.sound', avatarSignature: const <int>[0xFF30353E, 0xFF14171D],
          direction: ChatCallDirection.outgoing, mediaKind: ChatCallMediaKind.voice,
          timestamp: _ago(days: 1, hours: 2),
          duration: const Duration(minutes: 9, seconds: 47),
        ),
      ];
}
