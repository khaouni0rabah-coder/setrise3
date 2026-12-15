import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../models/comment_thread_node.dart';

typedef CommentThreadNodeCallback = void Function(CommentThreadNode node);
typedef CommentThreadProfileCallback =
    void Function(CommentThreadAuthor author);

const double _commentThreadRailWidth = 48;

/// Renders a comment tree with profile handles and L-shaped reply connectors.
///
/// This widget is presentation-only. Fetching, saving, liking, reporting,
/// pagination and permissions remain in the feature controller/repository.
class CommentThreadView extends StatelessWidget {
  const CommentThreadView({
    super.key,
    required this.comments,
    this.onLike,
    this.onReply,
    this.onOpenThread,
    this.onOpenProfile,
    this.onMore,
    this.onSave,
    this.onShare,
    this.onSwipeRight,
    this.onSwipeLeft,
    this.onLongPress,
    this.onLoadReplies,
    this.initialRepliesToShow = 3,
    this.emptyState,
  }) : assert(initialRepliesToShow > 0);

  final List<CommentThreadNode> comments;
  final CommentThreadNodeCallback? onLike;
  final CommentThreadNodeCallback? onReply;
  final CommentThreadNodeCallback? onOpenThread;
  final CommentThreadProfileCallback? onOpenProfile;
  final CommentThreadNodeCallback? onMore;
  final CommentThreadNodeCallback? onSave;
  final CommentThreadNodeCallback? onShare;
  final CommentThreadNodeCallback? onSwipeRight;
  final CommentThreadNodeCallback? onSwipeLeft;
  final CommentThreadNodeCallback? onLongPress;
  final CommentThreadNodeCallback? onLoadReplies;
  final int initialRepliesToShow;
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    if (comments.isEmpty) {
      return emptyState ??
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            child: Center(child: Text('No comments yet. Start the conversation.')),
          );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < comments.length; index++) ...[
          _CommentThreadNodeTile(
            key: ValueKey(comments[index].id),
            node: comments[index],
            isRoot: true,
            entranceIndex: index,
            initialRepliesToShow: initialRepliesToShow,
            onLike: onLike,
            onReply: onReply,
            onOpenThread: onOpenThread,
            onOpenProfile: onOpenProfile,
            onMore: onMore,
            onSave: onSave,
            onShare: onShare,
            onSwipeRight: onSwipeRight,
            onSwipeLeft: onSwipeLeft,
            onLongPress: onLongPress,
            onLoadReplies: onLoadReplies,
          ),
          if (index != comments.length - 1)
            const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _CommentThreadNodeTile extends StatefulWidget {
  const _CommentThreadNodeTile({
    super.key,
    required this.node,
    required this.isRoot,
    required this.entranceIndex,
    required this.initialRepliesToShow,
    required this.onLike,
    required this.onReply,
    required this.onOpenThread,
    required this.onOpenProfile,
    required this.onMore,
    required this.onSave,
    required this.onShare,
    required this.onSwipeRight,
    required this.onSwipeLeft,
    required this.onLongPress,
    required this.onLoadReplies,
  });

  final CommentThreadNode node;
  final bool isRoot;
  final int entranceIndex;
  final int initialRepliesToShow;
  final CommentThreadNodeCallback? onLike;
  final CommentThreadNodeCallback? onReply;
  final CommentThreadNodeCallback? onOpenThread;
  final CommentThreadProfileCallback? onOpenProfile;
  final CommentThreadNodeCallback? onMore;
  final CommentThreadNodeCallback? onSave;
  final CommentThreadNodeCallback? onShare;
  final CommentThreadNodeCallback? onSwipeRight;
  final CommentThreadNodeCallback? onSwipeLeft;
  final CommentThreadNodeCallback? onLongPress;
  final CommentThreadNodeCallback? onLoadReplies;

  @override
  State<_CommentThreadNodeTile> createState() =>
      _CommentThreadNodeTileState();
}

class _CommentThreadNodeTileState extends State<_CommentThreadNodeTile> {
  bool _showAllLoadedReplies = false;
  bool _isLongPressed = false;
  bool _hasEntered = false;
  Timer? _entranceTimer;
  bool _isHorizontalDragging = false;
  double _horizontalDragDelta = 0;

  static const double _replyAvatarSize = 36;
  static const double _replyAvatarLeft = 6;
  static const double _replyAvatarTop = 8;
  static const double _connectorCenterY =
      _replyAvatarTop + (_replyAvatarSize / 2);

  @override
  void initState() {
    super.initState();
    final delay = Duration(
      milliseconds: (widget.entranceIndex * 28).clamp(0, 168).toInt(),
    );
    if (delay == Duration.zero) {
      _hasEntered = true;
    } else {
      _entranceTimer = Timer(delay, () {
        if (mounted) setState(() => _hasEntered = true);
      });
    }
  }

  @override
  void dispose() {
    _entranceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final node = widget.node;
    final theme = Theme.of(context);
    final colors = AuroraColors.ofContext(context);

    // IntrinsicHeight lets the connector painter span the whole reply subtree.
    // Comment lists should still be paginated; do not mount an unlimited tree.
    final canSwipe = widget.onSwipeRight != null || widget.onSwipeLeft != null;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final dragProgress =
        (_horizontalDragDelta / 76).clamp(-1.0, 1.0).toDouble();
    // Swipe-right is Like, not Error; swipe-left opens More actions.
    final swipeColor = dragProgress >= 0 ? colors.like : colors.secondary;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final entranceDuration = reduceMotion
        ? Duration.zero
        : AuroraMotion.passiveMount;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPressStart: widget.onLongPress == null
          ? null
          : (_) {
              HapticFeedback.selectionClick();
              setState(() => _isLongPressed = true);
            },
      onLongPressEnd: widget.onLongPress == null
          ? null
          : (_) => setState(() => _isLongPressed = false),
      onLongPress: widget.onLongPress == null
          ? null
          : () => widget.onLongPress!(node),
      onHorizontalDragStart: canSwipe
          ? (_) => setState(() {
                _horizontalDragDelta = 0;
                _isHorizontalDragging = true;
              })
          : null,
      onHorizontalDragUpdate: canSwipe
          ? (details) => setState(() {
                _horizontalDragDelta =
                    (_horizontalDragDelta + details.delta.dx)
                        .clamp(-screenWidth * 0.22, screenWidth * 0.22)
                        .toDouble();
              })
          : null,
      onHorizontalDragEnd: canSwipe
          ? (details) {
              final delta = _horizontalDragDelta;
              final velocity = details.primaryVelocity ?? 0;
              final distance = delta.abs();
              setState(() {
                _horizontalDragDelta = 0;
                _isHorizontalDragging = false;
              });
              if (distance < 48 && velocity.abs() < 280) return;
              final swipeRight = distance >= 48 ? delta > 0 : velocity > 0;
              if (swipeRight) {
                widget.onSwipeRight?.call(node);
              } else {
                widget.onSwipeLeft?.call(node);
              }
            }
          : null,
      onHorizontalDragCancel: canSwipe
          ? () => setState(() {
                _horizontalDragDelta = 0;
                _isHorizontalDragging = false;
              })
          : null,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: swipeColor.withOpacity(dragProgress.abs() * 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Align(
                alignment: dragProgress >= 0
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Opacity(
                    opacity: dragProgress.abs(),
                    child: Icon(
                      dragProgress >= 0
                          ? Icons.favorite_rounded
                          : Icons.more_horiz_rounded,
                      color: swipeColor,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedSlide(
            offset: Offset(
              screenWidth <= 0 ? 0 : _horizontalDragDelta / screenWidth,
              0,
            ),
            duration: _isHorizontalDragging || reduceMotion
                ? Duration.zero
                : AuroraMotion.standard,
            curve: AuroraMotion.standardCurve,
            child: AnimatedScale(
              scale: _isLongPressed ? 1.018 : 1,
              duration: reduceMotion
                  ? Duration.zero
                  : AuroraMotion.micro,
              curve: AuroraMotion.microCurve,
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : AuroraMotion.micro,
                curve: AuroraMotion.microCurve,
                decoration: BoxDecoration(
                  color: _isLongPressed
                      ? colors.surfaceVariant.withOpacity(0.48)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _isLongPressed
                      ? [
                          BoxShadow(
                            color: colors.brandViolet.withOpacity(0.10),
                            blurRadius: 18,
                            spreadRadius: 1,
                          ),
                        ]
                      : const [],
                ),
                child: AnimatedOpacity(
                  opacity: _hasEntered || reduceMotion ? 1 : 0,
                  duration: entranceDuration,
                  curve: AuroraMotion.passiveMountCurve,
                  child: AnimatedSlide(
                    offset: _hasEntered || reduceMotion
                        ? Offset.zero
                        : const Offset(0, 0.035),
                    duration: entranceDuration,
                    curve: AuroraMotion.passiveMountCurve,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildLeading(context),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildHeader(context, theme),
                                  if (node.replyToUsername != null &&
                                      node.replyToUsername!.trim().isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    _buildReplyContext(theme),
                                  ],
                                  if (node.isDeleted)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 7),
                                      child: Text(
                                        'This comment was deleted',
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: colors.textSecondary,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    )
                                  else if (node.text.trim().isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 7),
                                      child: Text(
                                        node.text,
                                        textAlign: TextAlign.start,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          height: 1.45,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  if (!node.isDeleted) ...[
                                    const SizedBox(height: 7),
                                    _buildActions(),
                                  ],
                                  if (node.replies.isNotEmpty ||
                                      (node.effectiveReplyCount > 0 &&
                                          widget.onLoadReplies != null)) ...[
                                    const SizedBox(height: 5),
                                    Transform.translate(
                                      offset: const Offset(-24, 0),
                                      child: AnimatedSize(
                                        duration: reduceMotion
                                            ? Duration.zero
                                            : AuroraMotion.standard,
                                        curve: AuroraMotion.standardCurve,
                                        alignment: Alignment.topCenter,
                                        clipBehavior: Clip.hardEdge,
                                        child: _buildReplies(context),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeading(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final connectorColor = colors.divider.withOpacity(0.85);
    if (widget.isRoot) {
      final hasReplies =
          widget.node.effectiveReplyCount > 0 || widget.node.replies.isNotEmpty;
      return SizedBox(
        width: _commentThreadRailWidth,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: hasReplies ? 0 : 1, end: hasReplies ? 1 : 0),
          duration: reduceMotion ? Duration.zero : AuroraMotion.standard,
          curve: AuroraMotion.standardCurve,
          builder: (context, progress, child) => CustomPaint(
            painter: hasReplies
                ? _RootConnectorPainter(
                    color: connectorColor,
                    avatarCenterY: 28,
                    progress: progress,
                  )
                : null,
            child: child,
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.topCenter,
              child: _buildAvatar(context, size: 40),
            ),
          ),
        ),
      );
    }

    final hasReplies =
        widget.node.effectiveReplyCount > 0 || widget.node.replies.isNotEmpty;
    return SizedBox(
      width: _commentThreadRailWidth,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: reduceMotion ? Duration.zero : AuroraMotion.standard,
        curve: AuroraMotion.standardCurve,
        builder: (context, progress, child) => CustomPaint(
          painter: _ReplyConnectorPainter(
            color: connectorColor,
            hasReplies: hasReplies,
            avatarCenterY: _connectorCenterY,
            progress: progress,
          ),
          child: child,
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            left: _replyAvatarLeft,
            top: _replyAvatarTop,
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: _buildAvatar(context, size: _replyAvatarSize),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context, {required double size}) {
    final author = widget.node.author;
    final avatarUrl = author.avatarUrl?.trim();
    final hasImage = avatarUrl != null && avatarUrl.isNotEmpty;
    final fallback = author.displayName.trim().isNotEmpty
        ? String.fromCharCode(author.displayName.trim().runes.first).toUpperCase()
        : '?';
    final colors = AuroraColors.ofContext(context);

    Widget fallbackAvatar() {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
        ),
        child: Center(
          child: Text(
            fallback,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: widget.onOpenProfile != null,
      label: 'Open profile ${author.handle}',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: widget.onOpenProfile == null
              ? null
              : () => widget.onOpenProfile!(author),
          child: SizedBox(
            width: size,
            height: size,
            child: ClipOval(
              child: hasImage
                  ? Image.network(
                      avatarUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => fallbackAvatar(),
                    )
                  : fallbackAvatar(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme) {
    final author = widget.node.author;
    final handle = author.handle;
    final colors = AuroraColors.ofContext(context);
    final muted = colors.textSecondary;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 2,
      children: [
        InkWell(
          onTap: widget.onOpenProfile == null
              ? null
              : () => widget.onOpenProfile!(author),
          borderRadius: BorderRadius.circular(4),
          child: Text(
            author.displayName,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ),
        if (author.isVerified)
          Icon(
            Icons.verified_rounded,
            size: 14,
            color: colors.brandViolet,
            semanticLabel: 'Verified account',
          ),
        if (author.isContentOwner)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: colors.brandViolet.withOpacity(0.14),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              'Author',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.brandViolet,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (handle.isNotEmpty)
          Text(
            handle,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        Text('·', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
        Text(
          _timeAgo(widget.node.createdAt),
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
        if (widget.node.isEdited)
          Text(
            'Edited',
            style: theme.textTheme.labelSmall?.copyWith(color: muted),
          ),
      ],
    );
  }

  Widget _buildReplyContext(ThemeData theme) {
    final colors = AuroraColors.ofContext(context);
    final handle = widget.node.replyToUsername!.trim();
    final normalized = handle.startsWith('@') ? handle : '@$handle';
    return Row(
      children: [
        Icon(
          Icons.subdirectory_arrow_right_rounded,
          size: 13,
          color: colors.textSecondary,
        ),
        const SizedBox(width: 4),
        Text(
          'Replying to $normalized',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    final node = widget.node;
    final colors = AuroraColors.ofContext(context);
    final secondary = colors.textSecondary;
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _ThreadAction(
          icon: node.isLiked ? Icons.favorite_rounded : Icons.favorite_border,
          label: node.likeCount > 0 ? _formatCount(node.likeCount) : 'Like',
          color: node.isLiked ? colors.like : secondary,
          onTap: widget.onLike == null ? null : () => widget.onLike!(node),
        ),
        _ThreadAction(
          icon: Icons.reply_rounded,
          label: 'Reply',
          color: secondary,
          onTap: widget.onReply == null ? null : () => widget.onReply!(node),
        ),
        if (widget.onSave != null)
          _ThreadAction(
            icon: node.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            label: node.isSaved ? 'Saved' : 'Save',
            color: node.isSaved ? colors.brandViolet : secondary,
            onTap: () => widget.onSave!(node),
          ),
        if (widget.onShare != null)
          _ThreadAction(
            icon: Icons.share_outlined,
            label: 'Share',
            color: secondary,
            onTap: () => widget.onShare!(node),
          ),
        if (widget.onOpenThread != null && node.effectiveReplyCount > 0)
          _ThreadAction(
            icon: Icons.forum_outlined,
            label: 'View ${node.effectiveReplyCount} replies',
            color: secondary,
            onTap: () => widget.onOpenThread!(node),
          ),
        if (widget.onMore != null)
          _ThreadAction(
            icon: Icons.more_horiz_rounded,
            label: 'More',
            color: secondary,
            onTap: () => widget.onMore!(node),
          ),
      ],
    );
  }

  Widget _buildReplies(BuildContext context) {
    final node = widget.node;
    final replies = node.replies;
    final visibleCount = _showAllLoadedReplies
        ? replies.length
        : (replies.length < widget.initialRepliesToShow
            ? replies.length
            : widget.initialRepliesToShow);
    final hasHiddenLoadedReplies = visibleCount < replies.length;
    final hasUnloadedReplies = node.effectiveReplyCount > replies.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < visibleCount; index++)
          _CommentThreadNodeTile(
            key: ValueKey(replies[index].id),
            node: replies[index],
            isRoot: false,
            initialRepliesToShow: widget.initialRepliesToShow,
            onLike: widget.onLike,
            onReply: widget.onReply,
            onOpenThread: widget.onOpenThread,
            onOpenProfile: widget.onOpenProfile,
            onMore: widget.onMore,
            onSave: widget.onSave,
            onShare: widget.onShare,
            onSwipeRight: widget.onSwipeRight,
            onSwipeLeft: widget.onSwipeLeft,
            onLongPress: widget.onLongPress,
            onLoadReplies: widget.onLoadReplies,
            entranceIndex: index + 1,
          ),
        if (hasHiddenLoadedReplies || hasUnloadedReplies)
          Padding(
            padding: const EdgeInsets.only(left: 48, top: 2, bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  if (hasHiddenLoadedReplies) {
                    setState(() => _showAllLoadedReplies = true);
                  } else {
                    widget.onLoadReplies?.call(node);
                  }
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(
                  hasHiddenLoadedReplies
                      ? 'View ${replies.length - visibleCount} more replies'
                      : 'Load more replies',
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _timeAgo(DateTime date) {
    final difference = DateTime.now().difference(date);
    if (difference.isNegative || difference.inSeconds < 45) return 'now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m';
    if (difference.inHours < 24) return '${difference.inHours}h';
    if (difference.inDays < 7) return '${difference.inDays}d';
    if (difference.inDays < 365) return '${difference.inDays ~/ 7}w';
    return '${difference.inDays ~/ 365}y';
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '$count';
  }
}

class _ThreadAction extends StatelessWidget {
  const _ThreadAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
            switchInCurve: AuroraMotion.microCurve,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              icon,
              key: ValueKey(icon.codePoint),
              size: 15,
            ),
          ),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

/// Draws the vertical spine that starts at the root comment's avatar and
/// continues down through all reply branches.
class _RootConnectorPainter extends CustomPainter {
  const _RootConnectorPainter({
    required this.color,
    required this.avatarCenterY,
    required this.progress,
  });

  final Color color;
  final double avatarCenterY;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width / 2, avatarCenterY),
      Offset(
        size.width / 2,
        avatarCenterY + ((size.height - avatarCenterY) * progress),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _RootConnectorPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.avatarCenterY != avatarCenterY ||
      oldDelegate.progress != progress;
}

/// Paints an L-shaped branch from the parent's vertical spine into this
/// reply's profile photo. If this reply has children, its own spine continues
/// from the avatar centre to the bottom of the reply subtree.
class _ReplyConnectorPainter extends CustomPainter {
  const _ReplyConnectorPainter({
    required this.color,
    required this.hasReplies,
    required this.avatarCenterY,
    required this.progress,
  });

  final Color color;
  final bool hasReplies;
  final double avatarCenterY;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    const railX = 0.0;
    const elbowRadius = 6.0;
    const avatarCenterX = _commentThreadRailWidth / 2;
    final elbowStartY = avatarCenterY - elbowRadius;

    final branch = Path()
      ..moveTo(railX, 0)
      ..lineTo(railX, elbowStartY)
      ..quadraticBezierTo(
        railX,
        avatarCenterY,
        railX + elbowRadius,
        avatarCenterY,
      )
      ..lineTo(avatarCenterX, avatarCenterY);
    final branchMetrics = branch.computeMetrics();
    if (branchMetrics.isNotEmpty) {
      final metric = branchMetrics.first;
      canvas.drawPath(
        metric.extractPath(
          0,
          metric.length * progress.clamp(0.0, 1.0).toDouble(),
        ),
        paint,
      );
    }

    if (hasReplies) {
      canvas.drawLine(
        Offset(avatarCenterX, avatarCenterY),
        Offset(
          avatarCenterX,
          avatarCenterY + ((size.height - avatarCenterY) * progress),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ReplyConnectorPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.hasReplies != hasReplies ||
        oldDelegate.avatarCenterY != avatarCenterY ||
        oldDelegate.progress != progress;
  }
}
