import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:setrise/core/theme/aurora.dart';

import '../theme/app_colors.dart';
import '../models/rize_post_model.dart';
import '../data/mock_rize_posts.dart';
import '../data/trending_hashtags.dart';
import '../utils/rize_post_filters.dart';
import 'rize_post_card.dart';
import 'create_rize_screen.dart';

class RizeFeedScreen extends StatefulWidget {
  const RizeFeedScreen({super.key});

  @override
  State<RizeFeedScreen> createState() => _RizeFeedScreenState();
}

class _RizeFeedScreenState extends State<RizeFeedScreen> {
  late List<RizePostModel> _posts;
  String? _selectedHashtag;

  @override
  void initState() {
    super.initState();
    _posts = generateMockRizePosts();
  }

  void _updatePost(RizePostModel updatedPost) {
    final index = _posts.indexWhere((post) => post.id == updatedPost.id);
    if (index == -1 || !mounted) return;
    setState(() => _posts[index] = updatedPost);
  }

  void _toggleHashtag(String hashtag) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedHashtag = _selectedHashtag == hashtag ? null : hashtag;
    });
  }

  Future<void> _refreshFeed() async {
    // This source is still mock-backed; the refresh keeps the existing local
    // refresh behavior and must be replaced when the Rize API is connected.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _posts = generateMockRizePosts());
  }

  @override
  Widget build(BuildContext context) {
    final colors = NewsAuroraPalette.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final visiblePosts = filterRizePostsByHashtag(_posts, _selectedHashtag);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 10),
              child: Row(
                children: [
                  Text(
                    'Rize',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Create a Rize post',
                    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CreateRizeScreen()),
                      );
                    },
                    icon: Icon(Icons.add_rounded, color: colors.brand, size: 27),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
                itemCount: trendingHashtags.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final hashtag = trendingHashtags[index];
                  final selected = _selectedHashtag == hashtag;
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: 'Filter Rize posts by $hashtag',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _toggleHashtag(hashtag),
                        borderRadius: BorderRadius.circular(22),
                        child: AnimatedContainer(
                          duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
                          curve: AuroraMotion.microCurve,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: selected
                                ? colors.brand.withOpacity(0.13)
                                : colors.surface,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: selected ? colors.brand : colors.border,
                              width: selected ? 1.2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (selected) ...[
                                Icon(Icons.check_rounded, size: 14, color: colors.brand),
                                const SizedBox(width: 5),
                              ],
                              Text(
                                hashtag,
                                style: TextStyle(
                                  color: selected ? colors.brand : colors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Divider(height: 1, color: colors.divider),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : AuroraMotion.standard,
                switchInCurve: AuroraMotion.standardCurve,
                switchOutCurve: AuroraMotion.standardCurve,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: child,
                ),
                child: RefreshIndicator(
                  key: ValueKey(_selectedHashtag ?? 'all-rize-posts'),
                  color: colors.accent,
                  onRefresh: _refreshFeed,
                  child: visiblePosts.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 90),
                            Icon(Icons.tag_rounded, size: 42, color: colors.textHint),
                            const SizedBox(height: 12),
                            Center(
                              child: Text(
                                'No posts for ${_selectedHashtag ?? 'this filter'} yet',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: colors.textSecondary),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: TextButton.icon(
                                onPressed: () => setState(() => _selectedHashtag = null),
                                icon: const Icon(Icons.filter_alt_off_rounded),
                                label: const Text('Clear filter'),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: visiblePosts.length,
                          itemBuilder: (context, index) => RizePostCard(
                            key: ValueKey(visiblePosts[index].id),
                            post: visiblePosts[index],
                            onUpdate: _updatePost,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
