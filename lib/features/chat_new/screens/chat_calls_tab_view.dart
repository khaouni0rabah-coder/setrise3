import 'package:flutter/material.dart';

import '../controllers/chat_controller.dart';
import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../services/chat_media_service.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import '../widgets/chat_interactive_controls.dart';

/// Clean monochrome Calls & Quick Voice/Video hub view inside the SetRise Chat
/// shell. Every callback button records a real local call entry and provides
/// immediate feedback.
class ChatCallsTabView extends StatelessWidget {
  const ChatCallsTabView({
    super.key,
    required this.controller,
    this.onOpenConversation,
  });

  final ChatController controller;
  final ValueChanged<ChatConversation>? onOpenConversation;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final calls = controller.calls;
        return Scaffold(
          backgroundColor: palette.canvas,
          appBar: AppBar(
            backgroundColor: palette.canvas,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'المكالمات',
              style: ChatTypography.screenTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
            actions: <Widget>[
              ChatIconButton(
                icon: Icons.add_call,
                tooltip: 'مكالمة سريعة',
                onPressed: () {
                  final first = controller.allConversations;
                  if (first.isEmpty) return;
                  ChatHaptics.light();
                  controller.recordOutgoingCall(
                    conversationId: first.first.id,
                    mediaKind: ChatCallMediaKind.voice,
                  );
                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                    SnackBar(
                      content: Text('بدء مكالمة مع ${first.first.title}'),
                    ),
                  );
                },
              ),
              const SizedBox(width: ChatSpacing.xs),
            ],
          ),
          body: calls.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.call_outlined,
                        size: 38,
                        color: palette.textTertiary,
                      ),
                      const SizedBox(height: ChatSpacing.sm),
                      Text(
                        'لا يوجد سجل مكالمات بعد',
                        style: ChatTypography.sectionTitle.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  itemCount: calls.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    indent: 72,
                    color: palette.outlineSubtle,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final call = calls[index];
                    final isMissed = call.direction == ChatCallDirection.missed;
                    final dirIcon = switch (call.direction) {
                      ChatCallDirection.incoming => Icons.call_received_rounded,
                      ChatCallDirection.outgoing => Icons.call_made_rounded,
                      ChatCallDirection.missed => Icons.call_missed_rounded,
                    };
                    final dirLabel = switch (call.direction) {
                      ChatCallDirection.incoming => 'واردة',
                      ChatCallDirection.outgoing => 'صادرة',
                      ChatCallDirection.missed => 'فائتة',
                    };
                    final durationText = call.duration > Duration.zero
                        ? ' · ${ChatMediaService.formatDuration(call.duration)}'
                        : '';

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: ChatSpacing.md,
                        vertical: 6,
                      ),
                      leading: ChatAvatar(
                        initials: (call.peerName.length <= 2 ? call.peerName : call.peerName.substring(0, 2)),
                        size: ChatMetrics.avatarMd,
                        imageUrl: call.peerAvatarUrl,
                        signatureColors: call.avatarSignature,
                        isGroup: call.peerHandle.contains('مشارك'),
                      ),
                      title: Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              call.peerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ChatTypography.bodyEmphasis.copyWith(
                                color: isMissed
                                    ? palette.statusError
                                    : palette.textPrimary,
                              ),
                            ),
                          ),
                          if (call.isVerified) ...<Widget>[
                            const SizedBox(width: 4),
                            ChatVerifiedBadge(
                              size: 14,
                              color: palette.textPrimary,
                            ),
                          ],
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              dirIcon,
                              size: 14,
                              color: isMissed
                                  ? palette.statusError
                                  : palette.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$dirLabel$durationText · ${ChatMediaService.formatConversationTimestamp(call.timestamp)}',
                              style: ChatTypography.metadata.copyWith(
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          ChatIconButton(
                            icon: Icons.call_outlined,
                            tooltip: 'مكالمة صوتية',
                            iconColor: palette.textPrimary,
                            onPressed: () {
                              ChatHaptics.light();
                              controller.recordOutgoingCall(
                                conversationId: call.conversationId,
                                mediaKind: ChatCallMediaKind.voice,
                              );
                              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                                SnackBar(
                                  content: Text('إعادة الاتصال بـ ${call.peerName}'),
                                ),
                              );
                            },
                          ),
                          ChatIconButton(
                            icon: Icons.videocam_outlined,
                            tooltip: 'مكالمة فيديو',
                            iconColor: palette.textPrimary,
                            onPressed: () {
                              ChatHaptics.light();
                              controller.recordOutgoingCall(
                                conversationId: call.conversationId,
                                mediaKind: ChatCallMediaKind.video,
                              );
                              final conv = controller
                                  .conversationById(call.conversationId);
                              if (conv != null) {
                                onOpenConversation?.call(conv);
                              }
                            },
                          ),
                        ],
                      ),
                      onTap: () {
                        final conv = controller
                            .conversationById(call.conversationId);
                        if (conv != null) {
                          ChatHaptics.selection();
                          onOpenConversation?.call(conv);
                        }
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}
