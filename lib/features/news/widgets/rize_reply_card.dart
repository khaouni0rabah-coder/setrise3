import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:setrise/core/theme/aurora.dart';

import '../theme/app_colors.dart';
import '../models/rize_reply_model.dart';
import '../../user/screens/user_preview_sheet.dart';

class RizeReplyCard extends StatefulWidget {
  final RizeReplyModel reply;
  final int depth;

  const RizeReplyCard({
    super.key,
    required this.reply,
    this.depth = 0,
  });

  @override
  State<RizeReplyCard> createState() => _RizeReplyCardState();
}

class _RizeReplyCardState extends State<RizeReplyCard> {
  void _toggleLike() {
    HapticFeedback.selectionClick();
    setState(() {
      if (widget.reply.isLiked) {
        widget.reply.isLiked = false;
        widget.reply.likes = (widget.reply.likes - 1).clamp(0, 1 << 31).toInt();
      } else {
        widget.reply.isLiked = true;
        widget.reply.likes += 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = NewsAuroraPalette.of(context);
    final displayName = widget.reply.userName.trim().isEmpty
        ? 'SetRise user'
        : widget.reply.userName.trim();
    final initial = displayName.substring(0, 1).toUpperCase();

    return Padding(
      padding: EdgeInsetsDirectional.only(start: widget.depth * 28.0),
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.divider)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              label: 'Open $displayName profile',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _openUser(context, colors),
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: colors.accent.withOpacity(0.12),
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: colors.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 2,
                    children: [
                      InkWell(
                        onTap: () => _openUser(context, colors),
                        borderRadius: BorderRadius.circular(4),
                        child: Text(
                          displayName,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Text(
                        widget.reply.username,
                        style: TextStyle(color: colors.textSecondary, fontSize: 11),
                      ),
                      Text(
                        _timeAgo(widget.reply.createdAt),
                        style: TextStyle(color: colors.textHint, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.reply.text,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _ReplyLikeButton(
                    isLiked: widget.reply.isLiked,
                    likes: widget.reply.likes,
                    color: widget.reply.isLiked ? colors.likeActive : colors.textSecondary,
                    onTap: _toggleLike,
                  ),
                  if (widget.reply.replies.isNotEmpty)
                    ...widget.reply.replies.map(
                      (reply) => RizeReplyCard(
                        key: ValueKey(reply.id),
                        reply: reply,
                        depth: widget.depth + 1,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openUser(BuildContext context, NewsAuroraPalette colors) {
    showUserPreviewSheet(
      context,
      userId: widget.reply.userId,
      userName: widget.reply.userName,
      username: widget.reply.username,
      accent: colors.accent,
    );
  }

  String _timeAgo(DateTime date) {
    final difference = DateTime.now().difference(date);
    if (difference.isNegative) return 'now';
    if (difference.inDays > 0) return '${difference.inDays}d';
    if (difference.inHours > 0) return '${difference.inHours}h';
    if (difference.inMinutes > 0) return '${difference.inMinutes}m';
    return 'now';
  }
}

class _ReplyLikeButton extends StatelessWidget {
  const _ReplyLikeButton({
    required this.isLiked,
    required this.likes,
    required this.color,
    required this.onTap,
  });

  final bool isLiked;
  final int likes;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      button: true,
      label: isLiked ? 'Unlike reply' : 'Like reply',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40, minWidth: 44),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 8, top: 4, bottom: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedScale(
                    scale: isLiked ? 1.10 : 1,
                    duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
                    child: Icon(
                      isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: color,
                      size: 16,
                    ),
                  ),
                  if (likes > 0) ...[
                    const SizedBox(width: 4),
                    Text(
                      '$likes',
                      style: TextStyle(color: color, fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
