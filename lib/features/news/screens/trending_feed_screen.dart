import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:setrise/core/theme/aurora.dart';

import '../theme/app_colors.dart';
import '../data/trending_topics.dart';
import '../data/mock_rize_posts.dart';
import '../widgets/rize_post_card.dart';
import '../models/rize_post_model.dart';
import '../utils/rize_post_filters.dart';

class TrendingFeedScreen extends StatefulWidget {
  const TrendingFeedScreen({super.key});

  @override
  State<TrendingFeedScreen> createState() => _TrendingFeedScreenState();
}

class _TrendingFeedScreenState extends State<TrendingFeedScreen> {
  late List<RizePostModel> _posts;
  String? _selectedTopic;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _posts = generateMockRizePosts();
  }

  void _updatePost(RizePostModel updated) {
    final index = _posts.indexWhere((post) => post.id == updated.id);
    if (index < 0 || !mounted) return;
    setState(() => _posts[index] = updated);
  }

  void _selectTopic(String? hashtag) {
    HapticFeedback.selectionClick();
    setState(() => _selectedTopic = _selectedTopic == hashtag ? null : hashtag);
  }

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    // This feed is currently mock-backed. Keep the refresh local until the
    // Rize API is connected; do not present this as a server refresh.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() {
      _posts = generateMockRizePosts();
      _isRefreshing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = NewsAuroraPalette.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final visiblePosts = filterRizePostsByHashtag(_posts, _selectedTopic);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Go back',
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Trending', style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        )),
                        Text('Topics people are talking about', style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 11,
                        )),
                      ],
                    ),
                  ),
                  if (_selectedTopic != null)
                    TextButton(
                      onPressed: () => _selectTopic(_selectedTopic),
                      child: const Text('Clear filter'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: colors.accent,
                onRefresh: _refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    _buildTrendingTopics(colors, reduceMotion),
                    Divider(color: colors.divider, height: 1),
                    if (_selectedTopic != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 2),
                        child: Row(
                          children: [
                            Icon(Icons.tag_rounded, color: colors.brand, size: 17),
                            const SizedBox(width: 6),
                            Text(
                              _selectedTopic!,
                              style: TextStyle(color: colors.brand, fontWeight: FontWeight.w700),
                            ),
                            const Spacer(),
                            Text(
                              '${visiblePosts.length} posts',
                              style: TextStyle(color: colors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    if (visiblePosts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 54),
                        child: Column(
                          children: [
                            Icon(Icons.tag_rounded, color: colors.textHint, size: 42),
                            const SizedBox(height: 12),
                            Text(
                              'No posts for this topic yet',
                              style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try another trending topic.',
                              style: TextStyle(color: colors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    else
                      ...visiblePosts.map((post) => RizePostCard(
                            key: ValueKey(post.id),
                            post: post,
                            onUpdate: _updatePost,
                          )),
                    if (_isRefreshing)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Center(
                          child: Text('Updating preview…', style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 11,
                          )),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingTopics(NewsAuroraPalette colors, bool reduceMotion) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trending topics',
            style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            'Tap a topic to filter the posts below.',
            style: TextStyle(color: colors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 12),
          ...trendingTopics.map((topic) {
            final selected = topic.hashtag != null && topic.hashtag == _selectedTopic;
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: topic.hashtag == null ? null : () => _selectTopic(topic.hashtag),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
                    curve: AuroraMotion.microCurve,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: selected ? colors.brand.withOpacity(0.08) : colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: selected ? colors.brand : colors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(topic.title, style: TextStyle(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              )),
                              const SizedBox(height: 4),
                              Text('${_formatNumber(topic.postsCount)} posts', style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 12,
                              )),
                            ],
                          ),
                        ),
                        if (topic.hashtag != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: selected ? colors.brand.withOpacity(0.15) : colors.accent.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(topic.hashtag!, style: TextStyle(
                              color: selected ? colors.brand : colors.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            )),
                          ),
                        const SizedBox(width: 8),
                        Icon(
                          selected ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                          color: selected ? colors.brand : colors.textHint,
                          size: 19,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatNumber(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '$count';
  }
}
