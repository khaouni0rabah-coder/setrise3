import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import 'chat_interactive_controls.dart';

/// Telegram-style pinned message header banner with multi-pin progress indicator,
/// smooth vertical transition between pins, jump-to-message tap, and quick unpin.
class ChatPinnedMessageBanner extends StatelessWidget {
  const ChatPinnedMessageBanner({
    super.key,
    required this.pinnedMessages,
    required this.activeIndex,
    required this.onJumpToMessage,
    required this.onUnpinCurrent,
  });

  final List<ChatMessage> pinnedMessages;
  final int activeIndex;
  final void Function(ChatMessage message) onJumpToMessage;
  final void Function(ChatMessage message) onUnpinCurrent;

  @override
  Widget build(BuildContext context) {
    if (pinnedMessages.isEmpty) return const SizedBox.shrink();
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);
    final safeIndex = activeIndex.clamp(0, pinnedMessages.length - 1);
    final current = pinnedMessages[safeIndex];
    final snippet = ChatMessage.snippetFor(
      kind: current.kind,
      text: current.text,
      attachments: current.attachments,
      poll: current.poll,
      location: current.location,
      contact: current.contact,
      sticker: current.sticker,
    );

    return Semantics(
      container: true,
      label: pinnedMessages.length > 1
          ? 'رسالة مثبتة ${safeIndex + 1} من ${pinnedMessages.length}: $snippet'
          : 'رسالة مثبتة: $snippet',
      child: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(bottom: BorderSide(color: palette.outlineSubtle)),
        ),
        padding: const EdgeInsetsDirectional.only(
          start: ChatSpacing.md,
          end: ChatSpacing.xs,
          top: 6,
          bottom: 6,
        ),
        child: Row(
          children: <Widget>[
            // Vertical multi-pin progress bar.
            SizedBox(
              height: 36,
              child: pinnedMessages.length > 1
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(pinnedMessages.length, (i) {
                        final active = i == safeIndex;
                        return AnimatedContainer(
                          duration: reduced ? Duration.zero : ChatMotion.micro,
                          curve: ChatMotion.standardCurve,
                          width: 2.5,
                          height: active ? 12 : 6,
                          margin: const EdgeInsets.symmetric(vertical: 1.5),
                          decoration: BoxDecoration(
                            color: active ? palette.actionPrimary : palette.outline,
                            borderRadius: BorderRadius.circular(ChatRadii.pill),
                          ),
                        );
                      }),
                    )
                  : Center(
                      child: Container(
                        width: 2.5,
                        height: 30,
                        decoration: BoxDecoration(
                          color: palette.actionPrimary,
                          borderRadius: BorderRadius.circular(ChatRadii.pill),
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: ChatSpacing.sm),
            Expanded(
              child: InkWell(
                onTap: () {
                  ChatHaptics.selection();
                  onJumpToMessage(current);
                },
                borderRadius: BorderRadius.circular(ChatRadii.chip),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(Icons.push_pin_rounded, size: 13, color: palette.textSecondary),
                          const SizedBox(width: 5),
                          Text(
                            pinnedMessages.length > 1
                                ? 'رسالة مثبتة (${safeIndex + 1}/${pinnedMessages.length})'
                                : 'رسالة مثبتة',
                            style: ChatTypography.metadata.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      AnimatedSwitcher(
                        duration: reduced ? Duration.zero : ChatMotion.micro,
                        switchInCurve: ChatMotion.standardCurve,
                        switchOutCurve: ChatMotion.microCurve,
                        transitionBuilder: (Widget child, Animation<double> anim) =>
                            FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.18),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Text(
                          snippet,
                          key: ValueKey<String>(current.id),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ChatTypography.secondaryBody.copyWith(
                            color: palette.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ChatIconButton(
              icon: Icons.close_rounded,
              tooltip: 'إلغاء تثبيت الرسالة',
              size: 40,
              iconSize: 18,
              iconColor: palette.textSecondary,
              onPressed: () {
                ChatHaptics.selection();
                onUnpinCurrent(current);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Floating scroll-to-bottom button displaying unread count when scrolled up.
class ChatUnreadScrollFab extends StatelessWidget {
  const ChatUnreadScrollFab({
    super.key,
    required this.visible,
    required this.unreadCount,
    required this.onPressed,
  });

  final bool visible;
  final int unreadCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);

    return AnimatedSlide(
      duration: reduced ? Duration.zero : ChatMotion.fast,
      curve: ChatMotion.standardCurve,
      offset: visible ? Offset.zero : const Offset(0, 0.35),
      child: AnimatedScale(
        duration: reduced ? Duration.zero : ChatMotion.fast,
        curve: ChatMotion.standardCurve,
        scale: visible ? 1.0 : 0.88,
        child: AnimatedOpacity(
          duration: reduced ? Duration.zero : ChatMotion.fast,
          opacity: visible ? 1.0 : 0.0,
          child: IgnorePointer(
            ignoring: !visible,
            child: Semantics(
              button: true,
              label: unreadCount > 0
                  ? 'الانتقال لأحدث الرسائل، $unreadCount غير مقروءة'
                  : 'الانتقال لأحدث الرسائل',
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.surfaceRaised,
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.outline),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.alphaFactor(0.24),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ChatIconButton(
                      icon: Icons.keyboard_arrow_down_rounded,
                      tooltip: 'أحدث الرسائل',
                      onPressed: () {
                        ChatHaptics.selection();
                        onPressed();
                      },
                    ),
                  ),
                  if (unreadCount > 0)
                    PositionedDirectional(
                      top: -5,
                      end: -2,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: palette.unreadBadgeBg,
                          borderRadius: BorderRadius.circular(ChatRadii.pill),
                          border: Border.all(color: palette.canvas, width: 1.5),
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          style: ChatTypography.counter.copyWith(
                            color: palette.unreadBadgeFg,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
