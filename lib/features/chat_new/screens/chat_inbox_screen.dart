import 'package:flutter/material.dart';

import '../controllers/chat_controller.dart';
import '../models/chat_conversation.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import '../widgets/chat_compose_menu_sheet.dart';
import '../widgets/chat_inbox_row.dart';
import '../widgets/chat_interactive_controls.dart';
import '../widgets/chat_sheets.dart';

/// Primary SetRise Chat Inbox fusing Telegram's folder tabs & pinned threads
/// with Instagram Direct's horizontal Notes & Active Now rail.
class ChatInboxScreen extends StatefulWidget {
  const ChatInboxScreen({
    super.key,
    required this.controller,
    required this.onOpenConversation,
    this.embeddedInSplitPane = false,
  });

  final ChatController controller;
  final ValueChanged<ChatConversation> onOpenConversation;
  final bool embeddedInSplitPane;

  @override
  State<ChatInboxScreen> createState() => _ChatInboxScreenState();
}

class _ChatInboxScreenState extends State<ChatInboxScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _searchVisible = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    ChatHaptics.selection();
    setState(() {
      _searchVisible = !_searchVisible;
      if (!_searchVisible) {
        _searchController.clear();
        widget.controller.updateSearchQuery('');
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _searchFocus.requestFocus();
        });
      }
    });
  }

  Future<void> _handleNoteTap(String noteUserId, bool isMine, String? conversationId) async {
    if (isMine) {
      await ChatNoteComposerSheet.show(context, controller: widget.controller);
      return;
    }
    if (conversationId != null) {
      final conv = widget.controller.conversationById(conversationId);
      if (conv != null) {
        widget.onOpenConversation(conv);
        return;
      }
    }
    final conv = await widget.controller.openOrCreateDirectChat(noteUserId);
    if (conv != null && mounted) {
      widget.onOpenConversation(conv);
    }
  }

  Future<void> _handleNoteQuickReply(String peerName, String? conversationId, String noteUserId) async {
    final targetConv = conversationId != null
        ? widget.controller.conversationById(conversationId)
        : await widget.controller.openOrCreateDirectChat(noteUserId);
    if (targetConv == null || !mounted) return;

    final replyCtrl = TextEditingController();
    final palette = ChatThemeData.of(context).palette;
    final sentText = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: palette.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ChatRadii.sheet - 4),
            side: BorderSide(color: palette.outline),
          ),
          title: Text(
            'الرد على ملاحظة $peerName',
            style: ChatTypography.sectionTitle.copyWith(color: palette.textPrimary),
          ),
          content: TextField(
            controller: replyCtrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'اكتب رداً سريعاً...',
              filled: true,
              fillColor: palette.surfaceSubtle,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(ChatRadii.control),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(replyCtrl.text.trim()),
              child: const Text('إرسال'),
            ),
          ],
        );
      },
    );
    replyCtrl.dispose();
    if (sentText != null && sentText.isNotEmpty) {
      await widget.controller.quickSendText(
        conversationId: targetConv.id,
        text: sentText,
      );
      if (mounted) {
        widget.onOpenConversation(targetConv);
      }
    }
  }

  void _showRowOptions(ChatConversation conv) {
    final palette = ChatThemeData.of(context).palette;
    showChatModalSheet<void>(
      context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ChatSpacing.md,
                  ChatSpacing.md,
                  ChatSpacing.md,
                  ChatSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    ChatAvatar(
                      initials: conv.initials,
                      size: ChatMetrics.avatarSm,
                      signatureColors: conv.avatarSignature,
                      isGroup: conv.isGroup,
                      isChannel: conv.isChannel,
                    ),
                    const SizedBox(width: ChatSpacing.sm),
                    Expanded(
                      child: Text(
                        conv.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ChatTypography.sectionTitle.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: palette.outlineSubtle),
              ListTile(
                leading: Icon(
                  conv.isPinned
                      ? Icons.push_pin_outlined
                      : Icons.push_pin_rounded,
                  color: palette.textPrimary,
                ),
                title: Text(conv.isPinned ? 'إلغاء تثبيت المحادثة' : 'تثبيت في الأعلى'),
                onTap: () {
                  ChatHaptics.selection();
                  widget.controller.toggleConversationPinned(conv.id);
                  Navigator.of(sheetContext).pop();
                },
              ),
              ListTile(
                leading: Icon(
                  conv.isMuted
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  color: palette.textPrimary,
                ),
                title: Text(conv.isMuted ? 'إلغاء كتم الإشعارات' : 'كتم الإشعارات'),
                onTap: () {
                  ChatHaptics.selection();
                  widget.controller.toggleConversationMuted(conv.id);
                  Navigator.of(sheetContext).pop();
                },
              ),
              if (conv.unreadCount > 0)
                ListTile(
                  leading: Icon(
                    Icons.mark_chat_read_outlined,
                    color: palette.textPrimary,
                  ),
                  title: const Text('تحديد كمقروءة'),
                  onTap: () {
                    ChatHaptics.selection();
                    widget.controller.markConversationRead(conv.id);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ListTile(
                leading: Icon(
                  Icons.info_outline_rounded,
                  color: palette.textPrimary,
                ),
                title: const Text('فتح المحادثة'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  widget.onOpenConversation(conv);
                },
              ),
              const SizedBox(height: ChatSpacing.xs),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ChatThemeData.of(context);
    final palette = theme.palette;
    final reduced = ChatMotion.isReducedMotion(context);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? _) {
        final ctrl = widget.controller;
        final visible = ctrl.visibleConversations;
        final notes = ctrl.notes;
        final isSearching = ctrl.searchQuery.trim().isNotEmpty;

        return Scaffold(
          backgroundColor: palette.canvas,
          appBar: AppBar(
            backgroundColor: palette.canvas,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            titleSpacing: ChatSpacing.md,
            title: Row(
              children: <Widget>[
                Text(
                  'الرسائل',
                  style: ChatTypography.displayTitle.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(width: ChatSpacing.sm),
                _StyleSwitcherChip(
                  isTelegram: theme.isTelegramStyle,
                  onTap: () {
                    ChatHaptics.selection();
                    ChatAppearanceSheet.show(context, controller: ctrl);
                  },
                ),
              ],
            ),
            actions: <Widget>[
              ChatIconButton(
                icon: Icons.search_rounded,
                tooltip: 'بحث في المحادثات',
                isActive: _searchVisible || isSearching,
                onPressed: _toggleSearch,
              ),
              ChatIconButton(
                icon: theme.isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                tooltip: theme.isDark ? 'الوضع الفاتح' : 'الوضع الداكن',
                onPressed: () {
                  ChatHaptics.selection();
                  ctrl.toggleThemeMode();
                },
              ),
              ChatIconButton(
                icon: Icons.add_comment_outlined,
                tooltip: 'محادثة أو مجموعة أو قناة جديدة',
                onPressed: () {
                  ChatHaptics.selection();
                  ChatComposeMenuSheet.show(
                    context,
                    controller: ctrl,
                    onCreated: widget.onOpenConversation,
                  );
                },
              ),
              const SizedBox(width: ChatSpacing.xs),
            ],
          ),
          body: Column(
            children: <Widget>[
              AnimatedSize(
                duration: reduced ? Duration.zero : ChatMotion.fast,
                curve: ChatMotion.standardCurve,
                child: _searchVisible
                    ? _InboxSearchField(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        onChanged: ctrl.updateSearchQuery,
                        onClear: () {
                          _searchController.clear();
                          ctrl.updateSearchQuery('');
                        },
                      )
                    : const SizedBox.shrink(),
              ),
              if (!isSearching && notes.isNotEmpty)
                ChatNotesRail(
                  notes: notes,
                  onTapNote: (note) => _handleNoteTap(
                    note.userId,
                    note.isMine,
                    note.conversationId,
                  ),
                  onReplyToNote: (note) {
                    if (note.isMine) {
                      ChatNoteComposerSheet.show(context, controller: ctrl);
                    } else {
                      _handleNoteQuickReply(
                        note.displayName,
                        note.conversationId,
                        note.userId,
                      );
                    }
                  },
                ),
              if (!isSearching)
                ChatFolderBar(
                  selected: ctrl.selectedFolder,
                  unreadResolver: ctrl.unreadForFolder,
                  onSelected: ctrl.selectFolder,
                ),
              Expanded(
                child: _buildListArea(context, ctrl, visible, palette),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildListArea(
    BuildContext context,
    ChatController ctrl,
    List<ChatConversation> visible,
    ChatPalette palette,
  ) {
    if (ctrl.isBootstrapping && !ctrl.isInitialized) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    if (ctrl.bootstrapError != null && !ctrl.isInitialized) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(ChatSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.cloud_off_outlined, size: 36, color: palette.textTertiary),
              const SizedBox(height: ChatSpacing.sm),
              Text(
                ctrl.bootstrapError!,
                textAlign: TextAlign.center,
                style: ChatTypography.secondaryBody.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: ChatSpacing.md),
              ChatActionButton(
                label: 'إعادة المحاولة',
                onPressed: ctrl.bootstrap,
              ),
            ],
          ),
        ),
      );
    }

    if (visible.isEmpty) {
      final isSearching = ctrl.searchQuery.trim().isNotEmpty;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(ChatSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                isSearching
                    ? Icons.search_off_rounded
                    : Icons.forum_outlined,
                size: 38,
                color: palette.textTertiary,
              ),
              const SizedBox(height: ChatSpacing.sm),
              Text(
                isSearching
                    ? 'لا توجد نتائج مطابقة لـ "${ctrl.searchQuery}"'
                    : 'لا توجد محادثات في هذا التصنيف',
                textAlign: TextAlign.center,
                style: ChatTypography.sectionTitle.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isSearching
                    ? 'جرّب البحث باسم مختلف أو جزء من نص الرسالة.'
                    : 'ابدأ محادثة جديدة أو أنشئ مجموعة أو قناة الآن.',
                textAlign: TextAlign.center,
                style: ChatTypography.secondaryBody.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              if (!isSearching) ...<Widget>[
                const SizedBox(height: ChatSpacing.md),
                ChatActionButton(
                  label: 'إنشاء محادثة جديدة',
                  icon: Icons.add_rounded,
                  onPressed: () {
                    ChatComposeMenuSheet.show(
                      context,
                      controller: ctrl,
                      onCreated: widget.onOpenConversation,
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: palette.actionPrimary,
      backgroundColor: palette.surfaceRaised,
      onRefresh: ctrl.bootstrap,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: visible.length,
        itemBuilder: (BuildContext context, int index) {
          final conv = visible[index];
          return ChatInboxRow(
            key: ValueKey<String>(conv.id),
            conversation: conv,
            currentUserId: ctrl.currentUserId,
            isSelected: widget.embeddedInSplitPane &&
                ctrl.activeConversationId == conv.id,
            onTap: () => widget.onOpenConversation(conv),
            onLongPress: () => _showRowOptions(conv),
          );
        },
      ),
    );
  }
}

class _StyleSwitcherChip extends StatelessWidget {
  const _StyleSwitcherChip({
    required this.isTelegram,
    required this.onTap,
  });

  final bool isTelegram;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Semantics(
      button: true,
      label: 'تبديل نمط العرض والمظهر',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ChatRadii.pill),
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: palette.surfaceSubtle,
            borderRadius: BorderRadius.circular(ChatRadii.pill),
            border: Border.all(color: palette.outline),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                isTelegram
                    ? Icons.forum_outlined
                    : Icons.chat_bubble_outline_rounded,
                size: 13,
                color: palette.textPrimary,
              ),
              const SizedBox(width: 5),
              Text(
                isTelegram ? 'تيليجرام' : 'إنستقرام',
                style: ChatTypography.counter.copyWith(
                  color: palette.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InboxSearchField extends StatelessWidget {
  const _InboxSearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ChatSpacing.md,
        0,
        ChatSpacing.md,
        ChatSpacing.xs,
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        style: ChatTypography.body.copyWith(color: palette.textPrimary),
        decoration: InputDecoration(
          isDense: true,
          hintText: 'ابحث بالاسم أو @المعرّف أو نص الرسالة...',
          hintStyle: ChatTypography.secondaryBody.copyWith(
            color: palette.textTertiary,
          ),
          filled: true,
          fillColor: palette.surfaceSubtle,
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: palette.textTertiary,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? ChatIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'مسح البحث',
                  size: 40,
                  iconSize: 18,
                  iconColor: palette.textSecondary,
                  onPressed: onClear,
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(ChatRadii.control),
            borderSide: BorderSide(color: palette.outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(ChatRadii.control),
            borderSide: BorderSide(color: palette.outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(ChatRadii.control),
            borderSide: BorderSide(color: palette.textPrimary),
          ),
        ),
      ),
    );
  }
}
