// lib/features/chat/screens/widgets/message_bubble.dart
//
// Aurora UI v4.0 — Message Thread / Bubbles (spec section 12).
//
// Asymmetric, Claude-style: only the current user's messages get a
// visible bubble (surfaceVariant + 10% primary overlay); the other
// person's messages are plain text on the background, no bubble at all.
// No solid primary bubble — Aurora's primary is light silver and would
// read as a stark white block.
//
// This file previously imported `package:creator_studio/.../chat_models.dart`
// and used `ChatMessage` / `MessageType` / `MessageStatus` — none of
// which exist in this repo (see AURORA.md, error #3). It now uses the
// real model: `Message` / `MsgType` / `MsgStatus` / `Reaction` from
// `../../models/models.dart`. Widget names and callback signatures are
// kept: MessageBubble, DaySeparator, onReply / onLongPress / onReact.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_effects.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/message_bubble.dart' as aurora;
import '../../models/models.dart';

// ── Day Separator ─────────────────────────────────────────

class DaySeparator extends StatelessWidget {
  final DateTime date;
  const DaySeparator({super.key, required this.date});

  String get _label {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'أمس';
    if (diff < 7) {
      const days = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
      return days[date.weekday % 7];
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(children: [
        Expanded(child: Divider(color: colors.divider)),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            _label,
            style: AuroraTextStyles.caption.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Divider(color: colors.divider)),
      ]),
    );
  }
}

// ── Message Bubble ────────────────────────────────────────

class MessageBubble extends StatefulWidget {
  final Message message;
  final Function(Message) onReply;
  final Function(Message) onLongPress;
  final Function(Message, String) onReact;

