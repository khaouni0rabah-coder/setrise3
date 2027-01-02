import 'package:flutter/material.dart';

import '../controllers/chat_community_controller.dart';
import '../controllers/chat_controller.dart';
import '../models/chat_community.dart';
import '../models/chat_conversation.dart';
import '../models/chat_user.dart';
import '../services/chat_media_service.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import '../widgets/chat_community_widgets.dart';
import '../widgets/chat_interactive_controls.dart';
import '../widgets/chat_sheets.dart';

/// Group/channel details + administration, Telegram-style.
///
/// One screen for both kinds because the management surface is the same:
/// identity, invite link, members with roles, admins with granular
/// rights, visibility, slow mode (groups), mute/pin, and leave/delete
/// with confirmation and undo. What differs is vocabulary (members vs
/// subscribers) and the channel's linked discussion group.
///
/// Every control performs a real local mutation through
/// [ChatCommunityController]; nothing here is decorative. Counts and
/// links are local/mock until a backend exists, and the screen says so
/// where that matters.
class ChatCommunityAdminScreen extends StatefulWidget {
  const ChatCommunityAdminScreen({
    super.key,
    required this.controller,
    required this.conversationId,
    this.onOpenConversation,
  });

  final ChatController controller;
  final String conversationId;

  /// Opens another conversation (linked discussion group, member DM).
  /// Optional so the screen also works standalone in tests/previews;
  /// when absent those rows explain instead of silently doing nothing.
  final ValueChanged<ChatConversation>? onOpenConversation;

  @override
  State<ChatCommunityAdminScreen> createState() =>
      _ChatCommunityAdminScreenState();
}

class _ChatCommunityAdminScreenState extends State<ChatCommunityAdminScreen> {
  late final ChatCommunityController _community = ChatCommunityController(
    widget.controller,
  );

  ChatController get _chat => widget.controller;
  String get _me => _chat.currentUserId;

