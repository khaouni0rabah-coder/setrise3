import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/chat_community.dart';
import '../models/chat_user.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import 'chat_interactive_controls.dart';

/// Shared building blocks for the group/channel creation and admin flows.
/// Monochrome Aurora tokens only; every control here is functional.

/// Section heading inside creation/admin screens.
class CommunitySectionHeader extends StatelessWidget {
  const CommunitySectionHeader(this.title, {super.key, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: ChatSpacing.lg,
        bottom: ChatSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: ChatTypography.sectionTitle.copyWith(
              color: palette.textPrimary,
            ),
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: ChatTypography.metadata.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Avatar preview + graphite palette picker. The preview shows the live
/// initials exactly as the inbox row will render them.
class CommunityAvatarPicker extends StatelessWidget {
  const CommunityAvatarPicker({
    super.key,
    required this.initials,
    required this.selected,
    required this.onSelected,
    this.isChannel = false,
  });

  final String initials;
  final List<int> selected;
  final ValueChanged<List<int>> onSelected;
  final bool isChannel;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Column(
      children: <Widget>[
        ChatAvatar(
          initials: initials.isEmpty ? '#' : initials,
          size: ChatMetrics.avatarXl,
          signatureColors: selected,
          isGroup: !isChannel,
          isChannel: isChannel,
        ),
        const SizedBox(height: ChatSpacing.md),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: ChatSpacing.sm,
          runSpacing: ChatSpacing.sm,
          children: <Widget>[
            for (var i = 0; i < CommunityAvatarPalettes.options.length; i++)
              _PaletteSwatch(
                signature: CommunityAvatarPalettes.options[i],
                label: CommunityAvatarPalettes.labels[i],
                selected: _sameSignature(
                  CommunityAvatarPalettes.options[i],
                  selected,
                ),
                palette: palette,
                onTap: () {
                  ChatHaptics.selection();
                  onSelected(CommunityAvatarPalettes.options[i]);
                },
              ),
          ],
        ),
      ],
    );
  }

  static bool _sameSignature(List<int> a, List<int> b) =>
      a.length == b.length &&
      List<int>.generate(a.length, (i) => i).every((i) => a[i] == b[i]);
}

class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch({
    required this.signature,
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final List<int> signature;
  final String label;
  final bool selected;
  final ChatPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'لون الصورة: $label',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ChatRadii.pill),
        child: Container(
          width: ChatMetrics.minTouchTarget,
          height: ChatMetrics.minTouchTarget,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[
                Color(signature.first),
                Color(signature.length > 1 ? signature[1] : signature.first),
              ],
            ),
            border: Border.all(
              color: selected ? palette.actionPrimary : palette.outline,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: selected
              ? Icon(
                  Icons.check_rounded,
                  size: 20,
                  color: palette.isDark
                      ? const Color(0xFFF7F7F8)
                      : const Color(0xFF111316),
                )
              : null,
        ),
      ),
    );
  }
}

