import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/chat_composer_controller.dart';
import '../controllers/chat_controller.dart';
import '../controllers/chat_conversation_controller.dart';
import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../models/chat_media.dart';
import '../models/chat_message.dart';
import '../services/chat_export_service.dart';
import '../services/chat_media_service.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import '../widgets/chat_composer_bar.dart';
import '../widgets/chat_interactive_controls.dart';
import '../widgets/chat_lightbox_modal.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/chat_pinned_banner.dart';
import '../widgets/chat_sheets.dart';
import 'chat_details_screen.dart';

/// Complete connected chat room screen supporting 1-on-1 Direct Messages,
/// collaborative Groups, and Broadcast Channels with Telegram + Instagram
/// Direct ergonomics.
class ChatConversationScreen extends StatefulWidget {
  const ChatConversationScreen({
    super.key,
    required this.controller,
    required this.conversationId,
    this.showBackButton = true,
    this.onBackPressed,
  });

  final ChatController controller;
  final String conversationId;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  late ChatConversationController _threadController;
  late ChatComposerController _composerController;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  bool _isSearchOpen = false;
  bool _showScrollToBottom = false;
  int _pinnedBannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _bindConversation(widget.conversationId);
    _scrollController.addListener(_onScrollChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.setActiveConversation(widget.conversationId);
      }
    });
  }

  @override
  void didUpdateWidget(ChatConversationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.conversationId != widget.conversationId) {
      widget.controller.saveDraft(
        oldWidget.conversationId,
        _composerController.text,
      );
      _composerController.dispose();
      _searchController.clear();
      setState(() {
        _isSearchOpen = false;
        _showScrollToBottom = false;
        _pinnedBannerIndex = 0;
      });
      _bindConversation(widget.conversationId);
      widget.controller.setActiveConversation(widget.conversationId);
    }
  }

  void _bindConversation(String conversationId) {
    _threadController = widget.controller.controllerFor(conversationId);
    final conv = widget.controller.conversationById(conversationId);
    _composerController = ChatComposerController(
      mediaService: widget.controller.mediaService,
      initialDraft: conv?.draftText ?? '',
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_threadController.messages.isEmpty && !_threadController.isLoading) {
        _threadController.loadMessages();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScrollChanged);
    _scrollController.dispose();
    _searchController.dispose();
    _composerController.dispose();
    widget.controller.mediaService.pauseAll();
    super.dispose();
  }

  void _onScrollChanged() {
    if (!_scrollController.hasClients) return;
    // Because the list is reversed, offset == 0 is the newest bottom message.
    final away = _scrollController.offset > 260;
    if (away != _showScrollToBottom && mounted) {
      setState(() => _showScrollToBottom = away);
    }
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    if (animated && !ChatMotion.isReducedMotion(context)) {
      _scrollController.animateTo(
        0.0,
        duration: ChatMotion.standard,
        curve: ChatMotion.standardCurve,
      );
    } else {
      _scrollController.jumpTo(0.0);
    }
  }

  void _jumpToMessage(String messageId) {
    final messages = _threadController.messages;
    final idx = messages.indexWhere((m) => m.id == messageId);
    if (idx < 0) return;
    _threadController.highlightMessage(messageId);

    // Approximate scroll offset for reversed lazy list (newest at bottom).
    if (_scrollController.hasClients && messages.length > 1) {
      final reversedIdx = messages.length - 1 - idx;
      final maxExtent = _scrollController.position.maxScrollExtent;
      final fraction = reversedIdx / (messages.length - 1);
      final target = (maxExtent * fraction).clamp(0.0, maxExtent);
      if (ChatMotion.isReducedMotion(context)) {
        _scrollController.jumpTo(target);
      } else {
        _scrollController.animateTo(
          target,
          duration: ChatMotion.standard,
          curve: ChatMotion.standardCurve,
        );
      }
    }

    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (mounted && _threadController.highlightedMessageId == messageId) {
        _threadController.highlightMessage(null);
      }
    });
  }

  Future<void> _handleSend() async {
    final conv = widget.controller.conversationById(widget.conversationId);
    if (conv == null) return;

    final editing = _composerController.editingMessage;
    if (editing != null) {
      final ok = await _threadController.editMessage(
        editing.id,
        _composerController.text,
      );
      if (ok && mounted) {
        _composerController.resetAfterSend();
        widget.controller.saveDraft(widget.conversationId, '');
      }
      return;
    }

    final text = _composerController.text;
    final staged = _composerController.stagedAttachments;
    final reply = _composerController.replyTarget;
    if (text.trim().isEmpty && staged.isEmpty) return;

    _composerController.setSubmitting(true);
    try {
      final attachments = staged
          .map((ChatDraftAttachment d) => d.toMediaAttachment())
          .toList(growable: false);
      await _threadController.sendPayload(
        text: text,
        attachments: attachments,
        replyTo: reply,
      );
      if (!mounted) return;
      _composerController.resetAfterSend();
      widget.controller.saveDraft(widget.conversationId, '');
      _scrollToBottom();
    } finally {
      if (mounted) {
        _composerController.setSubmitting(false);
      }
    }
  }

  Future<void> _handleMessageLongPress(ChatMessage message, bool isMine) async {
    final result = await ChatMessageContextMenu.show(
      context,
      message: message,
      isMine: isMine,
      currentUserId: widget.controller.currentUserId,
    );
    if (!mounted || result == null) return;

    if (result.selectedEmoji != null) {
      await _threadController.toggleReaction(message.id, result.selectedEmoji!);
      return;
    }

    switch (result.action) {
      case ChatMessageMenuAction.reply:
        final senderName = widget.controller.resolveSenderName(message.senderId);
        _composerController.setReplyTarget(
          ChatReplyPreview(
            messageId: message.id,
            senderId: message.senderId,
            senderName: senderName,
            snippet: ChatMessage.snippetFor(
              kind: message.kind,
              text: message.text,
              attachments: message.attachments,
              poll: message.poll,
              location: message.location,
              contact: message.contact,
              sticker: message.sticker,
            ),
            kind: message.kind,
          ),
        );
      case ChatMessageMenuAction.copy:
        final senderName = widget.controller.resolveSenderName(message.senderId);
        final formatted = ChatExportService.formatMessageForCopy(
          message,
          senderName: senderName,
        );
        await Clipboard.setData(ClipboardData(text: formatted));
        if (!mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('تم نسخ الرسالة إلى الحافظة')),
        );
      case ChatMessageMenuAction.forward:
        await ChatForwardSheet.show(
          context,
          controller: widget.controller,
          messages: <ChatMessage>[message],
        );
      case ChatMessageMenuAction.pin:
        await _threadController.togglePin(message.id);
      case ChatMessageMenuAction.star:
        await _threadController.toggleStar(message.id);
      case ChatMessageMenuAction.edit:
        _composerController.beginEdit(message);
      case ChatMessageMenuAction.select:
        _threadController.enterSelectionMode(message.id);
      case ChatMessageMenuAction.delete:
        final removed = await _threadController.deleteMessages(<String>{message.id});
        if (!mounted || removed.isEmpty) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: const Text('تم حذف الرسالة'),
            action: SnackBarAction(
              label: 'تراجع',
              onPressed: () {
                _threadController.restoreDeletedMessages(removed);
              },
            ),
          ),
        );
      case null:
        break;
    }
  }

  Future<void> _handleDeleteSelected() async {
    final ids = _threadController.selectedMessageIds;
    if (ids.isEmpty) return;
    final removed = await _threadController.deleteMessages(ids);
    if (!mounted || removed.isEmpty) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text('تم حذف ${removed.length} رسالة'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            _threadController.restoreDeletedMessages(removed);
          },
        ),
      ),
    );
  }

  Future<void> _handleForwardSelected() async {
    final selected = _threadController.selectedMessages;
    if (selected.isEmpty) return;
    final count = await ChatForwardSheet.show(
      context,
      controller: widget.controller,
      messages: selected,
    );
    if (!mounted) return;
    if (count != null && count > 0) {
      _threadController.exitSelectionMode();
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text('تمت إعادة توجيه الرسائل إلى $count محادثات')),
      );
    }
  }

  void _openDetails(ChatConversation conversation) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChatThemeScope(
          theme: widget.controller.chatTheme,
          child: ChatDetailsScreen(
            controller: widget.controller,
            threadController: _threadController,
            conversation: conversation,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        widget.controller,
        _threadController,
      ]),
      builder: (BuildContext context, Widget? _) {
        final theme = ChatThemeData.of(context);
        final palette = theme.palette;
        final reduced = ChatMotion.isReducedMotion(context);
        final conversation =
            widget.controller.conversationById(widget.conversationId);

        if (conversation == null) {
          return Scaffold(
            backgroundColor: palette.canvas,
            body: Center(
              child: Text(
                'المحادثة غير متوفرة',
                style: ChatTypography.body.copyWith(color: palette.textSecondary),
              ),
            ),
          );
        }

        final messages = _threadController.messages;
        final pinned = _threadController.pinnedMessages;
        final safePinIdx = pinned.isEmpty
            ? 0
            : _pinnedBannerIndex.clamp(0, pinned.length - 1);

        return Scaffold(
          backgroundColor: palette.canvas,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(ChatMetrics.headerHeight + 2),
            child: _buildTopBar(context, conversation, theme),
          ),
          body: Column(
            children: <Widget>[
              // In-conversation search strip.
              AnimatedSize(
                duration: reduced ? Duration.zero : ChatMotion.fast,
                curve: ChatMotion.standardCurve,
                child: _isSearchOpen
                    ? _buildInChatSearchBar(context, palette)
                    : const SizedBox.shrink(),
              ),
              // Telegram-style pinned message banner.
              if (pinned.isNotEmpty)
                ChatPinnedMessageBanner(
                  pinnedMessages: pinned,
                  activeIndex: safePinIdx,
                  onJumpToMessage: (ChatMessage msg) {
                    _jumpToMessage(msg.id);
                    if (pinned.length > 1) {
                      setState(() {
                        _pinnedBannerIndex =
                            (safePinIdx + 1) % pinned.length;
                      });
                    }
                  },
                  onUnpinCurrent: (ChatMessage msg) {
                    _threadController.togglePin(msg.id);
                  },
                ),
              // Message timeline over restrained monochrome wallpaper.
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    CustomPaint(
                      painter: ChatWallpaperPainter(
                        palette: palette,
                        style: theme.wallpaperStyle,
                      ),
                      child: _buildTimelineBody(context, conversation, messages, palette),
                    ),
                    PositionedDirectional(
                      bottom: ChatSpacing.sm,
                      end: ChatSpacing.md,
                      child: ChatUnreadScrollFab(
                        visible: _showScrollToBottom,
                        unreadCount: conversation.unreadCount,
                        onPressed: _scrollToBottom,
                      ),
                    ),
                  ],
                ),
              ),
              // Bottom bar: Broadcast channel subscriber bar OR full composer.
              if (conversation.isChannel && !conversation.canPostInChannel)
                _ChannelSubscriberBar(
                  conversation: conversation,
                  onToggleMute: () {
                    ChatHaptics.selection();
                    widget.controller.toggleConversationMuted(conversation.id);
                  },
                  onQuickReact: (String emoji) {
                    if (messages.isEmpty) return;
                    ChatHaptics.light();
                    _threadController.toggleReaction(messages.last.id, emoji);
                  },
                  onShareChannel: () {
                    if (messages.isEmpty) return;
                    ChatForwardSheet.show(
                      context,
                      controller: widget.controller,
                      messages: <ChatMessage>[messages.last],
                    );
                  },
                )
              else
                ChatComposerBar(
                  controller: _composerController,
                  isChannelBroadcast: conversation.isChannel,
                  onSend: _handleSend,
                  onSaveDraft: (String draft) =>
                      widget.controller.saveDraft(widget.conversationId, draft),
                  onOpenAttachmentSheet: () async {
                    final result = await ChatAttachmentSheet.show(
                      context,
                      mediaService: widget.controller.mediaService,
                    );
                    if (!mounted || result == null) return;
                    if (result.draftAttachments.isNotEmpty) {
                      _composerController.stageAttachments(
                        result.draftAttachments,
                      );
                    }
                    if (result.poll != null) {
                      await _threadController.sendPayload(
                        text: '',
                        poll: result.poll,
                      );
                      _scrollToBottom();
                    }
                    if (result.location != null) {
                      await _threadController.sendPayload(
                        text: '',
                        location: result.location,
                      );
                      _scrollToBottom();
                    }
                    if (result.contact != null) {
                      await _threadController.sendPayload(
                        text: '',
                        contact: result.contact,
                      );
                      _scrollToBottom();
                    }
                  },
                  onOpenStickerEmojiSheet: () {
                    ChatStickerEmojiSheet.show(
                      context,
                      onSelectEmoji: (String emoji) {
                        final next = '${_composerController.text}$emoji';
                        _composerController.updateText(next);
                      },
                      onSelectSticker: (ChatStickerItem sticker) async {
                        await _threadController.sendPayload(
                          text: '',
                          sticker: sticker,
                          replyTo: _composerController.replyTarget,
                        );
                        _composerController.clearContext();
                        _scrollToBottom();
                      },
                    );
                  },
                  onQuickPhotoCapture: () {
                    final quickPhoto =
                        widget.controller.mediaService.createDraftMedia(
                      type: MediaAssetType.image,
                      caption: 'لقطة سريعة',
                    );
                    _composerController.stageAttachment(quickPhoto);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    ChatConversation conversation,
    ChatThemeData theme,
  ) {
    final palette = theme.palette;
    if (_threadController.isSelectionMode) {
      return Container(
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(bottom: BorderSide(color: palette.outlineSubtle)),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: ChatMetrics.headerHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.xs),
              child: Row(
                children: <Widget>[
                  ChatIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'إلغاء التحديد',
                    onPressed: _threadController.exitSelectionMode,
                  ),
                  const SizedBox(width: ChatSpacing.xs),
                  Text(
                    '${_threadController.selectedCount} محددة',
                    style: ChatTypography.screenTitle.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  ChatIconButton(
                    icon: Icons.forward_rounded,
                    tooltip: 'إعادة توجيه المحدد',
                    onPressed: _threadController.selectedCount > 0
                        ? _handleForwardSelected
                        : null,
                  ),
                  ChatIconButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'حذف المحدد',
                    iconColor: palette.statusError,
                    onPressed: _threadController.selectedCount > 0
                        ? _handleDeleteSelected
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(bottom: BorderSide(color: palette.outlineSubtle)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: ChatMetrics.headerHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.xs),
            child: Row(
              children: <Widget>[
                if (widget.showBackButton)
                  ChatIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'رجوع للمحادثات',
                    onPressed: widget.onBackPressed ??
                        () => Navigator.of(context).maybePop(),
                  ),
                const SizedBox(width: 2),
                Expanded(
                  child: InkWell(
                    onTap: () => _openDetails(conversation),
                    borderRadius: BorderRadius.circular(ChatRadii.control),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: <Widget>[
                          ChatAvatar(
                            initials: conversation.initials,
                            size: ChatMetrics.avatarSm,
                            imageUrl: conversation.avatarUrl,
                            signatureColors: conversation.avatarSignature,
                            isOnline:
                                conversation.isDirect && conversation.onlineCount > 0,
                            isGroup: conversation.isGroup,
                            isChannel: conversation.isChannel,
                          ),
                          const SizedBox(width: ChatSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Row(
                                  children: <Widget>[
                                    Flexible(
                                      child: Text(
                                        conversation.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: ChatTypography.sectionTitle
                                            .copyWith(color: palette.textPrimary),
                                      ),
                                    ),
                                    if (conversation.isVerified) ...<Widget>[
                                      const SizedBox(width: 4),
                                      ChatVerifiedBadge(
                                        size: 14,
                                        color: palette.textPrimary,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                _buildHeaderSubtitle(context, conversation, palette),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ChatIconButton(
                  icon: Icons.search_rounded,
                  tooltip: 'بحث داخل المحادثة',
                  isActive: _isSearchOpen,
                  iconColor: _isSearchOpen
                      ? palette.textPrimary
                      : palette.textSecondary,
                  onPressed: () {
                    ChatHaptics.selection();
                    setState(() {
                      _isSearchOpen = !_isSearchOpen;
                      if (!_isSearchOpen) {
                        _searchController.clear();
                        _threadController.clearSearch();
                      }
                    });
                  },
                ),
                if (!conversation.isChannel) ...<Widget>[
                  ChatIconButton(
                    icon: Icons.call_outlined,
                    tooltip: 'مكالمة صوتية',
                    iconColor: palette.textSecondary,
                    onPressed: () {
                      ChatHaptics.light();
                      widget.controller.recordOutgoingCall(
                        conversationId: conversation.id,
                        mediaKind: ChatCallMediaKind.voice,
                      );
                      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                        SnackBar(
                          content: Text('بدء مكالمة صوتية مع ${conversation.title}'),
                        ),
                      );
                    },
                  ),
                  if (conversation.isDirect)
                    ChatIconButton(
                      icon: Icons.videocam_outlined,
                      tooltip: 'مكالمة فيديو',
                      iconColor: palette.textSecondary,
                      onPressed: () {
                        ChatHaptics.light();
                        widget.controller.recordOutgoingCall(
                          conversationId: conversation.id,
                          mediaKind: ChatCallMediaKind.video,
                        );
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                          SnackBar(
                            content: Text('بدء مكالمة فيديو مع ${conversation.title}'),
                          ),
                        );
                      },
                    ),
                ],
                ChatIconButton(
                  icon: Icons.info_outline_rounded,
                  tooltip: 'معلومات المحادثة',
                  iconColor: palette.textSecondary,
                  onPressed: () => _openDetails(conversation),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSubtitle(
    BuildContext context,
    ChatConversation conversation,
    ChatPalette palette,
  ) {
    if (conversation.hasActiveRecording) {
      return const ChatTypingIndicator(
        label: 'يسجل صوتياً...',
        isRecording: true,
      );
    }
    if (conversation.hasActiveTyping) {
      return const ChatTypingIndicator(label: 'يكتب الآن...');
    }
    if (conversation.isDirect) {
      final peer = widget.controller.peerUserFor(conversation);
      final isOnline = peer?.isOnline ?? conversation.onlineCount > 0;
      return Text(
        isOnline ? 'متصل الآن' : 'آخر ظهور مؤخراً',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ChatTypography.metadata.copyWith(
          color: isOnline ? palette.statusOnline : palette.textSecondary,
        ),
      );
    }
    if (conversation.isChannel) {
      return Text(
        '${ChatMediaService.formatCompactCount(conversation.subscriberCount)} مشترك',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ChatTypography.metadata.copyWith(color: palette.textSecondary),
      );
    }
    return Text(
      '${conversation.memberIds.length} أعضاء · ${conversation.onlineCount} متصل',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: ChatTypography.metadata.copyWith(color: palette.textSecondary),
    );
  }

  Widget _buildInChatSearchBar(BuildContext context, ChatPalette palette) {
    final results = _threadController.searchResults;
    final activeIdx = _threadController.activeSearchResultIndex;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ChatSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceSubtle,
        border: Border(bottom: BorderSide(color: palette.outlineSubtle)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: _threadController.updateSearchQuery,
              style: ChatTypography.secondaryBody.copyWith(
                color: palette.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'ابحث في هذه المحادثة...',
                hintStyle: ChatTypography.secondaryBody.copyWith(
                  color: palette.textTertiary,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: palette.textTertiary,
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 36),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          if (_threadController.searchQuery.trim().isNotEmpty) ...<Widget>[
            Text(
              results.isEmpty ? '0/0' : '${activeIdx + 1}/${results.length}',
              style: ChatTypography.counter.copyWith(
                color: palette.textSecondary,
              ),
            ),
            ChatIconButton(
              icon: Icons.keyboard_arrow_up_rounded,
              tooltip: 'النتيجة السابقة',
              size: 38,
              iconSize: 20,
              onPressed: results.isEmpty
                  ? null
                  : () {
                      final id = _threadController.stepSearchResult(-1);
                      if (id != null) _jumpToMessage(id);
                    },
            ),
            ChatIconButton(
              icon: Icons.keyboard_arrow_down_rounded,
              tooltip: 'النتيجة التالية',
              size: 38,
              iconSize: 20,
              onPressed: results.isEmpty
                  ? null
                  : () {
                      final id = _threadController.stepSearchResult(1);
                      if (id != null) _jumpToMessage(id);
                    },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimelineBody(
    BuildContext context,
    ChatConversation conversation,
    List<ChatMessage> messages,
    ChatPalette palette,
  ) {
    if (_threadController.isLoading && messages.isEmpty) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    if (_threadController.errorMessage != null && messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(ChatSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.cloud_off_outlined,
                size: 34,
                color: palette.textTertiary,
              ),
              const SizedBox(height: ChatSpacing.sm),
              Text(
                _threadController.errorMessage!,
                textAlign: TextAlign.center,
                style: ChatTypography.secondaryBody.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: ChatSpacing.md),
              ChatActionButton(
                label: 'إعادة المحاولة',
                onPressed: _threadController.loadMessages,
              ),
            ],
          ),
        ),
      );
    }

    if (messages.isEmpty) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: ChatSpacing.lg,
            vertical: ChatSpacing.md,
          ),
          decoration: BoxDecoration(
            color: palette.surface.alphaFactor(0.92),
            borderRadius: BorderRadius.circular(ChatRadii.bubble),
            border: Border.all(color: palette.outline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                conversation.isChannel
                    ? Icons.campaign_outlined
                    : Icons.waving_hand_outlined,
                size: 28,
                color: palette.textPrimary,
              ),
              const SizedBox(height: ChatSpacing.xs),
              Text(
                conversation.isChannel
                    ? 'ابدأ أول منشور في هذه القناة'
                    : 'لا توجد رسائل بعد — ابدأ المحادثة',
                style: ChatTypography.sectionTitle.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'أرسل نصاً أو صوراً أو فيديو أو رسالة صوتية.',
                style: ChatTypography.metadata.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Reversed lazy list keeps the newest message anchored cleanly at bottom.
    final itemCount = messages.length + 1; // +1 for quiet encryption/context header
    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(
        horizontal: ChatSpacing.xs,
        vertical: ChatSpacing.sm,
      ),
      itemCount: itemCount,
      itemBuilder: (BuildContext context, int reversedIndex) {
        if (reversedIndex == messages.length) {
          return _ConversationIntroChip(conversation: conversation);
        }

        final index = messages.length - 1 - reversedIndex;
        final message = messages[index];
        final olderMessage = index > 0 ? messages[index - 1] : null;
        final newerMessage =
            index < messages.length - 1 ? messages[index + 1] : null;

        final showDateHeader = olderMessage == null ||
            !_isSameDay(olderMessage.createdAt, message.createdAt);
        final sameAsOlder = olderMessage != null &&
            olderMessage.senderId == message.senderId &&
            !showDateHeader &&
            message.createdAt.difference(olderMessage.createdAt).inMinutes < 5;
        final sameAsNewer = newerMessage != null &&
            newerMessage.senderId == message.senderId &&
            _isSameDay(newerMessage.createdAt, message.createdAt) &&
            newerMessage.createdAt.difference(message.createdAt).inMinutes < 5;

        final isMine = message.senderId == widget.controller.currentUserId;
        final sender = widget.controller.userById(message.senderId);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showDateHeader)
              _DateDividerChip(
                label: ChatMediaService.formatDateSeparator(message.createdAt),
              ),
            ChatMessageBubble(
              key: ValueKey<String>(message.id),
              message: message,
              conversation: conversation,
              currentUserId: widget.controller.currentUserId,
              isMine: isMine,
              mediaService: widget.controller.mediaService,
              isSelectionMode: _threadController.isSelectionMode,
              isSelected: _threadController.selectedMessageIds.contains(message.id),
              isHighlighted: _threadController.highlightedMessageId == message.id,
              sender: sender,
              showSenderHeader: !sameAsOlder,
              showTail: !sameAsNewer,
              onReplySwipe: () {
                _composerController.setReplyTarget(
                  ChatReplyPreview(
                    messageId: message.id,
                    senderId: message.senderId,
                    senderName: widget.controller.resolveSenderName(message.senderId),
                    snippet: ChatMessage.snippetFor(
                      kind: message.kind,
                      text: message.text,
                      attachments: message.attachments,
                      poll: message.poll,
                      location: message.location,
                      contact: message.contact,
                      sticker: message.sticker,
                    ),
                    kind: message.kind,
                  ),
                );
              },
              onDoubleTapReact: () {
                _threadController.toggleReaction(message.id, '❤️');
              },
              onLongPressMenu: () => _handleMessageLongPress(message, isMine),
              onToggleSelection: () {
                ChatHaptics.selection();
                _threadController.toggleMessageSelection(message.id);
              },
              onToggleReaction: (String emoji) {
                _threadController.toggleReaction(message.id, emoji);
              },
              onVotePoll: (String optId) {
                _threadController.votePoll(message.id, optId);
              },
              onRetry: () {
                ChatHaptics.light();
                _threadController.retryMessage(message.id);
              },
              onTapReplyPreview: _jumpToMessage,
              onOpenMediaLightbox: (
                List<ChatMediaAttachment> atts,
                int initialIdx,
              ) {
                ChatMediaLightboxModal.show(
                  context,
                  messageId: message.id,
                  attachments: atts,
                  initialIndex: initialIdx,
                  onForward: () {
                    ChatForwardSheet.show(
                      context,
                      controller: widget.controller,
                      messages: <ChatMessage>[message],
                    );
                  },
                );
              },
              onTapSender: () => _openDetails(conversation),
            ),
          ],
        );
      },
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _DateDividerChip extends StatelessWidget {
  const _DateDividerChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ChatSpacing.sm),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: palette.surface.alphaFactor(0.92),
            borderRadius: BorderRadius.circular(ChatRadii.pill),
            border: Border.all(color: palette.outlineSubtle),
          ),
          child: Text(
            label,
            style: ChatTypography.counter.copyWith(
              color: palette.textSecondary,
              fontSize: 11.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _ConversationIntroChip extends StatelessWidget {
  const _ConversationIntroChip({required this.conversation});

  final ChatConversation conversation;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ChatSpacing.xl,
        vertical: ChatSpacing.md,
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: ChatSpacing.md,
            vertical: ChatSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: palette.surface.alphaFactor(0.9),
            borderRadius: BorderRadius.circular(ChatRadii.control),
            border: Border.all(color: palette.outlineSubtle),
          ),
          child: Text(
            conversation.isChannel
                ? 'قناة ${conversation.title} · الإشعارات والمنشورات محفوظة في سجل المحادثة.'
                : 'المحادثة متصلة عبر طبقة SetRise المحلية — اسحب أي رسالة للرد السريع أو اضغط مرتين للتفاعل.',
            textAlign: TextAlign.center,
            style: ChatTypography.metadata.copyWith(
              color: palette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChannelSubscriberBar extends StatelessWidget {
  const _ChannelSubscriberBar({
    required this.conversation,
    required this.onToggleMute,
    required this.onQuickReact,
    required this.onShareChannel,
  });

  final ChatConversation conversation;
  final VoidCallback onToggleMute;
  final ValueChanged<String> onQuickReact;
  final VoidCallback onShareChannel;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.outlineSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ChatSpacing.md,
            vertical: ChatSpacing.xs,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: ChatActionButton(
                  label: conversation.isMuted ? 'إلغاء كتم القناة' : 'كتم القناة',
                  icon: conversation.isMuted
                      ? Icons.notifications_off_outlined
                      : Icons.notifications_active_outlined,
                  variant: ChatActionButtonVariant.secondary,
                  onPressed: onToggleMute,
                ),
              ),
              const SizedBox(width: ChatSpacing.xs),
              for (final emoji in const <String>['🔥', '🤍', '👏'])
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: InkWell(
                    onTap: () => onQuickReact(emoji),
                    borderRadius: BorderRadius.circular(ChatRadii.pill),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.surfaceSubtle,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.outline),
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              ChatIconButton(
                icon: Icons.forward_rounded,
                tooltip: 'مشاركة آخر منشور',
                onPressed: onShareChannel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