  void _showResult(CommunityResult result, {String? successMessage}) {
    if (!mounted) return;
    final message = result.isOk ? successMessage : result.error;
    if (message == null) return;
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return ListenableBuilder(
      listenable: _chat,
      builder: (BuildContext context, Widget? _) {
        final conv = _chat.conversationById(widget.conversationId);
        if (conv == null) {
          return Scaffold(
            backgroundColor: palette.canvas,
            appBar: AppBar(
              backgroundColor: palette.canvas,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              leading: ChatIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'رجوع',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              title: Text(
                'إدارة المجتمع',
                style: ChatTypography.screenTitle.copyWith(
                  color: palette.textPrimary,
                ),
              ),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(ChatSpacing.xl),
                child: Text(
                  'هذا المجتمع لم يعد موجودًا محليًا.',
                  textAlign: TextAlign.center,
                  style: ChatTypography.secondaryBody.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }
        return _buildScaffold(context, conv, palette);
      },
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    ChatConversation conv,
    ChatPalette palette,
  ) {
    final members = _chat.membersFor(conv);
    final isAdmin = conv.isAdmin(_me);
    final canEditInfo = conv.hasRight(_me, AdminRight.editInfo);
    final discussion = conv.linkedDiscussionId == null
        ? null
        : _chat.conversationById(conv.linkedDiscussionId);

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
          conv.isChannel ? 'إدارة القناة' : 'إدارة المجموعة',
          style: ChatTypography.screenTitle.copyWith(
            color: palette.textPrimary,
          ),
        ),
        actions: <Widget>[
          if (canEditInfo)
            ChatIconButton(
              icon: Icons.edit_outlined,
              tooltip: 'تعديل الاسم والوصف',
              onPressed: () => _editInfo(conv),
            ),
          const SizedBox(width: ChatSpacing.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          ChatSpacing.md,
          ChatSpacing.sm,
          ChatSpacing.md,
          ChatSpacing.xxl,
        ),
        children: <Widget>[
          _buildHeader(conv, palette),
          const CommunitySectionHeader('رابط الدعوة'),
          CommunityInviteLinkRow(
            link: conv.inviteLink,
            onRegenerate: canEditInfo
                ? () async {
                    final result = await _community.regenerateInviteCode(conv);
                    _showResult(
                      result,
                      successMessage: 'أُلغي الرابط القديم ووُلّد رابط جديد.',
                    );
                  }
                : null,
          ),
          if (conv.isChannel) ...<Widget>[
            const CommunitySectionHeader(
              'مجموعة النقاش',
              subtitle: 'تعليقات المشتركين على منشورات القناة.',
            ),
            if (discussion != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ChatAvatar(
                  initials: discussion.initials,
                  size: ChatMetrics.avatarSm,
                  signatureColors: discussion.avatarSignature,
                  isGroup: true,
                ),
                title: Text(
                  discussion.title,
                  style: ChatTypography.body.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                subtitle: Text(
                  discussion.audienceLabel,
                  style: ChatTypography.metadata.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_left_rounded,
                  color: palette.textTertiary,
                ),
                onTap: () => _openConversation(discussion),
              )
            else
              Text(
                'لا توجد مجموعة نقاش مرتبطة بهذه القناة.',
                style: ChatTypography.secondaryBody.copyWith(
                  color: palette.textSecondary,
                ),
              ),
          ],
          CommunitySectionHeader(
            conv.isChannel
                ? 'المشتركون (${members.length})'
                : 'الأعضاء (${members.length})',
            subtitle: isAdmin
                ? 'اضغط على عضو لإدارته أو مراسلته.'
                : 'المشرفون يظهرون بشارة دورهم.',
          ),
          if (conv.hasRight(_me, AdminRight.addMembers))
            Padding(
              padding: const EdgeInsets.only(bottom: ChatSpacing.sm),
              child: ChatActionButton(
                label: conv.isChannel ? 'إضافة مشتركين' : 'إضافة أعضاء',
                icon: Icons.person_add_outlined,
                expand: true,
                onPressed: () => _addMembers(conv),
              ),
            ),
          for (final member in members)
            _MemberRow(
              user: member,
              conv: conv,
              isMe: member.id == _me,
              palette: palette,
              onTap: () => _memberActions(conv, member),
            ),
          if (isAdmin) ...<Widget>[
            const CommunitySectionHeader(
              'المشرفون والصلاحيات',
              subtitle: 'المالك له كل الصلاحيات. عدّل صلاحيات كل مشرف على حدة.',
            ),
            for (final adminId in conv.adminIds)
              if (_chat.userById(adminId) != null)
                _AdminRightsTile(
                  user: _chat.userById(adminId)!,
                  conv: conv,
                  canManage: conv.hasRight(_me, AdminRight.manageAdmins),
                  onToggleRight: (right, granted) async {
                    final result = await _community.setAdminRight(
                      conv,
                      adminId,
                      right,
                      granted: granted,
                    );
                    _showResult(result);
                  },
                ),
          ],
          const CommunitySectionHeader('الإعدادات'),
          SwitchListTile(
            value: conv.isMuted,
            onChanged: (_) {
              ChatHaptics.selection();
              _chat.toggleConversationMuted(conv.id);
            },
            title: Text(
              'كتم الإشعارات',
              style: ChatTypography.body.copyWith(color: palette.textPrimary),
            ),
            secondary: Icon(
              Icons.notifications_off_outlined,
              color: palette.textPrimary,
            ),
            contentPadding: EdgeInsets.zero,
          ),
          SwitchListTile(
            value: conv.isPinned,
            onChanged: (_) {
              ChatHaptics.selection();
              _chat.toggleConversationPinned(conv.id);
            },
            title: Text(
              'تثبيت في أعلى القائمة',
              style: ChatTypography.body.copyWith(color: palette.textPrimary),
            ),
            secondary: Icon(
              Icons.push_pin_outlined,
              color: palette.textPrimary,
            ),
            contentPadding: EdgeInsets.zero,
          ),
          if (canEditInfo) ...<Widget>[
            const SizedBox(height: ChatSpacing.sm),
            Text(
              'الخصوصية الحالية: ${conv.visibility.label}'
              '${conv.normalizedHandle.isEmpty ? '' : ' · ${conv.normalizedHandle}'}',
              style: ChatTypography.body.copyWith(color: palette.textPrimary),
            ),
            const SizedBox(height: ChatSpacing.sm),
            CommunityVisibilityPicker(
              value: conv.visibility,
              isChannel: conv.isChannel,
              onChanged: (visibility) => _changeVisibility(conv, visibility),
            ),
          ],
          if (conv.isGroup && canEditInfo) ...<Widget>[
            const CommunitySectionHeader(
              'الوضع البطيء',
              subtitle: 'أقل مدة بين رسائل العضو الواحد.',
            ),
            Wrap(
              spacing: ChatSpacing.sm,
              runSpacing: ChatSpacing.sm,
              children: <Widget>[
                for (final seconds in CommunitySlowMode.optionsSeconds)
                  ChoiceChip(
                    label: Text(CommunitySlowMode.label(seconds)),
                    selected: conv.slowModeSeconds == seconds,
                    onSelected: (_) async {
                      ChatHaptics.selection();
                      final result = await _community.setSlowMode(
                        conv,
                        seconds,
                      );
                      _showResult(
                        result,
                        successMessage:
                            'الوضع البطيء: ${CommunitySlowMode.label(seconds)}',
                      );
                    },
                  ),
              ],
            ),
          ],
          const CommunitySectionHeader('منطقة الخطر'),
          if (!conv.isOwner(_me))
            ChatActionButton(
              label: conv.isChannel ? 'مغادرة القناة' : 'مغادرة المجموعة',
              icon: Icons.exit_to_app_rounded,
              variant: ChatActionButtonVariant.destructive,
              expand: true,
              onPressed: () => _confirmLeave(conv),
            )
          else
            ChatActionButton(
              label: conv.isChannel ? 'حذف القناة' : 'حذف المجموعة',
              icon: Icons.delete_outline_rounded,
              variant: ChatActionButtonVariant.destructive,
              expand: true,
              onPressed: () => _confirmDelete(conv),
            ),
          const SizedBox(height: ChatSpacing.sm),
          Text(
            'كل هذا محلي على جهازك حتى ربط خادم SetRise: '
            'الأعضاء والروابط والأعداد لا تُزامن بعد.',
            style: ChatTypography.metadata.copyWith(
              color: palette.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ChatConversation conv, ChatPalette palette) {
    final stats = conv.isChannel
        ? '${ChatMediaService.formatCompactCount(conv.subscriberCount)} مشترك'
              ' · النشر للمشرفين فقط'
        : '${conv.memberCount} أعضاء · ${conv.onlineCount} متصل';
    return Column(
      children: <Widget>[
        ChatAvatar(
          initials: conv.initials,
          size: ChatMetrics.avatarXl,
          imageUrl: conv.avatarUrl,
          signatureColors: conv.avatarSignature,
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
        if (conv.normalizedHandle.isNotEmpty)
          Text(
            conv.normalizedHandle,
            style: ChatTypography.username.copyWith(
              color: palette.textSecondary,
            ),
          ),
        const SizedBox(height: 4),
        Text(
          stats,
          style: ChatTypography.metadata.copyWith(color: palette.textTertiary),
        ),
        if (conv.bio.trim().isNotEmpty) ...<Widget>[
          const SizedBox(height: ChatSpacing.xs),
          Text(
            conv.bio,
            textAlign: TextAlign.center,
            style: ChatTypography.secondaryBody.copyWith(
              color: palette.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  void _openConversation(ChatConversation conv) {
    final opener = widget.onOpenConversation;
    if (opener == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text('افتح «${conv.title}» من قائمة الرسائل.')),
      );
      return;
    }
    Navigator.of(context).pop();
    opener(conv);
  }

  Future<void> _editInfo(ChatConversation conv) async {
    final titleCtrl = TextEditingController(text: conv.title);
    final bioCtrl = TextEditingController(text: conv.bio);
    var signature = conv.avatarSignature;
    final saved = await showChatModalSheet<bool>(
      context,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: ChatSpacing.md,
                right: ChatSpacing.md,
                top: ChatSpacing.md,
                bottom:
                    MediaQuery.viewInsetsOf(context).bottom + ChatSpacing.md,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    CommunityAvatarPicker(
                      initials: conv.initials,
                      selected: signature,
                      isChannel: conv.isChannel,
                      onSelected: (value) =>
                          setSheetState(() => signature = value),
                    ),
                    const SizedBox(height: ChatSpacing.md),
                    CommunityTextField(
                      controller: titleCtrl,
                      label: 'الاسم',
                      maxLength: 64,
                    ),
                    const SizedBox(height: ChatSpacing.sm),
                    CommunityTextField(
                      controller: bioCtrl,
                      label: 'الوصف',
                      maxLines: 3,
                      maxLength: 255,
                    ),
                    const SizedBox(height: ChatSpacing.md),
                    ChatActionButton(
                      label: 'حفظ',
                      expand: true,
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    final title = titleCtrl.text;
    final bio = bioCtrl.text;
    titleCtrl.dispose();
    bioCtrl.dispose();
    if (saved != true || !mounted) return;
    final result = await _community.updateInfo(
      conv,
      title: title,
      description: bio,
      avatarSignature: signature,
    );
    _showResult(result, successMessage: 'حُفظت المعلومات.');
  }

  Future<void> _addMembers(ChatConversation conv) async {
    final candidates = _chat.users
        .where((user) => !conv.memberIds.contains(user.id))
        .toList(growable: false);
    final selected = <String>{};
    final confirmed = await showChatModalSheet<bool>(
      context,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            final palette = ChatThemeData.of(context).palette;
            return Padding(
              padding: EdgeInsets.only(
                left: ChatSpacing.md,
                right: ChatSpacing.md,
                top: ChatSpacing.md,
                bottom:
                    MediaQuery.viewInsetsOf(context).bottom + ChatSpacing.md,
              ),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      conv.isChannel ? 'إضافة مشتركين' : 'إضافة أعضاء',
                      style: ChatTypography.screenTitle.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: ChatSpacing.md),
                    Expanded(
                      child: SingleChildScrollView(
                        child: CommunityMemberPicker(
                          users: candidates,
                          selectedIds: selected,
                          emptyLabel: 'كل المستخدمين المحليين أعضاء هنا أصلًا.',
                          onToggle: (userId, isSelected) => setSheetState(() {
                            if (isSelected) {
                              selected.add(userId);
                            } else {
                              selected.remove(userId);
                            }
                          }),
                        ),
                      ),
                    ),
                    ChatActionButton(
                      label: 'إضافة (${selected.length})',
                      expand: true,
                      onPressed: selected.isEmpty
                          ? null
                          : () => Navigator.of(sheetContext).pop(true),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (confirmed != true || selected.isEmpty || !mounted) return;
    final result = await _community.addMembers(
      conv,
      selected.toList(growable: false),
    );
    _showResult(result, successMessage: 'أُضيف ${selected.length} أعضاء.');
  }

  Future<void> _memberActions(ChatConversation conv, ChatUser member) async {
    final palette = ChatThemeData.of(context).palette;
    final isMe = member.id == _me;
    final isOwner = conv.isOwner(member.id);
    final isAdmin = conv.isAdmin(member.id);
    final canManageAdmins =
        conv.hasRight(_me, AdminRight.manageAdmins) && !isOwner && !isMe;
    final canRemove =
        !isOwner && !isMe && conv.hasRight(_me, AdminRight.banMembers);

    await showChatModalSheet<void>(
      context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: ChatAvatar(
                  initials: member.initials,
                  size: ChatMetrics.avatarSm,
                  imageUrl: member.avatarUrl,
                  signatureColors: member.avatarSignature,
                  isOnline: member.isOnline,
                ),
                title: Text(
                  member.displayName,
                  style: ChatTypography.bodyEmphasis.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                subtitle: Text(
                  isOwner
                      ? 'المالك'
                      : isAdmin
                      ? 'مشرف'
                      : member.normalizedHandle,
                  style: ChatTypography.metadata.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
              Divider(height: 1, color: palette.outlineSubtle),
              if (!isMe)
                ListTile(
                  leading: Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: palette.textPrimary,
                  ),
                  title: const Text('مراسلة مباشرة'),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    final direct = await _chat.openOrCreateDirectChat(
                      member.id,
                    );
                    if (direct != null && mounted) {
                      _openConversation(direct);
                    }
                  },
                ),
              if (canManageAdmins)
                ListTile(
                  leading: Icon(
                    isAdmin ? Icons.shield_outlined : Icons.shield_rounded,
                    color: palette.textPrimary,
                  ),
                  title: Text(isAdmin ? 'إزالة صلاحية المشرف' : 'تعيين مشرفًا'),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    final result = await _community.setAdmin(
                      conv,
                      member.id,
                      makeAdmin: !isAdmin,
                    );
                    _showResult(
                      result,
                      successMessage: isAdmin
                          ? 'أُزيلت صلاحية المشرف.'
                          : 'عُيّن مشرفًا بصلاحيات افتراضية.',
                    );
                  },
                ),
              if (canRemove)
                ListTile(
                  leading: Icon(
                    Icons.person_remove_outlined,
                    color: palette.statusError,
                  ),
                  title: Text(
                    conv.isChannel ? 'إزالة المشترك' : 'إزالة العضو',
                    style: TextStyle(color: palette.statusError),
                  ),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    final result = await _community.removeMember(
                      conv,
                      member.id,
                    );
                    _showResult(
                      result,
                      successMessage: 'أُزيل ${member.displayName}.',
                    );
                  },
                ),
              const SizedBox(height: ChatSpacing.sm),
            ],
          ),
        );
      },
    );
  }

  Future<void> _changeVisibility(
    ChatConversation conv,
    CommunityVisibility visibility,
  ) async {
    if (visibility == conv.visibility) return;
    var username = conv.username;
    if (visibility.isPublic && username.trim().isEmpty) {
      final ctrl = TextEditingController();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Text('المعرّف العام'),
            content: CommunityTextField(
              controller: ctrl,
              label: 'المعرّف',
              hint: 'setrise_news',
              prefixText: '@',
              maxLength: 32,
              autofocus: true,
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('تأكيد'),
              ),
            ],
          );
        },
      );
      username = ctrl.text;
      ctrl.dispose();
      if (confirmed != true || !mounted) return;
    }
    final result = await _community.setVisibility(
      conv,
      visibility,
      username: username,
    );
    _showResult(
      result,
      successMessage: visibility.isPublic
          ? 'صار المجتمع عامًا وقابلًا للبحث محليًا.'
          : 'صار المجتمع خاصًا، برابط دعوة فقط.',
    );
  }

  Future<void> _confirmLeave(ChatConversation conv) async {
    final confirmed = await _confirmDialog(
      title: conv.isChannel ? 'مغادرة القناة؟' : 'مغادرة المجموعة؟',
      body: 'ستختفي من قائمتك. يمكنك التراجع مباشرة بعد المغادرة.',
      confirmLabel: 'مغادرة',
    );
    if (confirmed != true || !mounted) return;
    final result = await _community.leave(conv);
    if (!result.isOk) {
      _showResult(result);
      return;
    }
    if (!mounted) return;
    final snapshot = result.conversation!;
    Navigator.of(context).pop();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text('غادرت «${conv.title}».'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => _community.restore(snapshot),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(ChatConversation conv) async {
    final confirmed = await _confirmDialog(
      title: conv.isChannel ? 'حذف القناة؟' : 'حذف المجموعة؟',
      body:
          'سيُحذف المجتمع ورسائله محليًا لكل الأعضاء في هذا الجهاز. '
          'يمكنك التراجع مباشرة بعد الحذف.',
      confirmLabel: 'حذف',
    );
    if (confirmed != true || !mounted) return;
    final result = await _community.delete(conv);
    if (!result.isOk) {
      _showResult(result);
      return;
    }
    if (!mounted) return;
    final snapshot = result.conversation!;
    Navigator.of(context).pop();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text('حُذف «${conv.title}».'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => _community.restore(snapshot),
        ),
      ),
    );
  }

  Future<bool?> _confirmDialog({
    required String title,
    required String body,
    required String confirmLabel,
  }) {
    final palette = ChatThemeData.of(context).palette;
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: palette.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ChatRadii.sheet - 4),
            side: BorderSide(color: palette.outline),
          ),
          title: Text(
            title,
            style: ChatTypography.sectionTitle.copyWith(
              color: palette.textPrimary,
            ),
          ),
          content: Text(
            body,
            style: ChatTypography.secondaryBody.copyWith(
              color: palette.textSecondary,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: palette.statusError,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.user,
    required this.conv,
    required this.isMe,
    required this.palette,
    required this.onTap,
  });

  final ChatUser user;
  final ChatConversation conv;
  final bool isMe;
  final ChatPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final role = conv.isOwner(user.id)
        ? 'المالك'
        : conv.isAdmin(user.id)
        ? 'مشرف'
        : null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ChatAvatar(
        initials: user.initials,
        size: ChatMetrics.avatarSm,
        imageUrl: user.avatarUrl,
        signatureColors: user.avatarSignature,
        isOnline: user.isOnline,
      ),
      title: Row(
        children: <Widget>[
          Flexible(
            child: Text(
              isMe ? '${user.displayName} (أنت)' : user.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ChatTypography.body.copyWith(color: palette.textPrimary),
            ),
          ),
          if (user.isVerified) ...<Widget>[
            const SizedBox(width: 4),
            ChatVerifiedBadge(size: 14, color: palette.textPrimary),
          ],
        ],
      ),
      subtitle: Text(
        user.isOnline ? 'متصل الآن' : user.normalizedHandle,
        style: ChatTypography.metadata.copyWith(
          color: user.isOnline ? palette.statusOnline : palette.textSecondary,
        ),
      ),
      trailing: role == null
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(
                horizontal: ChatSpacing.sm,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: palette.surfaceSubtle,
                borderRadius: BorderRadius.circular(ChatRadii.pill),
                border: Border.all(color: palette.outlineSubtle),
              ),
              child: Text(
                role,
                style: ChatTypography.counter.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ),
      onTap: onTap,
    );
  }
}

class _AdminRightsTile extends StatelessWidget {
  const _AdminRightsTile({
    required this.user,
    required this.conv,
    required this.canManage,
    required this.onToggleRight,
  });

  final ChatUser user;
  final ChatConversation conv;
  final bool canManage;
  final void Function(AdminRight right, bool granted) onToggleRight;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final isOwner = conv.isOwner(user.id);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsetsDirectional.only(
        start: ChatSpacing.md,
        bottom: ChatSpacing.sm,
      ),
      leading: ChatAvatar(
        initials: user.initials,
        size: ChatMetrics.avatarSm,
        imageUrl: user.avatarUrl,
        signatureColors: user.avatarSignature,
        isOnline: user.isOnline,
      ),
      title: Text(
        user.displayName,
        style: ChatTypography.body.copyWith(color: palette.textPrimary),
      ),
      subtitle: Text(
        isOwner ? 'المالك · كل الصلاحيات' : 'مشرف',
        style: ChatTypography.metadata.copyWith(color: palette.textSecondary),
      ),
      children: <Widget>[
        for (final right in AdminRight.values)
          SwitchListTile(
            value: conv.hasRight(user.id, right),
            onChanged: (canManage && !isOwner)
                ? (granted) => onToggleRight(right, granted)
                : null,
            title: Text(
              right.label,
              style: ChatTypography.body.copyWith(color: palette.textPrimary),
            ),
            subtitle: Text(
              right.description,
              style: ChatTypography.metadata.copyWith(
                color: palette.textSecondary,
              ),
            ),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
      ],
    );
  }
}
