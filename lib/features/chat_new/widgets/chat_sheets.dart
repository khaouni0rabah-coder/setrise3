import 'package:flutter/material.dart';

import '../controllers/chat_controller.dart';
import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../models/chat_media.dart';
import '../models/chat_message.dart';
import '../models/chat_user.dart';
import '../services/chat_export_service.dart';
import '../services/chat_media_service.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import 'chat_interactive_controls.dart';
import 'chat_media_widgets.dart';

/// Standard SetRise monochrome bottom sheet wrapper with safe-area handling.
Future<T?> showChatModalSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final palette = ChatThemeData.of(context).palette;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    backgroundColor: palette.surface,
    barrierColor: palette.scrim,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.vertical(
        top: Radius.circular(ChatRadii.sheet),
      ),
    ),
    builder: (BuildContext sheetContext) {
      return ChatThemeScope(
        theme: ChatThemeData.of(context),
        child: builder(sheetContext),
      );
    },
  );
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Center(
      child: Container(
        width: 38,
        height: 4,
        margin: const EdgeInsets.only(top: 10, bottom: 14),
        decoration: BoxDecoration(
          color: palette.outline,
          borderRadius: BorderRadius.circular(ChatRadii.pill),
        ),
      ),
    );
  }
}

/// Actions returned by [ChatMessageContextMenu].
enum ChatMessageMenuAction {
  reply,
  copy,
  forward,
  pin,
  star,
  edit,
  select,
  delete,
}

class ChatMessageMenuResult {
  const ChatMessageMenuResult({
    this.action,
    this.selectedEmoji,
  });

  final ChatMessageMenuAction? action;
  final String? selectedEmoji;
}

/// Long-press Telegram + Instagram Direct message context sheet with quick
/// reaction strip and full message actions.
class ChatMessageContextMenu extends StatelessWidget {
  const ChatMessageContextMenu({
    super.key,
    required this.message,
    required this.isMine,
    required this.currentUserId,
  });

  final ChatMessage message;
  final bool isMine;
  final String currentUserId;

  static const List<String> quickEmojis = <String>[
    '🤍',
    '🔥',
    '👏',
    '⚡',
    '😂',
    '💯',
    '🚀',
  ];

