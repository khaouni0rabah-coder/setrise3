import 'package:flutter/material.dart';

import '../controllers/chat_community_controller.dart';
import '../controllers/chat_controller.dart';
import '../models/chat_community.dart';
import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import '../widgets/chat_community_widgets.dart';
import '../widgets/chat_interactive_controls.dart';

/// Full-screen Telegram-style creation flow for a group.
///
/// Name + description, graphite avatar, public/private with a validated
/// public username, and a searchable member picker over the local users.
/// On success the created conversation is handed to [onCreated] and this
/// screen pops; the caller decides how to open it (mobile state vs split
/// pane), exactly like the existing create sheet contract.
class ChatCreateGroupScreen extends StatelessWidget {
  const ChatCreateGroupScreen({
    super.key,
    required this.controller,
    required this.onCreated,
  });

  final ChatController controller;
  final ValueChanged<ChatConversation> onCreated;

  @override
  Widget build(BuildContext context) {
    return _CreateCommunityForm(
      controller: controller,
      type: ConversationType.group,
      onCreated: onCreated,
    );
  }
}

/// Full-screen creation flow for a broadcast channel.
///
/// Same identity steps as a group, plus the two channel-specific choices:
/// publishing is admins-only, and an optional linked discussion group
/// (Telegram's comments model) can be created alongside the channel.
class ChatCreateChannelScreen extends StatelessWidget {
  const ChatCreateChannelScreen({
    super.key,
    required this.controller,
    required this.onCreated,
  });

  final ChatController controller;
  final ValueChanged<ChatConversation> onCreated;

  @override
  Widget build(BuildContext context) {
    return _CreateCommunityForm(
      controller: controller,
      type: ConversationType.channel,
      onCreated: onCreated,
    );
  }
}

class _CreateCommunityForm extends StatefulWidget {
  const _CreateCommunityForm({
    required this.controller,
    required this.type,
    required this.onCreated,
  });

  final ChatController controller;
  final ConversationType type;
  final ValueChanged<ChatConversation> onCreated;

  @override
  State<_CreateCommunityForm> createState() => _CreateCommunityFormState();
}

