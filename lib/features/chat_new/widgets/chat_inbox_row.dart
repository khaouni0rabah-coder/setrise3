import 'package:flutter/material.dart';

import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../models/chat_message.dart';
import '../services/chat_media_service.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import 'chat_interactive_controls.dart';

/// Instagram Direct-inspired horizontal Notes & Active Now rail shown above the
/// chat inbox. Keeps creator identity legible with restrained monochrome rings.
class ChatNotesRail extends StatelessWidget {
  const ChatNotesRail({
    super.key,
    required this.notes,
    required this.onTapNote,
    required this.onReplyToNote,
  });

  final List<ChatNoteItem> notes;
  final ValueChanged<ChatNoteItem> onTapNote;
  final ValueChanged<ChatNoteItem> onReplyToNote;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    final palette = ChatThemeData.of(context).palette;

    return Container(
      height: 136,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.outlineSubtle)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: ChatSpacing.md,
          vertical: ChatSpacing.xs,
        ),
        itemCount: notes.length,
        separatorBuilder: (_, __) => const SizedBox(width: ChatSpacing.sm),
        itemBuilder: (BuildContext context, int index) {
          final note = notes[index];
          return _NoteBubbleItem(
            note: note,
            onTap: () => onTapNote(note),
            onLongPress: () {
              ChatHaptics.selection();
              onReplyToNote(note);
            },
          );
        },
      ),
    );
  }
}

class _NoteBubbleItem extends StatelessWidget {
  const _NoteBubbleItem({
    required this.note,
    required this.onTap,
    required this.onLongPress,
  });

