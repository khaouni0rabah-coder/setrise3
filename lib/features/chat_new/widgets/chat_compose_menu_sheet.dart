import 'package:flutter/material.dart';

import '../controllers/chat_controller.dart';
import '../models/chat_conversation.dart';
import '../models/chat_user.dart';
import '../screens/chat_create_community_screen.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import 'chat_interactive_controls.dart';
import 'chat_sheets.dart';

/// Compose entry point, Telegram-style: one button, three honest paths.
///
/// - رسالة جديدة: pick a local user, opens/creates the direct chat.
/// - مجموعة جديدة: full group creation flow.
/// - قناة جديدة: full channel creation flow.
///
/// Replaces the old all-in-one create sheet at the inbox entry point;
/// that sheet remains available for any other caller.
abstract final class ChatComposeMenuSheet {
  static Future<void> show(
    BuildContext context, {
    required ChatController controller,
    required ValueChanged<ChatConversation> onCreated,
  }) {
    return showChatModalSheet<void>(
      context,
      builder: (BuildContext sheetContext) {
        return _ComposeMenu(controller: controller, onCreated: onCreated);
      },
    );
  }
}

class _ComposeMenu extends StatelessWidget {
  const _ComposeMenu({required this.controller, required this.onCreated});

  final ChatController controller;
  final ValueChanged<ChatConversation> onCreated;

  void _openCreate(BuildContext context, {required bool channel}) {
    final theme = ChatThemeData.of(context);
    Navigator.of(context).pop();
    Navigator.of(context).push(
      ChatSlideFadeRoute<void>(
        builder: (_) => ChatThemeScope(
          theme: theme,
          child: Directionality(
            textDirection: controller.isArabic
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: channel
                ? ChatCreateChannelScreen(
                    controller: controller,
                    onCreated: onCreated,
                  )
                : ChatCreateGroupScreen(
                    controller: controller,
                    onCreated: onCreated,
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDirectPeer(BuildContext context) async {
    final palette = ChatThemeData.of(context).palette;
    final peers = controller.users
        .where((ChatUser user) => user.id != controller.currentUserId)
        .toList(growable: false);
    final picked = await showChatModalSheet<ChatUser>(
      context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ChatSpacing.md,
                    ChatSpacing.md,
                    ChatSpacing.md,
                    ChatSpacing.sm,
                  ),
                  child: Text(
                    'رسالة جديدة',
                    style: ChatTypography.screenTitle.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  child: peers.isEmpty
                      ? Center(
                          child: Text(
                            'لا يوجد مستخدمون آخرون محليًا بعد.',
                            style: ChatTypography.secondaryBody.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        )
                      : ListView.separated(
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
                                user.isOnline
                                    ? 'متصل الآن'
                                    : user.normalizedHandle,
                                style: ChatTypography.metadata.copyWith(
                                  color: user.isOnline
                                      ? palette.statusOnline
                                      : palette.textSecondary,
                                ),
                              ),
                              onTap: () => Navigator.of(sheetContext).pop(user),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || !context.mounted) return;
    final conv = await controller.openOrCreateDirectChat(picked.id);
    if (conv != null && context.mounted) {
      Navigator.of(context).pop();
      onCreated(conv);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ChatSpacing.md,
              ChatSpacing.md,
              ChatSpacing.md,
              ChatSpacing.sm,
            ),
            child: Text(
              'إنشاء جديد',
              style: ChatTypography.screenTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
          ),
          _MenuRow(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'رسالة جديدة',
            subtitle: 'محادثة مباشرة مع شخص واحد',
            palette: palette,
            onTap: () => _pickDirectPeer(context),
          ),
          _MenuRow(
            icon: Icons.group_outlined,
            title: 'مجموعة جديدة',
            subtitle: 'نقاش جماعي بأعضاء ومشرفين ورابط دعوة',
            palette: palette,
            onTap: () => _openCreate(context, channel: false),
          ),
          _MenuRow(
            icon: Icons.campaign_outlined,
            title: 'قناة جديدة',
            subtitle: 'بث للمشتركين، النشر للمشرفين فقط',
            palette: palette,
            onTap: () => _openCreate(context, channel: true),
          ),
          const SizedBox(height: ChatSpacing.sm),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.palette,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final ChatPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: ChatMetrics.minTouchTarget,
        height: ChatMetrics.minTouchTarget,
        decoration: BoxDecoration(
          color: palette.surfaceSubtle,
          shape: BoxShape.circle,
          border: Border.all(color: palette.outlineSubtle),
        ),
        child: Icon(icon, size: 22, color: palette.textPrimary),
      ),
      title: Text(
        title,
        style: ChatTypography.bodyEmphasis.copyWith(color: palette.textPrimary),
      ),
      subtitle: Text(
        subtitle,
        style: ChatTypography.metadata.copyWith(color: palette.textSecondary),
      ),
      onTap: () {
        ChatHaptics.selection();
        onTap();
      },
    );
  }
}