  const MessageBubble({
    super.key,
    required this.message,
    required this.onReply,
    required this.onLongPress,
    required this.onReact,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  double _dragOffset = 0;
  bool _replyTriggered = false;

  @override
  void initState() {
    super.initState();
    // Passive content mount (spec 3.1): 250ms fade 0 -> 1 +
    // translateY 4px -> 0, easeOutCubic. Never scale/bounce.
    _ctrl = AnimationController(
      vsync: this,
      duration: AuroraMotion.passiveMount,
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: AuroraMotion.passiveMountCurve),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 4 / 100),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _ctrl, curve: AuroraMotion.passiveMountCurve),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final msg = widget.message;
    final isMe = msg.isMe;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: GestureDetector(
          onLongPress: () => widget.onLongPress(msg),
          onHorizontalDragUpdate: (d) {
            // Swipe-to-reply gesture (kept from the previous design).
            if (isMe && d.delta.dx < 0) {
              setState(() => _dragOffset = (_dragOffset + d.delta.dx).clamp(-60.0, 0.0));
            } else if (!isMe && d.delta.dx > 0) {
              setState(() => _dragOffset = (_dragOffset + d.delta.dx).clamp(0.0, 60.0));
            }
            if (_dragOffset.abs() >= 55 && !_replyTriggered) {
              _replyTriggered = true;
              // Swipe threshold crossed: light impact, fired once.
              AuroraHaptics.light();
              widget.onReply(msg);
            }
          },
          onHorizontalDragEnd: (_) =>
              setState(() { _dragOffset = 0; _replyTriggered = false; }),
          child: Transform.translate(
            offset: Offset(_dragOffset, 0),
            child: Padding(
              padding: EdgeInsets.only(
                left: isMe ? 60 : 12,
                right: isMe ? 12 : 60,
                top: 2,
                bottom: 2,
              ),
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  _BubbleContent(
                    message: msg,
                    onReact: (e) => widget.onReact(msg, e),
                  ),
                  if (msg.reactions.isNotEmpty)
                    _ReactionsRow(
                      reactions: msg.reactions,
                      isMe: isMe,
                      onTap: (e) => widget.onReact(msg, e),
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

// ── Bubble Content (Aurora asymmetric) ─────────────────────

class _BubbleContent extends StatelessWidget {
  final Message message;
  final Function(String) onReact;
  const _BubbleContent({required this.message, required this.onReact});

  String _timeText(DateTime createdAt) {
    final h = createdAt.hour.toString().padLeft(2, '0');
    final m = createdAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    final msg = message;
    final isMe = msg.isMe;

    // Text messages use the canonical Aurora bubble.
    if (msg.type == MsgType.text) {
      return aurora.AuroraMessageBubble(
        message: aurora.AuroraThreadMessage(
          isOwn: isMe,
          text: msg.text,
          isDeleted: msg.isDeleted,
          isStarred: msg.isStarred,
          isRead: msg.status == MsgStatus.read,
          replyPreview: msg.replyTo?.text,
        ),
        showTimestamp: false,
        timestamp: _timeText(msg.createdAt),
      );
    }

    // Image / video / audio / file / location / sticker: same asymmetric
    // container rules (own = quiet tinted bubble, other = no bubble),
    // with the type-specific body inside.
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(isMe ? 18 : 4),
      bottomRight: Radius.circular(isMe ? 4 : 18),
    );
    final bubbleColor = isMe
        ? (Theme.of(context).brightness == Brightness.dark
            // surfaceVariant #1A2230 + 10% primary overlay = #2E3643.
            ? const Color(0xFF2E3643)
            : colors.primary.withOpacity(0.10))
        : Colors.transparent;

    final body = _buildBody(context, isMe, colors);

    final content = isMe
        ? Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration:
                BoxDecoration(color: bubbleColor, borderRadius: radius),
            child: body,
          )
        : body;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.78,
      ),
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          content,
          // Read receipts: "Seen" caption, text alone, no checkmark.
          if (isMe && msg.status == MsgStatus.read)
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
    );
  }

  Widget _buildBody(
    BuildContext context,
    bool isMe,
    AuroraColorTokens colors,
  ) {
    switch (message.type) {
      case MsgType.image:
      case MsgType.video:
        return AuroraMediaPlaceholder(message: message, isMe: isMe);
      case MsgType.audio:
        return _AudioWidget(message: message, isMe: isMe);
      case MsgType.file:
        return _FileWidget(message: message, isMe: isMe);
      case MsgType.location:
        return _LocationWidget(message: message, isMe: isMe);
      case MsgType.sticker:
        return Text(message.text ?? '😊',
            style: const TextStyle(fontSize: 64));
      default:
        return const SizedBox.shrink();
    }
  }
}

// ── Media placeholder ─────────────────────────────────────
//
// The real Message model has no image provider (only mediaEmoji), so
// image/video messages render a placeholder inside the Aurora bubble
// until real attachments are wired. Kept for API compat with the old
// bubble; the Gallery 240px cap applies once providers exist.

class AuroraMediaPlaceholder extends StatelessWidget {
  const AuroraMediaPlaceholder({
    super.key,
    required this.message,
    required this.isMe,
  });

  final Message message;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    return Container(
      width: 220,
      height: 200,
      color: colors.surfaceVariant,
      child: Center(
        child: Text(
          message.mediaEmoji ?? '🖼️',
          style: const TextStyle(fontSize: 60),
        ),
      ),
    );
  }
}

// ── Audio Widget ──────────────────────────────────────────

class _AudioWidget extends StatelessWidget {
  final Message message;
  final bool isMe;
  const _AudioWidget({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    final color = colors.secondary;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(CupertinoIcons.play_fill, color: color, size: 22),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 28,
              child: Row(
                children: List.generate(
                  25,
                  (i) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      height: (i % 5 + 1) * 4.0,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Text(
              '${message.audioDuration ?? 0}s',
              style: AuroraTextStyles.caption.copyWith(
                color: color.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}

// ── File Widget ───────────────────────────────────────────

class _FileWidget extends StatelessWidget {
  final Message message;
  final bool isMe;
  const _FileWidget({required this.message, required this.isMe});

  String _fmtSize(int? bytes) {
    if (bytes == null) return '';
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    final color = colors.secondary;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            message.fileExt?.toUpperCase() ?? 'FILE',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.fileName ?? 'File',
              style: AuroraTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              _fmtSize(message.fileSize),
              style: AuroraTextStyles.caption.copyWith(
                color: color.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}

// ── Location Widget ───────────────────────────────────────

class _LocationWidget extends StatelessWidget {
  final Message message;
  final bool isMe;
  const _LocationWidget({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 220,
          height: 120,
          color: colors.surfaceVariant,
          child: const Center(
            child: Text('🗺️', style: TextStyle(fontSize: 48)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
          child: Row(children: [
            Icon(
              CupertinoIcons.location_fill,
              size: 13,
              color: colors.secondary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                message.locationName ?? 'Location',
                style: AuroraTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

// ── Reactions Row ─────────────────────────────────────────

class _ReactionsRow extends StatelessWidget {
  final List<Reaction> reactions;
  final bool isMe;
  final Function(String) onTap;
  const _ReactionsRow({
    required this.reactions,
    required this.isMe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    return Padding(
      padding: EdgeInsets.only(
        left: isMe ? 0 : 8,
        right: isMe ? 8 : 0,
        top: 3,
      ),
      child: Wrap(
        spacing: 4,
        children: reactions
            .map(
              (r) => GestureDetector(
                onTap: () {
                  AuroraHaptics.light();
                  onTap(r.emoji);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: r.mine
                        ? colors.secondary.withOpacity(0.15)
                        : colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: r.mine ? colors.secondary : colors.divider,
                      width: r.mine ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(r.emoji, style: const TextStyle(fontSize: 13)),
                      if (r.count > 1) ...[
                        const SizedBox(width: 3),
                        Text(
                          '${r.count}',
                          style: AuroraTextStyles.caption.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