/// Public/private selector with honest explanations of each choice.
class CommunityVisibilityPicker extends StatelessWidget {
  const CommunityVisibilityPicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.isChannel,
  });

  final CommunityVisibility value;
  final ValueChanged<CommunityVisibility> onChanged;
  final bool isChannel;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Column(
      children: <Widget>[
        for (final option in CommunityVisibility.values)
          Padding(
            padding: const EdgeInsets.only(bottom: ChatSpacing.xs),
            child: InkWell(
              onTap: () {
                ChatHaptics.selection();
                onChanged(option);
              },
              borderRadius: BorderRadius.circular(ChatRadii.control),
              child: Container(
                padding: const EdgeInsets.all(ChatSpacing.md),
                decoration: BoxDecoration(
                  color: value == option
                      ? palette.selectedOverlay
                      : palette.surfaceSubtle,
                  borderRadius: BorderRadius.circular(ChatRadii.control),
                  border: Border.all(
                    color: value == option
                        ? palette.actionPrimary
                        : palette.outlineSubtle,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      option.isPublic
                          ? Icons.public_rounded
                          : Icons.lock_outline_rounded,
                      size: 22,
                      color: palette.textPrimary,
                    ),
                    const SizedBox(width: ChatSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${isChannel ? 'قناة' : 'مجموعة'} ${option.label}',
                            style: ChatTypography.bodyEmphasis.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            option.description,
                            style: ChatTypography.metadata.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      value == option
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      size: 20,
                      color: value == option
                          ? palette.actionPrimary
                          : palette.textTertiary,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One selectable member row (creation picker + add-members sheet).
class CommunityMemberTile extends StatelessWidget {
  const CommunityMemberTile({
    super.key,
    required this.user,
    required this.selected,
    required this.onChanged,
  });

  final ChatUser user;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return CheckboxListTile(
      value: selected,
      onChanged: (bool? checked) {
        ChatHaptics.selection();
        onChanged(checked ?? false);
      },
      controlAffinity: ListTileControlAffinity.trailing,
      secondary: ChatAvatar(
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
              user.displayName,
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
    );
  }
}

/// Invite-link row with a working copy button. The link is local/mock
/// until a backend exists, and the row says so.
class CommunityInviteLinkRow extends StatelessWidget {
  const CommunityInviteLinkRow({
    super.key,
    required this.link,
    this.onRegenerate,
  });

  final String link;
  final VoidCallback? onRegenerate;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Container(
      padding: const EdgeInsets.all(ChatSpacing.md),
      decoration: BoxDecoration(
        color: palette.surfaceSubtle,
        borderRadius: BorderRadius.circular(ChatRadii.control),
        border: Border.all(color: palette.outlineSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.link_rounded, size: 20, color: palette.textPrimary),
              const SizedBox(width: ChatSpacing.sm),
              Expanded(
                child: SelectableText(
                  link,
                  maxLines: 1,
                  style: ChatTypography.body.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
              ChatIconButton(
                icon: Icons.copy_rounded,
                tooltip: 'نسخ رابط الدعوة',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: link));
                  ChatHaptics.selection();
                  if (context.mounted) {
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      const SnackBar(content: Text('نُسخ رابط الدعوة')),
                    );
                  }
                },
              ),
              if (onRegenerate != null)
                ChatIconButton(
                  icon: Icons.refresh_rounded,
                  tooltip: 'إلغاء الرابط وإنشاء جديد',
                  onPressed: onRegenerate,
                ),
            ],
          ),
          const SizedBox(height: ChatSpacing.xs),
          Text(
            'رابط محلي تجريبي — سيعمل فعليًا عند ربط خادم SetRise.',
            style: ChatTypography.metadata.copyWith(
              color: palette.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Text field styled like the existing create sheet fields.
class CommunityTextField extends StatelessWidget {
  const CommunityTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.maxLines = 1,
    this.maxLength,
    this.prefixText,
    this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;
  final int maxLines;
  final int? maxLength;
  final String? prefixText;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return TextField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      autofocus: autofocus,
      onChanged: onChanged,
      style: ChatTypography.body.copyWith(color: palette.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixText: prefixText,
        filled: true,
        fillColor: palette.surfaceSubtle,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ChatRadii.control),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ChatRadii.control),
          borderSide: BorderSide(color: palette.outlineSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ChatRadii.control),
          borderSide: BorderSide(color: palette.actionPrimary),
        ),
      ),
    );
  }
}

/// Searchable member picker used by both creation flows and the
/// add-members sheet. Selection state lives in the caller.
class CommunityMemberPicker extends StatefulWidget {
  const CommunityMemberPicker({
    super.key,
    required this.users,
    required this.selectedIds,
    required this.onToggle,
    this.emptyLabel = 'لا يوجد مستخدمون آخرون محليًا بعد.',
  });

  final List<ChatUser> users;
  final Set<String> selectedIds;
  final void Function(String userId, bool selected) onToggle;
  final String emptyLabel;

  @override
  State<CommunityMemberPicker> createState() => _CommunityMemberPickerState();
}

class _CommunityMemberPickerState extends State<CommunityMemberPicker> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final query = _query.trim().toLowerCase();
    final visible = widget.users
        .where((user) {
          if (query.isEmpty) return true;
          return user.displayName.toLowerCase().contains(query) ||
              user.username.toLowerCase().contains(query);
        })
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          controller: _searchCtrl,
          onChanged: (value) => setState(() => _query = value),
          style: ChatTypography.body.copyWith(color: palette.textPrimary),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'ابحث بالاسم أو @المعرّف...',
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
            suffixIcon: _query.isEmpty
                ? null
                : ChatIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'مسح البحث',
                    size: 40,
                    iconSize: 18,
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _query = '');
                    },
                  ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(ChatRadii.control),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(ChatRadii.control),
              borderSide: BorderSide(color: palette.outlineSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(ChatRadii.control),
              borderSide: BorderSide(color: palette.actionPrimary),
            ),
          ),
        ),
        const SizedBox(height: ChatSpacing.sm),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ChatSpacing.lg),
            child: Text(
              query.isEmpty ? widget.emptyLabel : 'لا نتائج مطابقة للبحث.',
              textAlign: TextAlign.center,
              style: ChatTypography.secondaryBody.copyWith(
                color: palette.textSecondary,
              ),
            ),
          )
        else
          for (final user in visible)
            CommunityMemberTile(
              user: user,
              selected: widget.selectedIds.contains(user.id),
              onChanged: (selected) => widget.onToggle(user.id, selected),
            ),
      ],
    );
  }
}
