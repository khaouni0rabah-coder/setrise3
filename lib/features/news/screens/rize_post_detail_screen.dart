import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../models/rize_post_model.dart';
import '../data/mock_rize_replies.dart';
import '../widgets/rize_reply_card.dart';
import '../../comment/screens/comments_screen.dart';
import '../../comment/models/comment_model.dart';

class RizePostDetailScreen extends StatelessWidget {
  final RizePostModel post;
  const RizePostDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final colors = NewsAuroraPalette.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final displayName = post.userName.trim().isEmpty ? 'SetRise user' : post.userName.trim();
    final initial = displayName.substring(0, 1).toUpperCase();

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, colors),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildOriginalPost(context, colors, displayName, initial, reduceMotion),
                  Divider(color: colors.divider, height: 24),
                  if (mockReplies.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'No replies yet',
                          style: TextStyle(color: colors.textSecondary),
                        ),
                      ),
                    )
                  else
                    ...mockReplies.map(
                      (reply) => RizeReplyCard(
                        key: ValueKey(reply.id),
                        reply: reply,
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, NewsAuroraPalette colors) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 12, 6),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Go back',
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
          ),
          const SizedBox(width: 4),
          Text(
            'Post',
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Open comments',
            onPressed: () => _openComments(context, colors),
            icon: Icon(Icons.chat_bubble_outline_rounded, color: colors.accent),
          ),
        ],
      ),
    );
  }

  Widget _buildOriginalPost(
    BuildContext context,
    NewsAuroraPalette colors,
    String displayName,
    String initial,
    bool reduceMotion,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colors.accent.withOpacity(0.12),
                child: Text(
                  initial,
                  style: TextStyle(color: colors.accent, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      post.username,
                      style: TextStyle(color: colors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            post.text,
            style: TextStyle(color: colors.textPrimary, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 12),
          if (post.mediaUrls.isNotEmpty && post.mediaType != RizeMediaType.audio)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 4 / 5,
                child: Image.network(
                  post.mediaUrls.first,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    if (reduceMotion) {
                      return ColoredBox(
                        color: colors.surface,
                        child: Center(
                          child: Icon(Icons.image_outlined,
                              color: colors.textSecondary, size: 26),
                        ),
                      );
                    }
                    return ColoredBox(
                      color: colors.surface,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.accent,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => ColoredBox(
                    color: colors.surface,
                    child: Center(
                      child: Icon(Icons.broken_image_outlined,
                          color: colors.textSecondary, size: 34),
                    ),
                  ),
                ),
              ),
            ),
          if (post.mediaType == RizeMediaType.audio)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.graphic_eq_rounded, color: colors.accent, size: 28),
                  const SizedBox(width: 10),
                  Text('Audio attachment', style: TextStyle(color: colors.textPrimary)),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.favorite_border_rounded, color: colors.textSecondary, size: 18),
              const SizedBox(width: 4),
              Text('${post.likes}', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
              const SizedBox(width: 20),
              InkWell(
                onTap: () => _openComments(context, colors),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded,
                          color: colors.textSecondary, size: 18),
                      const SizedBox(width: 4),
                      Text('${post.comments}',
                          style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Icon(Icons.repeat_rounded, color: colors.repost, size: 18),
            ],
          ),
        ],
      ),
    );
  }

  void _openComments(BuildContext context, NewsAuroraPalette colors) {
    Navigator.push(
      context,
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
}