class _CreateCommunityFormState extends State<_CreateCommunityForm> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descriptionCtrl = TextEditingController();
  final TextEditingController _usernameCtrl = TextEditingController();
  final Set<String> _selectedMemberIds = <String>{};

  CommunityVisibility _visibility = CommunityVisibility.private;
  List<int> _avatarSignature = CommunityAvatarPalettes.options.first;
  bool _withDiscussionGroup = false;
  bool _submitting = false;
  String? _titleError;
  String? _usernameError;

  bool get _isChannel => widget.type == ConversationType.channel;
  String get _noun => _isChannel ? 'القناة' : 'المجموعة';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _usernameCtrl.dispose();
    super.dispose();
  }

  String get _previewInitials {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return '#';
    final parts = title
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    String take(String value, int count) =>
        String.fromCharCodes(value.runes.take(count));
    if (parts.length == 1) return take(parts.first, 2);
    return '${take(parts.first, 1)}${take(parts.last, 1)}';
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final title = _titleCtrl.text.trim();
    setState(() {
      _titleError = title.isEmpty ? 'أدخل اسم $_noun.' : null;
      _usernameError = _visibility.isPublic
          ? CommunityNames.validateUsername(_usernameCtrl.text)
          : null;
    });
    if (_titleError != null || _usernameError != null) return;

    setState(() => _submitting = true);
    final community = ChatCommunityController(widget.controller);
    final result = _isChannel
        ? await community.createChannel(
            title: title,
            description: _descriptionCtrl.text,
            visibility: _visibility,
            username: _usernameCtrl.text,
            avatarSignature: _avatarSignature,
            memberIds: _selectedMemberIds.toList(growable: false),
            withDiscussionGroup: _withDiscussionGroup,
          )
        : await community.createGroup(
            title: title,
            description: _descriptionCtrl.text,
            visibility: _visibility,
            username: _usernameCtrl.text,
            avatarSignature: _avatarSignature,
            memberIds: _selectedMemberIds.toList(growable: false),
          );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (!result.isOk) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(result.error!)));
      return;
    }
    ChatHaptics.medium();
    Navigator.of(context).pop();
    widget.onCreated(result.conversation!);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final peers = widget.controller.users
        .where((user) => user.id != widget.controller.currentUserId)
        .toList(growable: false);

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
          _isChannel ? 'قناة جديدة' : 'مجموعة جديدة',
          style: ChatTypography.screenTitle.copyWith(
            color: palette.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  ChatSpacing.md,
                  ChatSpacing.sm,
                  ChatSpacing.md,
                  ChatSpacing.xl,
                ),
                children: <Widget>[
                  CommunityAvatarPicker(
                    initials: _previewInitials,
                    selected: _avatarSignature,
                    isChannel: _isChannel,
                    onSelected: (signature) =>
                        setState(() => _avatarSignature = signature),
                  ),
                  const CommunitySectionHeader('الهوية'),
                  CommunityTextField(
                    controller: _titleCtrl,
                    label: 'اسم $_noun',
                    hint: _isChannel
                        ? 'مثال: إصدارات SetRise'
                        : 'مثال: فريق التصميم',
                    errorText: _titleError,
                    maxLength: 64,
                    autofocus: true,
                    onChanged: (_) => setState(() => _titleError = null),
                  ),
                  const SizedBox(height: ChatSpacing.sm),
                  CommunityTextField(
                    controller: _descriptionCtrl,
                    label: 'الوصف (اختياري)',
                    hint: 'ما الذي يجمع الأعضاء هنا؟',
                    maxLines: 3,
                    maxLength: 255,
                  ),
                  const CommunitySectionHeader(
                    'الخصوصية',
                    subtitle: 'يمكنك تغيير هذا لاحقًا من إدارة المجتمع.',
                  ),
                  CommunityVisibilityPicker(
                    value: _visibility,
                    isChannel: _isChannel,
                    onChanged: (visibility) => setState(() {
                      _visibility = visibility;
                      _usernameError = null;
                    }),
                  ),
                  if (_visibility.isPublic) ...<Widget>[
                    const SizedBox(height: ChatSpacing.sm),
                    CommunityTextField(
                      controller: _usernameCtrl,
                      label: 'المعرّف العام',
                      hint: 'setrise_news',
                      prefixText: '@',
                      errorText: _usernameError,
                      maxLength: 32,
                      onChanged: (_) => setState(() => _usernameError = null),
                    ),
                    const SizedBox(height: ChatSpacing.xs),
                    Text(
                      'رابطك العام: https://setrise.local/'
                      '${CommunityNames.normalizeUsername(_usernameCtrl.text)}'
                      ' (محلي تجريبي حتى ربط الخادم)',
                      style: ChatTypography.metadata.copyWith(
                        color: palette.textTertiary,
                      ),
                    ),
                  ] else ...<Widget>[
                    const SizedBox(height: ChatSpacing.xs),
                    Text(
                      'سيُولّد رابط دعوة خاص عند الإنشاء، '
                      'ويمكنك إلغاؤه وتجديده من الإدارة.',
                      style: ChatTypography.metadata.copyWith(
                        color: palette.textTertiary,
                      ),
                    ),
                  ],
                  if (_isChannel) ...<Widget>[
                    const CommunitySectionHeader(
                      'النشر والتعليقات',
                      subtitle:
                          'النشر للمشرفين فقط، والمشتركون يتفاعلون '
                          'ويعلّقون في مجموعة النقاش.',
                    ),
                    SwitchListTile(
                      value: _withDiscussionGroup,
                      onChanged: (value) {
                        ChatHaptics.selection();
                        setState(() => _withDiscussionGroup = value);
                      },
                      title: Text(
                        'إنشاء مجموعة نقاش مرتبطة',
                        style: ChatTypography.body.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'تعليقات المشتركين تظهر هناك، كتيليجرام.',
                        style: ChatTypography.metadata.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      secondary: Icon(
                        Icons.forum_outlined,
                        color: palette.textPrimary,
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                  CommunitySectionHeader(
                    _isChannel
                        ? 'المشتركون الأوائل (${_selectedMemberIds.length})'
                        : 'الأعضاء (${_selectedMemberIds.length})',
                    subtitle:
                        'من المستخدمين المحليين — يمكنك الإضافة لاحقًا '
                        'برابط الدعوة.',
                  ),
                  CommunityMemberPicker(
                    users: peers,
                    selectedIds: _selectedMemberIds,
                    onToggle: (userId, selected) => setState(() {
                      if (selected) {
                        _selectedMemberIds.add(userId);
                      } else {
                        _selectedMemberIds.remove(userId);
                      }
                    }),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ChatSpacing.md,
                ChatSpacing.sm,
                ChatSpacing.md,
                ChatSpacing.md,
              ),
              child: ChatActionButton(
                label: _isChannel ? 'إنشاء القناة' : 'إنشاء المجموعة',
                icon: _isChannel
                    ? Icons.campaign_outlined
                    : Icons.group_outlined,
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
