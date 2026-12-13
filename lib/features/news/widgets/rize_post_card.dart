import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:setrise/core/theme/aurora.dart';

import '../theme/app_colors.dart';
import '../models/rize_post_model.dart';
import '../../comment/screens/comments_screen.dart';
import '../../shar/screens/share_sheet.dart';
import '../../user/screens/user_preview_sheet.dart';
import '../screens/media_viewer_screen.dart';
import '../../comment/models/comment_model.dart';
import '../../shar/models/share_data.dart';

class RizePostCard extends StatelessWidget {
  final RizePostModel post;
  final ValueChanged<RizePostModel> onUpdate;

  const RizePostCard({
    super.key,
    required this.post,
    required this.onUpdate,
  });

  void _openComments(BuildContext context, NewsAuroraPalette colors) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CommentsScreen(
          contextId: post.id,
          contextName: post.username,
          accent: colors.accent,
          contextType: CommentContextType.post,
        ),
      ),
    );
  }

  void _openShare(BuildContext context, NewsAuroraPalette colors) {
    ShareSheet.show(
      context,
      data: ShareData(
        id: post.id,
        title: post.userName,
        subtitle: post.text,
        accentColor: colors.accent,
        // No public Rize permalink has been deployed yet.
      ),
    );
  }

  void _openUserPreview(BuildContext context, NewsAuroraPalette colors) {
    showUserPreviewSheet(
      context,
      userId: post.userId,
      userName: post.userName,
      username: post.username,
      bio: 'Rize creator',
      followers: 1200,
      following: 300,
      postsCount: 45,
      accent: colors.accent,
    );
  }

  void _openMediaViewer(BuildContext context, int initialIndex) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: MediaQuery.of(context).disableAnimations
            ? Duration.zero
            : AuroraMotion.emphasized,
        reverseTransitionDuration: MediaQuery.of(context).disableAnimations
            ? Duration.zero
            : AuroraMotion.emphasized,
        pageBuilder: (_, __, ___) => MediaViewerScreen(
          mediaUrls: post.mediaUrls,
          initialIndex: initialIndex,
          heroTag: 'rize_${post.id}',
        ),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: AuroraMotion.emphasizedCurve,
          );
          return FadeTransition(
            opacity: curved,
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = NewsAuroraPalette.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final displayName = post.userName.trim().isEmpty ? 'SetRise user' : post.userName.trim();
    final initial = displayName.substring(0, 1).toUpperCase();
    final avatar = post.userAvatar?.trim();
    final avatarUrl = avatar != null &&
        (avatar.startsWith('https://') || avatar.startsWith('http://'));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        border: Border(bottom: BorderSide(color: colors.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: 'Open $displayName profile',
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _openUserPreview(context, colors),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: colors.textHint.withOpacity(0.16),
                child: avatarUrl
                    ? ClipOval(
                        child: Image.network(
                          avatar!,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _AvatarInitial(
                            initial: initial,
                            color: colors.textPrimary,
                          ),
                        ),
                      )
                    : Text(
                        avatar?.isNotEmpty == true ? avatar! : initial,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: InkWell(
                        onTap: () => _openUserPreview(context, colors),
                        borderRadius: BorderRadius.circular(4),
                        child: Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        post.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _timeAgo(post.createdAt),
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  post.text,
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 15,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                if (post.mediaUrls.isNotEmpty && post.mediaType != null)
                  _RizeMediaPreview(
                    post: post,
                    colors: colors,
                    reduceMotion: reduceMotion,
                    onTap: () => _openMediaViewer(context, 0),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _ActionBtn(
                      icon: post.isLiked ? Icons.favorite : Icons.favorite_border,
                      label: _formatCount(post.likes),
                      color: post.isLiked ? colors.likeActive : colors.textSecondary,
                      active: post.isLiked,
                      semanticLabel: 'Like post',
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onUpdate(post.copyWith(
                          isLiked: !post.isLiked,
                          likes: post.isLiked
                              ? (post.likes - 1).clamp(0, 1 << 31).toInt()
                              : post.likes + 1,
                        ));
                      },
                    ),
                    const SizedBox(width: 8),
                    _ActionBtn(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: _formatCount(post.comments),
                      color: colors.textSecondary,
                      semanticLabel: 'Open comments',
                      onTap: () => _openComments(context, colors),
                    ),
                    const SizedBox(width: 8),
                    _ActionBtn(
                      icon: Icons.repeat_rounded,
                      label: _formatCount(post.shares),
                      color: colors.repost,
                      semanticLabel: 'Share post',
                      onTap: () => _openShare(context, colors),
                    ),
                    const Spacer(),
                    _ActionBtn(
                      icon: post.isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      label: '',
                      color: post.isBookmarked
                          ? colors.saveActive
                          : colors.textSecondary,
                      active: post.isBookmarked,
                      semanticLabel: post.isBookmarked
                          ? 'Remove bookmark'
                          : 'Save post',
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onUpdate(post.copyWith(isBookmarked: !post.isBookmarked));
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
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

  String _formatCount(int count) {
    if (count <= 0) return '';
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '$count';
  }
}

class _AvatarInitial extends StatelessWidget {
  const _AvatarInitial({required this.initial, required this.color});

  final String initial;
  final Color color;

  @override
  Widget build(BuildContext context) => Center(
        child: Text(
          initial,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      );
}

class _RizeMediaPreview extends StatelessWidget {
  const _RizeMediaPreview({
    required this.post,
    required this.colors,
    required this.reduceMotion,
    required this.onTap,
  });

  final RizePostModel post;
  final NewsAuroraPalette colors;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (post.mediaType == RizeMediaType.audio) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.graphic_eq_rounded, color: colors.accent, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Audio attachment',
                style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600),
              ),
            ),
            Icon(Icons.headphones_rounded, color: colors.textSecondary),
          ],
        ),
      );
    }

    final url = post.mediaUrls.first;
    return Semantics(
      button: true,
      label: 'Open post media',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.border),
              ),
              child: Hero(
                tag: 'rize_${post.id}_0',
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                    if (wasSynchronouslyLoaded) return child;
                    return AnimatedOpacity(
                      opacity: frame == null ? 0 : 1,
                      duration: reduceMotion ? Duration.zero : AuroraMotion.imageCrossfade,
                      curve: Curves.easeOut,
                      child: child,
                    );
                  },
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    if (reduceMotion) {
                      return ColoredBox(
                        color: colors.surface,
                        child: Center(
                          child: Icon(Icons.image_outlined,
                              color: colors.textSecondary, size: 24),
                        ),
                      );
                    }
                    return ColoredBox(
                      color: colors.surface,
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.accent,
                            value: progress.expectedTotalBytes == null
                                ? null
                                : progress.expectedTotalBytes! > 0
                                ? progress.cumulativeBytesLoaded /
                                    progress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => ColoredBox(
                    color: colors.surface,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.broken_image_outlined,
                              color: colors.textSecondary, size: 34),
                          const SizedBox(height: 6),
                          Text('Media unavailable',
                              style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.semanticLabel,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedScale(
                    scale: active ? 1.10 : 1,
                    duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
                    curve: AuroraMotion.microCurve,
                    child: Icon(icon, color: color, size: 20),
                  ),
                  if (label.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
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
