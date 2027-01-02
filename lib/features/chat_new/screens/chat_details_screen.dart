import 'package:flutter/material.dart';

import '../controllers/chat_controller.dart';
import '../controllers/chat_conversation_controller.dart';
import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../models/chat_media.dart';
import '../models/chat_user.dart';
import '../services/chat_media_service.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import '../widgets/chat_interactive_controls.dart';
import '../widgets/chat_lightbox_modal.dart';
import '../widgets/chat_media_widgets.dart';
import '../widgets/chat_sheets.dart';
import 'chat_community_admin_screen.dart';

/// Detailed profile, group, or broadcast channel screen displaying identity,
/// notification/pin controls, shared media gallery, files, and members.
class ChatDetailsScreen extends StatefulWidget {
  const ChatDetailsScreen({
    super.key,
    required this.controller,
    required this.threadController,
    required this.conversation,
  });

  final ChatController controller;
  final ChatConversationController threadController;
  final ChatConversation conversation;

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ChatThemeData.of(context);
    final palette = theme.palette;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        widget.controller,
        widget.threadController,
      ]),
      builder: (BuildContext context, Widget? _) {
        final conv = widget.controller.conversationById(widget.conversation.id) ??
            widget.conversation;
        final mediaItems = widget.threadController.sharedMediaAttachments;
        final fileItems = widget.threadController.sharedFiles;
        final members = widget.controller.membersFor(conv);

        return Scaffold(
          backgroundColor: palette.canvas,
          appBar: AppBar(
            backgroundColor: palette.canvas,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: ChatIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'رجوع',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            title: Text(
              conv.isChannel
                  ? 'معلومات القناة'
                  : conv.isGroup
                      ? 'معلومات المجموعة'
                      : 'ملف المحادثة',
              style: ChatTypography.screenTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              labelColor: palette.textPrimary,
              unselectedLabelColor: palette.textSecondary,
              indicatorColor: palette.actionPrimary,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: palette.outlineSubtle,
              tabs: <Widget>[
                Tab(text: 'الوسائط (${mediaItems.length})'),
                Tab(text: 'الملفات (${fileItems.length})'),
                Tab(text: 'الأعضاء (${members.length})'),
              ],
            ),
          ),
          body: Column(
            children: <Widget>[
              _buildProfileHeader(context, conv, members, palette),
              Divider(height: 1, color: palette.outlineSubtle),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: <Widget>[
                    _buildMediaTab(context, conv, mediaItems, palette),
                    _buildFilesTab(context, fileItems, palette),
                    _buildMembersTab(context, conv, members, palette),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    ChatConversation conv,
    List<ChatUser> members,
    ChatPalette palette,
  ) {
    final statsLabel = conv.isChannel
        ? '${ChatMediaService.formatCompactCount(conv.subscriberCount)} مشترك · ${ChatMediaService.formatCompactCount(conv.onlineCount)} نشط'
        : conv.isGroup
            ? '${members.length} أعضاء · ${conv.onlineCount} متصل'
            : (conv.onlineCount > 0 ? 'متصل الآن' : 'آخر ظهور قريباً');

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ChatSpacing.md,
        ChatSpacing.sm,
        ChatSpacing.md,
        ChatSpacing.md,
      ),
      child: Column(
        children: <Widget>[
          ChatAvatar(
            initials: conv.initials,
            size: ChatMetrics.avatarXl,
            imageUrl: conv.avatarUrl,
            signatureColors: conv.avatarSignature,
            isOnline: conv.isDirect && conv.onlineCount > 0,
            isGroup: conv.isGroup,
            isChannel: conv.isChannel,
          ),
          const SizedBox(height: ChatSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Flexible(
                child: Text(
                  conv.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ChatTypography.screenTitle.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
              if (conv.isVerified) ...<Widget>[
                const SizedBox(width: 6),
                ChatVerifiedBadge(size: 18, color: palette.textPrimary),
              ],
            ],
          ),
          if (conv.normalizedHandle.isNotEmpty) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              conv.normalizedHandle,
              style: ChatTypography.username.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            statsLabel,
            style: ChatTypography.metadata.copyWith(
              color: conv.isDirect && conv.onlineCount > 0
                  ? palette.statusOnline
                  : palette.textTertiary,
            ),
          ),
          if (conv.bio.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: ChatSpacing.xs),
            Text(
              conv.bio,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: ChatTypography.secondaryBody.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: ChatSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              _HeaderActionItem(
                icon: conv.isMuted
                    ? Icons.notifications_off_rounded
                    : Icons.notifications_none_rounded,
                label: conv.isMuted ? 'إلغاء الكتم' : 'كتم',
                onTap: () {
                  ChatHaptics.selection();
                  widget.controller.toggleConversationMuted(conv.id);
                },
              ),
              _HeaderActionItem(
                icon: conv.isPinned
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
                label: conv.isPinned ? 'مثبت' : 'تثبيت',
                onTap: () {
                  ChatHaptics.selection();
                  widget.controller.toggleConversationPinned(conv.id);
                },
              ),
              if (conv.isGroup || conv.isChannel)
                _HeaderActionItem(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'الإدارة',
                  onTap: () {
                    ChatHaptics.selection();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChatThemeScope(
                          theme: widget.controller.chatTheme,
                          child: ChatCommunityAdminScreen(
                            controller: widget.controller,
                            conversationId: conv.id,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              _HeaderActionItem(
                icon: Icons.palette_outlined,
                label: 'المظهر',
                onTap: () {
                  ChatHaptics.selection();
                  ChatAppearanceSheet.show(
                    context,
                    controller: widget.controller,
                  );
                },
              ),
              _HeaderActionItem(
                icon: Icons.call_outlined,
                label: 'اتصال',
                onTap: () {
                  ChatHaptics.light();
                  widget.controller.recordOutgoingCall(
                    conversationId: conv.id,
                    mediaKind: ChatCallMediaKind.voice,
                  );
                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                    SnackBar(
                      content: Text('بدء مكالمة صوتية مع ${conv.title}'),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMediaTab(
    BuildContext context,
    ChatConversation conv,
    List<ChatMediaAttachment> items,
    ChatPalette palette,
  ) {
    if (items.isEmpty) {
      return _EmptyTabNotice(
        icon: Icons.photo_library_outlined,
        title: 'لا توجد صور أو فيديوهات بعد',
        subtitle: 'الوسائط المرسلة في هذه المحادثة ستظهر هنا.',
        palette: palette,
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(ChatSpacing.sm),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemBuilder: (BuildContext context, int index) {
        final att = items[index];
        return GestureDetector(
          onTap: () {
            ChatHaptics.selection();
            ChatMediaLightboxModal.show(
              context,
              messageId: 'details_${conv.id}',
              attachments: items,
              initialIndex: index,
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ChatRadii.control - 2),
              border: Border.all(color: palette.outlineSubtle),
            ),
            child: ChatMediaVisual(
              attachment: att,
              fit: BoxFit.cover,
              showDurationBadge: att.duration > Duration.zero,
              borderRadius: BorderRadius.circular(ChatRadii.control - 2),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilesTab(
    BuildContext context,
    List<ChatMediaAttachment> files,
    ChatPalette palette,
  ) {
    if (files.isEmpty) {
      return _EmptyTabNotice(
        icon: Icons.folder_open_rounded,
        title: 'لا توجد ملفات مشتركة',
        subtitle: 'المستندات والملفات المرفقة ستُعرض هنا.',
        palette: palette,
      );
    }
    return ListView.separated(
      itemCount: files.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        indent: 72,
        color: palette.outlineSubtle,
      ),
      itemBuilder: (BuildContext context, int index) {
        final file = files[index];
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ChatSpacing.md,
            vertical: ChatSpacing.sm,
          ),
          child: ChatFileAttachmentCard(
            attachment: file,
            isMine: false,
            onTap: () {
              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                SnackBar(
                  content: Text('فتح الملف: ${file.fileName ?? "ملف"}'),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMembersTab(
    BuildContext context,
    ChatConversation conv,
    List<ChatUser> members,
    ChatPalette palette,
  ) {
    return ListView.separated(
      itemCount: members.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        indent: 68,
        color: palette.outlineSubtle,
      ),
      itemBuilder: (BuildContext context, int index) {
        final member = members[index];
        final isAdmin = conv.adminIds.contains(member.id);
        return ListTile(
          leading: ChatAvatar(
            initials: member.initials,
            size: ChatMetrics.avatarSm,
            imageUrl: member.avatarUrl,
            signatureColors: member.avatarSignature,
            isOnline: member.isOnline,
          ),
          title: Row(
            children: <Widget>[
              Flexible(
                child: Text(
                  member.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ChatTypography.bodyEmphasis.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
              if (member.isVerified) ...<Widget>[
                const SizedBox(width: 4),
                ChatVerifiedBadge(size: 14, color: palette.textPrimary),
              ],
            ],
          ),
          subtitle: Text(
            member.isOnline ? 'متصل الآن' : member.normalizedHandle,
            style: ChatTypography.metadata.copyWith(
              color: member.isOnline
                  ? palette.statusOnline
                  : palette.textSecondary,
            ),
          ),
          trailing: isAdmin
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceRaised,
                    borderRadius: BorderRadius.circular(ChatRadii.badge),
                    border: Border.all(color: palette.outline),
                  ),
                  child: Text(
                    'مشرف',
                    style: ChatTypography.counter.copyWith(
                      color: palette.textPrimary,
                      fontSize: 11,
                    ),
                  ),
                )
              : null,
          onTap: member.id == widget.controller.currentUserId
              ? null
              : () async {
                  ChatHaptics.selection();
                  final dm = await widget.controller
                      .openOrCreateDirectChat(member.id);
                  if (dm != null && context.mounted) {
                    Navigator.of(context).pop();
                    widget.controller.setActiveConversation(dm.id);
                  }
                },
        );
      },
    );
  }
}

class _HeaderActionItem extends StatelessWidget {
  const _HeaderActionItem({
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
      onTap: onTap,
      borderRadius: BorderRadius.circular(ChatRadii.control),
      child: SizedBox(
        width: 72,
        height: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: palette.surfaceSubtle,
                shape: BoxShape.circle,
                border: Border.all(color: palette.outline),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 20, color: palette.textPrimary),
            ),
            const SizedBox(height: 5),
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

class _EmptyTabNotice extends StatelessWidget {
  const _EmptyTabNotice({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.palette,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final ChatPalette palette;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(ChatSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 36, color: palette.textTertiary),
            const SizedBox(height: ChatSpacing.sm),
            Text(
              title,
              style: ChatTypography.sectionTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: ChatTypography.secondaryBody.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