  final ChatNoteItem note;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Semantics(
      button: true,
      label: '${note.displayName}: ${note.text}',
      child: GestureDetector(
        onTap: () {
          ChatHaptics.selection();
          onTap();
        },
        onLongPress: onLongPress,
        child: SizedBox(
          width: 78,
          child: Column(
            children: <Widget>[
              // Compact thought bubble anchored above the avatar.
              Container(
                constraints: const BoxConstraints(maxWidth: 78, maxHeight: 36),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.surfaceRaised,
                  borderRadius: BorderRadius.circular(ChatRadii.control),
                  border: Border.all(color: palette.outline),
                ),
                alignment: Alignment.center,
                child: Text(
                  note.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: ChatTypography.counter.copyWith(
                    color: palette.textPrimary,
                    fontSize: 10,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              ChatAvatar(
                initials: (note.displayName.length <= 2 ? note.displayName : note.displayName.substring(0, 2)),
                size: 48,
                imageUrl: note.avatarUrl,
                signatureColors: note.avatarSignature,
                isOnline: note.isOnline,
                showStoryRing: !note.isMine,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      note.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ChatTypography.metadata.copyWith(
                        color: palette.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                  if (note.isVerified) ...<Widget>[
                    const SizedBox(width: 2),
                    ChatVerifiedBadge(size: 11, color: palette.textSecondary),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Telegram-inspired folder filter tabs (`الكل`, `الخاص`, `المجموعات`,
/// `القنوات`, `غير المقروءة`) with smooth active underline and unread counts.
class ChatFolderBar extends StatelessWidget {
  const ChatFolderBar({
    super.key,
    required this.selected,
    required this.unreadResolver,
    required this.onSelected,
  });

  final ChatFolderFilter selected;
  final int Function(ChatFolderFilter folder) unreadResolver;
  final ValueChanged<ChatFolderFilter> onSelected;

  static const List<(ChatFolderFilter, String)> _folders =
      <(ChatFolderFilter, String)>[
    (ChatFolderFilter.all, 'الكل'),
    (ChatFolderFilter.personal, 'الخاص'),
    (ChatFolderFilter.groups, 'المجموعات'),
    (ChatFolderFilter.channels, 'القنوات'),
    (ChatFolderFilter.unread, 'غير المقروءة'),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: palette.canvas,
        border: Border(bottom: BorderSide(color: palette.outlineSubtle)),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.sm),
        itemCount: _folders.length,
        separatorBuilder: (_, __) => const SizedBox(width: 4),
        itemBuilder: (BuildContext context, int index) {
          final (folder, label) = _folders[index];
          final isSelected = folder == selected;
          final unread = unreadResolver(folder);

          return Semantics(
            button: true,
            selected: isSelected,
            label: unread > 0 ? '$label، $unread غير مقروءة' : label,
            child: InkWell(
              onTap: () {
                if (isSelected) return;
                ChatHaptics.selection();
                onSelected(folder);
              },
              borderRadius: BorderRadius.circular(ChatRadii.chip),
              child: AnimatedContainer(
                duration: reduced ? Duration.zero : ChatMotion.micro,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected
                          ? palette.actionPrimary
                          : Colors.transparent,
                      width: 2.2,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      label,
                      style: ChatTypography.button.copyWith(
                        fontSize: 13.5,
                        color: isSelected
                            ? palette.textPrimary
                            : palette.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    if (unread > 0) ...<Widget>[
                      const SizedBox(width: 6),
                      Container(
                        constraints: const BoxConstraints(minWidth: 18),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? palette.unreadBadgeBg
                              : palette.surfaceRaised,
                          borderRadius: BorderRadius.circular(ChatRadii.pill),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          unread > 99 ? '99+' : '$unread',
                          style: ChatTypography.counter.copyWith(
                            fontSize: 10.5,
                            color: isSelected
                                ? palette.unreadBadgeFg
                                : palette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Open-canvas SetRise inbox row (no card wrapper, subtle hairline divider).
///
/// Supports Telegram/Instagram Direct cues: pinned & muted badges, verified
/// mark, live typing/recording indicator, draft prefix, media snippet icon,
/// unread counter, and long-press quick options.
class ChatInboxRow extends StatelessWidget {
  const ChatInboxRow({
    super.key,
    required this.conversation,
    required this.currentUserId,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  final ChatConversation conversation;
  final String currentUserId;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final last = conversation.lastMessage;
    final isDirect = conversation.isDirect;
    final peerOnline = isDirect && conversation.onlineCount > 0;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${conversation.title}، ${_semanticSubtitle(last)}',
      child: Material(
        color: isSelected ? palette.selectedOverlay : Colors.transparent,
        child: InkWell(
          onTap: () {
            ChatHaptics.selection();
            onTap();
          },
          onLongPress: () {
            ChatHaptics.medium();
            onLongPress();
          },
          hoverColor: palette.pressedOverlay,
          highlightColor: palette.pressedOverlay,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: ChatMetrics.conversationRowMinHeight,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: ChatSpacing.md,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: palette.outlineSubtle, width: 0.8),
              ),
            ),
            child: Row(
              children: <Widget>[
                ChatAvatar(
                  initials: conversation.initials,
                  size: ChatMetrics.avatarMd,
                  imageUrl: conversation.avatarUrl,
                  signatureColors: conversation.avatarSignature,
                  isOnline: peerOnline,
                  isGroup: conversation.isGroup,
                  isChannel: conversation.isChannel,
                ),
                const SizedBox(width: ChatSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          if (conversation.isChannel) ...<Widget>[
                            Icon(
                              Icons.campaign_outlined,
                              size: 15,
                              color: palette.textSecondary,
                            ),
                            const SizedBox(width: 4),
                          ] else if (conversation.isGroup) ...<Widget>[
                            Icon(
                              Icons.group_outlined,
                              size: 15,
                              color: palette.textSecondary,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Flexible(
                            child: Text(
                              conversation.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ChatTypography.bodyEmphasis.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          if (conversation.isVerified) ...<Widget>[
                            const SizedBox(width: 4),
                            ChatVerifiedBadge(
                              size: 14,
                              color: palette.textPrimary,
                            ),
                          ],
                          if (conversation.isMuted) ...<Widget>[
                            const SizedBox(width: 5),
                            Icon(
                              Icons.notifications_off_outlined,
                              size: 13,
                              color: palette.textTertiary,
                            ),
                          ],
                          const Spacer(),
                          if (last != null)
                            Text(
                              ChatMediaService.formatConversationTimestamp(
                                last.createdAt,
                              ),
                              style: ChatTypography.counter.copyWith(
                                color: conversation.unreadCount > 0
                                    ? palette.textPrimary
                                    : palette.textTertiary,
                                fontSize: 11.5,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: <Widget>[
                          Expanded(child: _buildSubtitle(context, last)),
                          const SizedBox(width: ChatSpacing.xs),
                          if (conversation.mentionCount > 0) ...<Widget>[
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: palette.actionPrimary,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '@',
                                style: ChatTypography.counter.copyWith(
                                  color: palette.onActionPrimary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          if (conversation.unreadCount > 0)
                            ChatUnreadBadge(
                              count: conversation.unreadCount,
                              isMuted: conversation.isMuted,
                            )
                          else if (conversation.isPinned)
                            Icon(
                              Icons.push_pin_outlined,
                              size: 15,
                              color: palette.textTertiary,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context, ChatMessage? last) {
    final palette = ChatThemeData.of(context).palette;

    if (conversation.hasActiveRecording) {
      return ChatTypingIndicator(
        label: 'يسجل رسالة صوتية الآن...',
        isRecording: true,
      );
    }
    if (conversation.hasActiveTyping) {
      return const ChatTypingIndicator(
        label: 'يكتب الآن...',
      );
    }
    if (conversation.draftText.trim().isNotEmpty) {
      return Text(
        'مسودة: ${conversation.draftText.trim()}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ChatTypography.secondaryBody.copyWith(
          color: palette.statusError,
        ),
      );
    }
    if (last == null) {
      return Text(
        conversation.isChannel
            ? 'قناة جديدة — لا توجد منشورات بعد'
            : conversation.isGroup
                ? 'مجموعة جديدة — ابدأ المحادثة'
                : 'ابدأ المحادثة الآن',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ChatTypography.secondaryBody.copyWith(
          color: palette.textTertiary,
        ),
      );
    }

    final isOutgoing = last.senderId == currentUserId;
    final snippet = ChatMessage.snippetFor(
      kind: last.kind,
      text: last.text,
      attachments: last.attachments,
      poll: last.poll,
      location: last.location,
      contact: last.contact,
      sticker: last.sticker,
      isDeleted: last.isDeleted,
    );

    final IconData? cueIcon = switch (last.kind) {
      MessageKind.image => Icons.photo_outlined,
      MessageKind.video => Icons.play_circle_outline_rounded,
      MessageKind.videoNote => Icons.videocam_outlined,
      MessageKind.voice => Icons.mic_none_rounded,
      MessageKind.file => Icons.attach_file_rounded,
      MessageKind.poll => Icons.bar_chart_rounded,
      MessageKind.location => Icons.location_on_outlined,
      MessageKind.contact => Icons.person_outline_rounded,
      MessageKind.sticker => Icons.auto_awesome_outlined,
      MessageKind.text || MessageKind.system => null,
    };

    return Row(
      children: <Widget>[
        if (isOutgoing && !conversation.isChannel) ...<Widget>[
          Icon(
            last.status.isFailed
                ? Icons.error_outline_rounded
                : Icons.done_all_rounded,
            size: 15,
            color: last.status.isFailed
                ? palette.statusError
                : palette.textSecondary,
          ),
          const SizedBox(width: 4),
        ],
        if (cueIcon != null) ...<Widget>[
          Icon(cueIcon, size: 15, color: palette.textSecondary),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: Text(
            snippet,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ChatTypography.secondaryBody.copyWith(
              color: conversation.unreadCount > 0
                  ? palette.textPrimary.alphaFactor(0.9)
                  : palette.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  String _semanticSubtitle(ChatMessage? last) {
    if (last == null) return 'محادثة فارغة';
    return ChatMessage.snippetFor(
      kind: last.kind,
      text: last.text,
      attachments: last.attachments,
      poll: last.poll,
      location: last.location,
      contact: last.contact,
      sticker: last.sticker,
      isDeleted: last.isDeleted,
    );
  }
}
