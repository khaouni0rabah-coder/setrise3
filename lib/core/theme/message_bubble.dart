/// Aurora UI v4.0 — Message Thread / Bubbles (spec section 12).
///
/// One pattern borrowed from Claude's chat interface: asymmetric bubbles,
/// where only one side of the conversation gets a visible bubble at all.
/// Calmer than the classic two-color bubble pattern (iMessage/WhatsApp),
/// and consistent with Aurora's purity principles (section 6).
///
/// Why not a solid primary-colored bubble: Aurora's primary is now a
/// broken white/silver. A solid fill in that color would read as a stark
/// white block against the dark background. A 10% tint keeps the same
/// signal (this is mine) without breaking the "nothing shouts" rule.
library;

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';
import 'gallery_widget.dart';

/// A single message in an Aurora thread.
class AuroraThreadMessage {
  const AuroraThreadMessage({
    required this.isOwn,
    this.text,
    this.images,
    this.isDeleted = false,
    this.isStarred = false,
    this.isRead = false,
    this.replyPreview,
  });

  /// True when sent by the current user.
  final bool isOwn;

  /// Plain text body (null for media-only messages).
  final String? text;

  /// Attached images — rendered with the Gallery at the 240px chat cap.
  final List<ImageProvider>? images;
  final bool isDeleted;
  final bool isStarred;
  final bool isRead;

  /// Short reply preview ("Name: quoted text") shown above the body.
  final String? replyPreview;
}

/// Aurora message bubble (spec section 12).
///
/// - Own messages: a quiet bubble — background = surfaceVariant + 10%
///   primary overlay, textPrimary, trailing-aligned.
/// - Other person's messages: no bubble at all — plain text directly on
///   the background, textPrimary, leading-aligned.
/// - Radius 18px squircle on three corners, 4px on the corner nearest
///   the timestamp/tail. Padding 14px horizontal, 10px vertical.
///   Max width 78% of the available thread width.
/// - Timestamp hidden by default; revealed below the group on tap
///   (handled by [AuroraMessageGroup]).
class AuroraMessageBubble extends StatelessWidget {
  const AuroraMessageBubble({
    super.key,
    required this.message,
    this.showTimestamp = false,
    this.timestamp,
    this.onLongPress,
    this.onTap,
  });

  final AuroraThreadMessage message;

  /// When true, the timestamp caption is shown below the bubble.
  final bool showTimestamp;
  final String? timestamp;
  final VoidCallback? onLongPress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    final isOwn = message.isOwn;
    final hasImages =
        message.images != null && message.images!.isNotEmpty;

    final bubble = _buildBubble(context, colors, isOwn, hasImages);

    return Align(
      alignment: isOwn ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: GestureDetector(
          onLongPress: onLongPress,
          onTap: onTap,
          child: Column(
            crossAxisAlignment:
                isOwn ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              bubble,
              if (showTimestamp && timestamp != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    timestamp!,
                    style: AuroraTextStyles.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              // Read receipts: a small "Seen" caption in textSecondary
              // below the last own-message bubble once read — text alone,
              // no checkmark icon needed.
              if (isOwn && message.isRead && !showTimestamp)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'Seen',
                    style: AuroraTextStyles.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBubble(
    BuildContext context,
    AuroraColorTokens colors,
    bool isOwn,
    bool hasImages,
  ) {
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isOwn ? 18 : 4),
      bottomRight: Radius.circular(isOwn ? 4 : 18),
    );

    // Own message: quiet bubble, surfaceVariant + 10% primary overlay.
    // Other person: no bubble at all — plain text on the background.
    // The 10% overlay is precomputed as a const-friendly blend:
    // surfaceVariant #1A2230 + 10% primary #E4E6EB = #2E3643 (dark).
    final bubbleColor = isOwn
        ? (Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF2E3643)
            : colors.primary.withOpacity(0.10))
        : Colors.transparent;

    final body = _buildBody(context, colors, isOwn, hasImages, radius);

    if (!isOwn) return body;

    return Container(
      padding: hasImages
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: radius,
      ),
      child: body,
    );
  }

  Widget _buildBody(
    BuildContext context,
    AuroraColorTokens colors,
    bool isOwn,
    bool hasImages,
    BorderRadius radius,
  ) {
    if (message.isDeleted) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.remove_circle_outline,
              size: 14,
              color: colors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              'This message was deleted',
              style: AuroraTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.replyPreview != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isOwn
                    ? Colors.white.withOpacity(0.15)
                    : colors.textPrimary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border(
                  left: BorderSide(color: colors.secondary, width: 3),
                ),
              ),
              child: Text(
                message.replyPreview!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraTextStyles.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ),
        if (hasImages)
          ClipRRect(
            borderRadius: radius,
            child: AuroraGallery(
              images: message.images!,
              context: AuroraGalleryContext.chat,
            ),
          ),
        if (message.text != null)
          Padding(
            padding: hasImages
                ? const EdgeInsets.fromLTRB(14, 10, 14, 10)
                : EdgeInsets.zero,
            child: Text(
              message.text!,
              style: AuroraTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
      ],
    );
  }
}

/// A group of consecutive messages from the same sender (spec 12.3).
///
/// Gap within a group: 4px. Gap between groups: 16px. Avatar (other
/// person only): 24px circle, shown once per group, bottom-aligned to
/// the group's last message. Timestamp hidden by default, revealed in
/// caption/textSecondary below the group on tap.
class AuroraMessageGroup extends StatefulWidget {
  const AuroraMessageGroup({
    super.key,
    required this.messages,
    this.avatar,
    this.timestamp,
  });

  final List<AuroraThreadMessage> messages;

  /// 24px avatar for the other person (null for own groups).
  final Widget? avatar;
  final String? timestamp;

  @override
  State<AuroraMessageGroup> createState() => _AuroraMessageGroupState();
}

class _AuroraMessageGroupState extends State<AuroraMessageGroup> {
  bool _showTimestamp = false;

  @override
  Widget build(BuildContext context) {
    final isOwn =
        widget.messages.isNotEmpty && widget.messages.first.isOwn;
    return Padding(
      padding: const EdgeInsets.only(bottom: AuroraSpacing.space16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isOwn && widget.avatar != null) ...[
            SizedBox(width: 24, height: 24, child: widget.avatar),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: isOwn
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < widget.messages.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == widget.messages.length - 1
                          ? 0
                          : AuroraSpacing.space4,
                    ),
                    child: AuroraMessageBubble(
                      message: widget.messages[i],
                      showTimestamp:
                          _showTimestamp && i == widget.messages.length - 1,
                      timestamp: widget.timestamp,
                      onTap: () => setState(
                        () => _showTimestamp = !_showTimestamp,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Typing indicator (spec section 12.4): three dots, no bubble around
/// them — plain dots at the leading edge. Each dot scales 1 -> 1.4 -> 1
/// over 900ms, offset by 150ms per dot, infinite loop while active.
/// Color: textSecondary.
class AuroraTypingIndicator extends StatefulWidget {
  const AuroraTypingIndicator({super.key});

  @override
  State<AuroraTypingIndicator> createState() =>
      _AuroraTypingIndicatorState();
}

class _AuroraTypingIndicatorState extends State<AuroraTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AuroraMotion.typingDot,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Each dot offset by 150ms (1/6 of the 900ms cycle).
            final phase = (_controller.value + i / 6) % 1.0;
            final scale = 1 + 0.4 * (phase < 0.5 ? phase * 2 : (1 - phase) * 2);
            return Transform.scale(
              scale: scale,
              child: Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.textSecondary,
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