  static Future<ChatMessageMenuResult?> show(
    BuildContext context, {
    required ChatMessage message,
    required bool isMine,
    required String currentUserId,
  }) {
    return showChatModalSheet<ChatMessageMenuResult>(
      context,
      builder: (_) => ChatMessageContextMenu(
        message: message,
        isMine: isMine,
        currentUserId: currentUserId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final canEdit = isMine &&
        message.kind == MessageKind.text &&
        !message.isDeleted;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const _SheetHandle(),
          // Quick reactions strip.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.md),
            child: Row(
              children: quickEmojis.map((String emoji) {
                final active = message.reactions.any(
                  (r) => r.emoji == emoji && r.reactedBy(currentUserId),
                );
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () {
                      ChatHaptics.selection();
                      Navigator.of(context).pop(
                        ChatMessageMenuResult(selectedEmoji: emoji),
                      );
                    },
                    borderRadius: BorderRadius.circular(ChatRadii.pill),
                    child: AnimatedContainer(
                      duration: ChatMotion.effectiveDuration(
                        context,
                        ChatMotion.micro,
                      ),
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: active
                            ? palette.actionPrimary
                            : palette.surfaceRaised,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active ? palette.actionPrimary : palette.outline,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 21)),
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
          ),
          const SizedBox(height: ChatSpacing.sm),
          Divider(height: 1, color: palette.outlineSubtle),
          _MenuTile(
            icon: Icons.reply_rounded,
            label: 'رد على الرسالة',
            onTap: () => Navigator.of(context).pop(
              const ChatMessageMenuResult(action: ChatMessageMenuAction.reply),
            ),
          ),
          _MenuTile(
            icon: Icons.copy_rounded,
            label: 'نسخ النص',
            onTap: () => Navigator.of(context).pop(
              const ChatMessageMenuResult(action: ChatMessageMenuAction.copy),
            ),
          ),
          _MenuTile(
            icon: Icons.forward_rounded,
            label: 'إعادة توجيه',
            onTap: () => Navigator.of(context).pop(
              const ChatMessageMenuResult(action: ChatMessageMenuAction.forward),
            ),
          ),
          _MenuTile(
            icon: message.isPinned
                ? Icons.push_pin_outlined
                : Icons.push_pin_rounded,
            label: message.isPinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى',
            onTap: () => Navigator.of(context).pop(
              const ChatMessageMenuResult(action: ChatMessageMenuAction.pin),
            ),
          ),
          _MenuTile(
            icon: message.isStarred
                ? Icons.star_rounded
                : Icons.star_border_rounded,
            label: message.isStarred ? 'إزالة من المحفوظات' : 'حفظ في المفضلة',
            onTap: () => Navigator.of(context).pop(
              const ChatMessageMenuResult(action: ChatMessageMenuAction.star),
            ),
          ),
          if (canEdit)
            _MenuTile(
              icon: Icons.edit_outlined,
              label: 'تعديل الرسالة',
              onTap: () => Navigator.of(context).pop(
                const ChatMessageMenuResult(action: ChatMessageMenuAction.edit),
              ),
            ),
          _MenuTile(
            icon: Icons.checklist_rounded,
            label: 'تحديد رسائل متعددة',
            onTap: () => Navigator.of(context).pop(
              const ChatMessageMenuResult(action: ChatMessageMenuAction.select),
            ),
          ),
          Divider(height: 1, color: palette.outlineSubtle),
          _MenuTile(
            icon: Icons.delete_outline_rounded,
            label: 'حذف الرسالة',
            isDestructive: true,
            onTap: () => Navigator.of(context).pop(
              const ChatMessageMenuResult(action: ChatMessageMenuAction.delete),
            ),
          ),
          const SizedBox(height: ChatSpacing.xs),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final color = isDestructive ? palette.statusError : palette.textPrimary;
    return ListTile(
      dense: true,
      leading: Icon(icon, size: 20, color: color),
      title: Text(
        label,
        style: ChatTypography.body.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () {
        ChatHaptics.selection();
        onTap();
      },
    );
  }
}

/// Payload returned from [ChatAttachmentSheet] so the room can stage media or
/// send structured polls/locations/contacts immediately.
class ChatAttachmentSheetResult {
  const ChatAttachmentSheetResult({
    this.draftAttachments = const <ChatDraftAttachment>[],
    this.poll,
    this.location,
    this.contact,
  });

  final List<ChatDraftAttachment> draftAttachments;
  final ChatPoll? poll;
  final ChatLocationAttachment? location;
  final ChatContactAttachment? contact;
}

/// Telegram + Instagram Direct rich attachment studio sheet:
/// - Multi-select photo/video/video-note/document staging tray,
/// - Real interactive Poll Creator,
/// - Location & Contact cards.
class ChatAttachmentSheet extends StatefulWidget {
  const ChatAttachmentSheet({
    super.key,
    required this.mediaService,
  });

  final ChatMediaService mediaService;

  static Future<ChatAttachmentSheetResult?> show(
    BuildContext context, {
    required ChatMediaService mediaService,
  }) {
    return showChatModalSheet<ChatAttachmentSheetResult>(
      context,
      builder: (_) => ChatAttachmentSheet(mediaService: mediaService),
    );
  }

  @override
  State<ChatAttachmentSheet> createState() => _ChatAttachmentSheetState();
}

class _ChatAttachmentSheetState extends State<ChatAttachmentSheet> {
  final Set<int> _selectedGalleryIndices = <int>{};

  static const List<_GallerySample> _gallery = <_GallerySample>[
    _GallerySample(MediaAssetType.image, 501, 'لقطة استوديو 01', 1200, 1500),
    _GallerySample(MediaAssetType.image, 502, 'تصميم معماري 02', 1200, 1200),
    _GallerySample(MediaAssetType.video, 503, 'فيديو قصير 03', 1280, 720, duration: Duration(seconds: 22)),
    _GallerySample(MediaAssetType.image, 504, 'إضاءة مسائية 04', 1200, 1500),
    _GallerySample(MediaAssetType.image, 505, 'تباين أحادي 05', 1400, 1000),
    _GallerySample(MediaAssetType.videoNote, 506, 'فيديو دائري 07', 640, 640, duration: Duration(seconds: 15)),
  ];

  void _toggleSample(int index) {
    ChatHaptics.selection();
    final sample = _gallery[index];
    if (sample.type == MediaAssetType.videoNote) {
      final draft = widget.mediaService.createDraftMedia(
        type: MediaAssetType.videoNote,
        duration: sample.duration,
        width: sample.width,
        height: sample.height,
      );
      Navigator.of(context).pop(
        ChatAttachmentSheetResult(draftAttachments: <ChatDraftAttachment>[draft]),
      );
      return;
    }
    setState(() {
      if (_selectedGalleryIndices.contains(index)) {
        _selectedGalleryIndices.remove(index);
      } else {
        _selectedGalleryIndices.add(index);
      }
    });
  }

  void _confirmSelectedGallery() {
    final drafts = _selectedGalleryIndices.map((int idx) {
      final s = _gallery[idx];
      return widget.mediaService.createDraftMedia(
        type: s.type,
        duration: s.duration,
        width: s.width,
        height: s.height,
        caption: s.title,
      );
    }).toList(growable: false);
    Navigator.of(context).pop(
      ChatAttachmentSheetResult(draftAttachments: drafts),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ChatSpacing.md,
          0,
          ChatSpacing.md,
          ChatSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _SheetHandle(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'إرفاق وسائط وأدوات',
                  style: ChatTypography.screenTitle.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                if (_selectedGalleryIndices.isNotEmpty)
                  ChatActionButton(
                    label: 'إضافة (${_selectedGalleryIndices.length})',
                    height: 36,
                    onPressed: _confirmSelectedGallery,
                  ),
              ],
            ),
            const SizedBox(height: ChatSpacing.sm),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _gallery.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (BuildContext context, int index) {
                final sample = _gallery[index];
                final selected = _selectedGalleryIndices.contains(index);
                final preview = ChatMediaAttachment(
                  id: 'preview_$index',
                  type: sample.type,
                  width: sample.width,
                  height: sample.height,
                  duration: sample.duration,
                  proceduralSeed: sample.seed,
                );
                return GestureDetector(
                  onTap: () => _toggleSample(index),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(ChatRadii.control),
                      border: Border.all(
                        color: selected ? palette.actionPrimary : palette.outline,
                        width: selected ? 2.2 : 1.0,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        ChatMediaVisual(
                          attachment: preview,
                          fit: BoxFit.cover,
                          showDurationBadge: sample.duration > Duration.zero,
                          borderRadius: BorderRadius.circular(ChatRadii.control - 1),
                        ),
                        PositionedDirectional(
                          top: 6,
                          end: 6,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: selected
                                  ? palette.actionPrimary
                                  : Colors.black.alphaFactor(0.5),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.alphaFactor(0.8),
                                width: 1.4,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: selected
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: palette.onActionPrimary,
                                  )
                                : null,
                          ),
                        ),
                        PositionedDirectional(
                          bottom: 6,
                          start: 6,
                          end: 6,
                          child: Text(
                            sample.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ChatTypography.counter.copyWith(
                              color: Colors.white,
                              fontSize: 10.5,
                              shadows: const <Shadow>[
                                Shadow(color: Colors.black87, blurRadius: 4),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: ChatSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: _QuickToolCard(
                    icon: Icons.description_outlined,
                    label: 'ملف مستند',
                    onTap: () {
                      final doc = widget.mediaService.createDraftMedia(
                        type: MediaAssetType.document,
                        fileName: 'SetRise_Chat_Notes.pdf',
                        fileSizeBytes: 482000,
                      );
                      Navigator.of(context).pop(
                        ChatAttachmentSheetResult(
                          draftAttachments: <ChatDraftAttachment>[doc],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: ChatSpacing.xs),
                Expanded(
                  child: _QuickToolCard(
                    icon: Icons.bar_chart_rounded,
                    label: 'استطلاع رأي',
                    onTap: () async {
                      final poll = await _showPollCreatorDialog(context);
                      if (poll != null && context.mounted) {
                        Navigator.of(context).pop(
                          ChatAttachmentSheetResult(poll: poll),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: ChatSpacing.xs),
                Expanded(
                  child: _QuickToolCard(
                    icon: Icons.location_on_outlined,
                    label: 'موقع',
                    onTap: () {
                      Navigator.of(context).pop(
                        const ChatAttachmentSheetResult(
                          location: ChatLocationAttachment(
                            title: 'موقعي الحالي — الرياض',
                            address: 'العليا، الرياض',
                            latitude: 24.6992,
                            longitude: 46.6853,
                            liveMinutesRemaining: 30,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: ChatSpacing.xs),
                Expanded(
                  child: _QuickToolCard(
                    icon: Icons.person_outline_rounded,
                    label: 'جهة اتصال',
                    onTap: () {
                      Navigator.of(context).pop(
                        const ChatAttachmentSheetResult(
                          contact: ChatContactAttachment(
                            displayName: 'فريق دعم SetRise',
                            phoneNumber: '+966 11 510 2600',
                            handle: '@setrise.support',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<ChatPoll?> _showPollCreatorDialog(BuildContext context) async {
    final questionCtrl = TextEditingController();
    final opt1Ctrl = TextEditingController();
    final opt2Ctrl = TextEditingController();
    final opt3Ctrl = TextEditingController();
    final palette = ChatThemeData.of(context).palette;

    final result = await showDialog<ChatPoll>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: palette.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ChatRadii.sheet - 4),
            side: BorderSide(color: palette.outline),
          ),
          title: Text(
            'إنشاء استطلاع رأي',
            style: ChatTypography.sectionTitle.copyWith(
              color: palette.textPrimary,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: questionCtrl,
                  decoration: const InputDecoration(hintText: 'السؤال...'),
                ),
                const SizedBox(height: ChatSpacing.xs),
                TextField(
                  controller: opt1Ctrl,
                  decoration: const InputDecoration(hintText: 'الخيار الأول'),
                ),
                const SizedBox(height: ChatSpacing.xs),
                TextField(
                  controller: opt2Ctrl,
                  decoration: const InputDecoration(hintText: 'الخيار الثاني'),
                ),
                const SizedBox(height: ChatSpacing.xs),
                TextField(
                  controller: opt3Ctrl,
                  decoration: const InputDecoration(
                    hintText: 'الخيار الثالث (اختياري)',
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                final q = questionCtrl.text.trim();
                final opts = <String>[
                  opt1Ctrl.text.trim(),
                  opt2Ctrl.text.trim(),
                  opt3Ctrl.text.trim(),
                ].where((e) => e.isNotEmpty).toList();
                if (q.isEmpty || opts.length < 2) return;
                Navigator.of(dialogContext).pop(
                  ChatPoll(
                    id: 'poll_${DateTime.now().microsecondsSinceEpoch}',
                    question: q,
                    options: List<ChatPollOption>.generate(
                      opts.length,
                      (i) => ChatPollOption(
                        id: 'opt_${i + 1}',
                        label: opts[i],
                      ),
                    ),
                  ),
                );
              },
              child: const Text('إنشاء'),
            ),
          ],
        );
      },
    );
    questionCtrl.dispose();
    opt1Ctrl.dispose();
    opt2Ctrl.dispose();
    opt3Ctrl.dispose();
    return result;
  }
}

class _GallerySample {
  const _GallerySample(
    this.type,
    this.seed,
    this.title,
    this.width,
    this.height, {
    this.duration = Duration.zero,
  });

  final MediaAssetType type;
  final int seed;
  final String title;
  final double width;
  final double height;
  final Duration duration;
}

class _QuickToolCard extends StatelessWidget {
  const _QuickToolCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return InkWell(
      onTap: () {
        ChatHaptics.selection();
        onTap();
      },
      borderRadius: BorderRadius.circular(ChatRadii.control),
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: palette.surfaceSubtle,
          borderRadius: BorderRadius.circular(ChatRadii.control),
          border: Border.all(color: palette.outline),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 22, color: palette.textPrimary),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ChatTypography.counter.copyWith(
                color: palette.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick Emoji & Editorial Sticker sheet.
class ChatStickerEmojiSheet extends StatelessWidget {
  const ChatStickerEmojiSheet({
    super.key,
    required this.onSelectEmoji,
    required this.onSelectSticker,
  });

  final ValueChanged<String> onSelectEmoji;
  final ValueChanged<ChatStickerItem> onSelectSticker;

  static const List<String> emojis = <String>[
    '🤍', '🔥', '👏', '⚡', '😂', '🙌', '💯', '🚀',
    '✨', '🎯', '🎧', '🎬', '📸', '💬', '🤝', '👌',
    '😍', '🤔', '😎', '🥳', '🙏', '💡', '📌', '✅',
  ];

  static const List<ChatStickerItem> stickers = <ChatStickerItem>[
    ChatStickerItem(id: 'stk_1', label: 'إطلاق فوري', glyph: '✦', subtitle: 'SHIP · 120Hz'),
    ChatStickerItem(id: 'stk_2', label: 'عمل متقن', glyph: '◈', subtitle: 'PURE MONO'),
    ChatStickerItem(id: 'stk_3', label: 'متصل الآن', glyph: '◉', subtitle: 'LIVE READY'),
    ChatStickerItem(id: 'stk_4', label: 'فكرة ذهبية', glyph: '✺', subtitle: 'CREATIVE'),
  ];

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<String> onSelectEmoji,
    required ValueChanged<ChatStickerItem> onSelectSticker,
  }) {
    return showChatModalSheet<void>(
      context,
      builder: (_) => ChatStickerEmojiSheet(
        onSelectEmoji: onSelectEmoji,
        onSelectSticker: onSelectSticker,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 360,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _SheetHandle(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.md),
              child: Text(
                'ملصقات ورموز سريعة',
                style: ChatTypography.sectionTitle.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: ChatSpacing.sm),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.md),
                children: <Widget>[
                  SizedBox(
                    height: 152,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: stickers.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: ChatSpacing.xs),
                      itemBuilder: (BuildContext context, int index) {
                        final sticker = stickers[index];
                        return GestureDetector(
                          onTap: () {
                            ChatHaptics.light();
                            Navigator.of(context).pop();
                            onSelectSticker(sticker);
                          },
                          child: ChatStickerCard(sticker: sticker),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: ChatSpacing.md),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: emojis.map((String e) {
                      return InkWell(
                        onTap: () {
                          ChatHaptics.selection();
                          onSelectEmoji(e);
                        },
                        borderRadius: BorderRadius.circular(ChatRadii.control),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: palette.surfaceSubtle,
                            borderRadius: BorderRadius.circular(ChatRadii.control),
                          ),
                          alignment: Alignment.center,
                          child: Text(e, style: const TextStyle(fontSize: 22)),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: ChatSpacing.md),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Searchable multi-target Forward sheet for messages across DMs, Groups, and
/// Channels.
class ChatForwardSheet extends StatefulWidget {
  const ChatForwardSheet({
    super.key,
    required this.controller,
    required this.messages,
  });

  final ChatController controller;
  final List<ChatMessage> messages;

  static Future<int?> show(
    BuildContext context, {
    required ChatController controller,
    required List<ChatMessage> messages,
  }) {
    return showChatModalSheet<int>(
      context,
      builder: (_) => ChatForwardSheet(
        controller: controller,
        messages: messages,
      ),
    );
  }

  @override
  State<ChatForwardSheet> createState() => _ChatForwardSheetState();
}

class _ChatForwardSheetState extends State<ChatForwardSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _commentCtrl = TextEditingController();
  final Set<String> _selectedTargets = <String>{};
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final preview = ChatExportService.buildForwardPreviewSnippet(widget.messages);
    final items = widget.controller.allConversations.where((ChatConversation c) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return c.title.toLowerCase().contains(q) ||
          c.username.toLowerCase().contains(q);
    }).toList(growable: false);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _SheetHandle(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'إعادة توجيه (${widget.messages.length})',
                    style: ChatTypography.screenTitle.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ChatTypography.metadata.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: ChatSpacing.sm),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن محادثة أو مجموعة أو قناة...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: palette.textTertiary,
                      ),
                      filled: true,
                      fillColor: palette.surfaceSubtle,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ChatRadii.control),
                        borderSide: BorderSide(color: palette.outline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(ChatRadii.control),
                        borderSide: BorderSide(color: palette.outline),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: ChatSpacing.xs),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (BuildContext context, int index) {
                  final conv = items[index];
                  final selected = _selectedTargets.contains(conv.id);
                  return ListTile(
                    leading: ChatAvatar(
                      initials: conv.initials,
                      size: ChatMetrics.avatarSm,
                      imageUrl: conv.avatarUrl,
                      signatureColors: conv.avatarSignature,
                      isGroup: conv.isGroup,
                      isChannel: conv.isChannel,
                    ),
                    title: Text(
                      conv.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ChatTypography.bodyEmphasis.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      conv.isChannel
                          ? 'قناة'
                          : conv.isGroup
                              ? 'مجموعة'
                              : conv.normalizedHandle,
                      style: ChatTypography.metadata.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    trailing: Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: selected
                          ? palette.actionPrimary
                          : palette.textTertiary,
                    ),
                    onTap: () {
                      ChatHaptics.selection();
                      setState(() {
                        if (selected) {
                          _selectedTargets.remove(conv.id);
                        } else {
                          _selectedTargets.add(conv.id);
                        }
                      });
                    },
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(ChatSpacing.md),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(top: BorderSide(color: palette.outlineSubtle)),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _commentCtrl,
                      decoration: InputDecoration(
                        hintText: 'أضف تعليقاً (اختياري)...',
                        filled: true,
                        fillColor: palette.surfaceSubtle,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(ChatRadii.control),
                          borderSide: BorderSide(color: palette.outline),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(ChatRadii.control),
                          borderSide: BorderSide(color: palette.outline),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: ChatSpacing.xs),
                  ChatActionButton(
                    label: _selectedTargets.isEmpty
                        ? 'إرسال'
                        : 'إرسال (${_selectedTargets.length})',
                    icon: Icons.send_rounded,
                    onPressed: _selectedTargets.isEmpty
                        ? null
                        : () async {
                            final count = await widget.controller.forwardMessages(
                              messages: widget.messages,
                              targetConversationIds: _selectedTargets,
                              users: <String, ChatUser>{
                                for (final u in widget.controller.users) u.id: u,
                              },
                              senderComment: _commentCtrl.text,
                            );
                            if (context.mounted) {
                              Navigator.of(context).pop(count);
                            }
                          },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sheet for creating a New Direct Chat, New Group, or New Broadcast Channel.
class ChatCreateSheet extends StatefulWidget {
  const ChatCreateSheet({
    super.key,
    required this.controller,
    required this.onCreated,
  });

  final ChatController controller;
  final ValueChanged<ChatConversation> onCreated;

  static Future<void> show(
    BuildContext context, {
    required ChatController controller,
    required ValueChanged<ChatConversation> onCreated,
  }) {
    return showChatModalSheet<void>(
      context,
      builder: (_) => ChatCreateSheet(
        controller: controller,
        onCreated: onCreated,
      ),
    );
  }

  @override
  State<ChatCreateSheet> createState() => _ChatCreateSheetState();
}

class _ChatCreateSheetState extends State<ChatCreateSheet> {
  ConversationType _type = ConversationType.group;
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _bioCtrl = TextEditingController();
  final Set<String> _selectedMemberIds = <String>{};
  bool _submitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _usernameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    try {
      ChatHaptics.medium();
      final conv = await widget.controller.createConversation(
        type: _type,
        title: title,
        username: _usernameCtrl.text.trim(),
        bio: _bioCtrl.text.trim(),
        memberIds: _selectedMemberIds.toList(growable: false),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      widget.onCreated(conv);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final peers = widget.controller.users
        .where((ChatUser u) => u.id != widget.controller.currentUserId)
        .toList(growable: false);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.76,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _SheetHandle(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'إنشاء جديد',
                    style: ChatTypography.screenTitle.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: ChatSpacing.sm),
                  SegmentedButton<ConversationType>(
                    segments: const <ButtonSegment<ConversationType>>[
                      ButtonSegment<ConversationType>(
                        value: ConversationType.direct,
                        label: Text('محادثة'),
                        icon: Icon(Icons.person_outline_rounded, size: 18),
                      ),
                      ButtonSegment<ConversationType>(
                        value: ConversationType.group,
                        label: Text('مجموعة'),
                        icon: Icon(Icons.group_outlined, size: 18),
                      ),
                      ButtonSegment<ConversationType>(
                        value: ConversationType.channel,
                        label: Text('قناة'),
                        icon: Icon(Icons.campaign_outlined, size: 18),
                      ),
                    ],
                    selected: <ConversationType>{_type},
                    onSelectionChanged: (Set<ConversationType> value) {
                      ChatHaptics.selection();
                      setState(() => _type = value.first);
                    },
                  ),
                  const SizedBox(height: ChatSpacing.md),
                ],
              ),
            ),
            Expanded(
              child: _type == ConversationType.direct
                  ? ListView.separated(
                      itemCount: peers.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        indent: 68,
                        color: palette.outlineSubtle,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final user = peers[index];
                        return ListTile(
                          leading: ChatAvatar(
                            initials: user.initials,
                            size: ChatMetrics.avatarSm,
                            imageUrl: user.avatarUrl,
                            signatureColors: user.avatarSignature,
                            isOnline: user.isOnline,
                          ),
                          title: Text(
                            user.displayName,
                            style: ChatTypography.bodyEmphasis.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            user.normalizedHandle,
                            style: ChatTypography.metadata.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                          onTap: () async {
                            ChatHaptics.selection();
                            final conv = await widget.controller
                                .openOrCreateDirectChat(user.id);
                            if (conv != null && context.mounted) {
                              Navigator.of(context).pop();
                              widget.onCreated(conv);
                            }
                          },
                        );
                      },
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ChatSpacing.md,
                      ),
                      children: <Widget>[
                        TextField(
                          controller: _titleCtrl,
                          decoration: InputDecoration(
                            labelText: _type == ConversationType.group
                                ? 'اسم المجموعة'
                                : 'اسم القناة',
                            filled: true,
                            fillColor: palette.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(ChatRadii.control),
                            ),
                          ),
                        ),
                        const SizedBox(height: ChatSpacing.sm),
                        TextField(
                          controller: _usernameCtrl,
                          decoration: InputDecoration(
                            labelText: 'المعرّف العام (@username)',
                            filled: true,
                            fillColor: palette.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(ChatRadii.control),
                            ),
                          ),
                        ),
                        const SizedBox(height: ChatSpacing.sm),
                        TextField(
                          controller: _bioCtrl,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'الوصف',
                            filled: true,
                            fillColor: palette.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(ChatRadii.control),
                            ),
                          ),
                        ),
                        const SizedBox(height: ChatSpacing.md),
                        Text(
                          'إضافة أعضاء (${_selectedMemberIds.length})',
                          style: ChatTypography.sectionTitle.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: ChatSpacing.xs),
                        for (final user in peers)
                          CheckboxListTile(
                            value: _selectedMemberIds.contains(user.id),
                            onChanged: (bool? checked) {
                              ChatHaptics.selection();
                              setState(() {
                                if (checked == true) {
                                  _selectedMemberIds.add(user.id);
                                } else {
                                  _selectedMemberIds.remove(user.id);
                                }
                              });
                            },
                            secondary: ChatAvatar(
                              initials: user.initials,
                              size: 38,
                              signatureColors: user.avatarSignature,
                              isOnline: user.isOnline,
                            ),
                            title: Text(
                              user.displayName,
                              style: ChatTypography.body.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              user.normalizedHandle,
                              style: ChatTypography.metadata.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            if (_type != ConversationType.direct)
              Padding(
                padding: const EdgeInsets.all(ChatSpacing.md),
                child: ChatActionButton(
                  label: _type == ConversationType.group
                      ? 'إنشاء المجموعة'
                      : 'إنشاء القناة',
                  isLoading: _submitting,
                  expand: true,
                  onPressed: _submit,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Live appearance sheet allowing instant switching between Dark/Light themes,
/// Telegram vs Instagram Direct messaging ergonomics, and monochrome wallpapers.
class ChatAppearanceSheet extends StatelessWidget {
  const ChatAppearanceSheet({
    super.key,
    required this.controller,
  });

  final ChatController controller;

  static Future<void> show(
    BuildContext context, {
    required ChatController controller,
  }) {
    return showChatModalSheet<void>(
      context,
      builder: (_) => ListenableBuilder(
        listenable: controller,
        builder: (BuildContext ctx, _) => ChatThemeScope(
          theme: controller.chatTheme,
          child: ChatAppearanceSheet(controller: controller),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ChatThemeData.of(context);
    final palette = theme.palette;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ChatSpacing.md,
          0,
          ChatSpacing.md,
          ChatSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _SheetHandle(),
            Text(
              'مظهر ونمط الرسائل',
              style: ChatTypography.screenTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: ChatSpacing.md),
            Text(
              'أسلوب العرض',
              style: ChatTypography.metadata.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: ChatSpacing.xs),
            SegmentedButton<ChatLayoutStyle>(
              segments: const <ButtonSegment<ChatLayoutStyle>>[
                ButtonSegment<ChatLayoutStyle>(
                  value: ChatLayoutStyle.telegram,
                  label: Text('نمط تيليجرام'),
                  icon: Icon(Icons.forum_outlined, size: 18),
                ),
                ButtonSegment<ChatLayoutStyle>(
                  value: ChatLayoutStyle.instagramDirect,
                  label: Text('نمط إنستقرام'),
                  icon: Icon(Icons.chat_bubble_outline_rounded, size: 18),
                ),
              ],
              selected: <ChatLayoutStyle>{controller.layoutStyle},
              onSelectionChanged: (Set<ChatLayoutStyle> next) {
                ChatHaptics.selection();
                controller.setLayoutStyle(next.first);
              },
            ),
            const SizedBox(height: ChatSpacing.md),
            Text(
              'السمة اللونية الأحادية',
              style: ChatTypography.metadata.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: ChatSpacing.xs),
            SegmentedButton<ThemeMode>(
              segments: const <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text('داكن'),
                  icon: Icon(Icons.dark_mode_outlined, size: 18),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text('فاتح'),
                  icon: Icon(Icons.light_mode_outlined, size: 18),
                ),
              ],
              selected: <ThemeMode>{controller.themeMode},
              onSelectionChanged: (Set<ThemeMode> next) {
                ChatHaptics.selection();
                controller.setThemeMode(next.first);
              },
            ),
            const SizedBox(height: ChatSpacing.md),
            Text(
              'خلفية المحادثة',
              style: ChatTypography.metadata.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: ChatSpacing.xs),
            Wrap(
              spacing: ChatSpacing.xs,
              runSpacing: ChatSpacing.xs,
              children: ChatWallpaperStyle.values.map((ChatWallpaperStyle wp) {
                final active = controller.wallpaperStyle == wp;
                final label = switch (wp) {
                  ChatWallpaperStyle.pureCanvas => 'صافي',
                  ChatWallpaperStyle.graphiteMesh => 'غرافيت ناعم',
                  ChatWallpaperStyle.architecturalGrid => 'شبكة هندسية',
                  ChatWallpaperStyle.editorialPaper => 'ورق تحريري',
                };
                return ChoiceChip(
                  label: Text(label),
                  selected: active,
                  onSelected: (_) {
                    ChatHaptics.selection();
                    controller.setWallpaperStyle(wp);
                  },
                );
              }).toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sheet to edit or clear the current user's Instagram Direct quick Note.
class ChatNoteComposerSheet extends StatefulWidget {
  const ChatNoteComposerSheet({
    super.key,
    required this.controller,
  });

  final ChatController controller;

  static Future<void> show(
    BuildContext context, {
    required ChatController controller,
  }) {
    return showChatModalSheet<void>(
      context,
      builder: (_) => ChatNoteComposerSheet(controller: controller),
    );
  }

  @override
  State<ChatNoteComposerSheet> createState() => _ChatNoteComposerSheetState();
}

class _ChatNoteComposerSheetState extends State<ChatNoteComposerSheet> {
  late final TextEditingController _ctrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final mineNotes = widget.controller.notes
        .where((ChatNoteItem n) => n.isMine)
        .toList(growable: false);
    _ctrl = TextEditingController(
      text: mineNotes.isNotEmpty ? mineNotes.first.text : '',
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save({bool clear = false}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.controller.updateNote(clear ? '' : _ctrl.text);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            ChatSpacing.md,
            0,
            ChatSpacing.md,
            ChatSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const _SheetHandle(),
              Text(
                'ملاحظة سريعة',
                style: ChatTypography.screenTitle.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'تظهر أعلى المحادثات لمدة 24 ساعة بأسلوب Instagram Direct.',
                style: ChatTypography.metadata.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: ChatSpacing.sm),
              TextField(
                controller: _ctrl,
                maxLength: 60,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'شارك حالة قصيرة أو ما تعمل عليه الآن...',
                  filled: true,
                  fillColor: palette.surfaceSubtle,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ChatRadii.control),
                    borderSide: BorderSide(color: palette.outline),
                  ),
                ),
              ),
              const SizedBox(height: ChatSpacing.xs),
              Row(
                children: <Widget>[
                  Expanded(
                    child: ChatActionButton(
                      label: 'مسح الملاحظة',
                      variant: ChatActionButtonVariant.secondary,
                      onPressed: () => _save(clear: true),
                    ),
                  ),
                  const SizedBox(width: ChatSpacing.xs),
                  Expanded(
                    child: ChatActionButton(
                      label: 'نشر الملاحظة',
                      isLoading: _saving,
                      onPressed: () => _save(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
