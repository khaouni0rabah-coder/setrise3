import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../data/mock_rize_posts.dart';
import '../widgets/rize_post_card.dart';
import '../models/rize_post_model.dart';

class FollowingFeedScreen extends StatefulWidget {
  const FollowingFeedScreen({super.key});

  @override
  State<FollowingFeedScreen> createState() => _FollowingFeedScreenState();
}

class _FollowingFeedScreenState extends State<FollowingFeedScreen> {
  late List<RizePostModel> _posts;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _posts = generateMockRizePosts().take(5).toList();
  }

  void _updatePost(RizePostModel updated) {
    final index = _posts.indexWhere((post) => post.id == updated.id);
    if (index < 0 || !mounted) return;
    setState(() => _posts[index] = updated);
  }

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    // This feed is backed by local preview data until the following API is wired.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() {
      _posts = generateMockRizePosts().take(5).toList();
      _isRefreshing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = NewsAuroraPalette.of(context);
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
                        Text('Following', style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        )),
                        Text('Posts from your selected creators', style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 11,
                        )),
                      ],
                    ),
                  ),
                  Tooltip(
                    message: 'Preview data — following service is not connected',
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: colors.warning.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.warning.withOpacity(0.28)),
                      ),
                      child: Text('PREVIEW', style: TextStyle(
                        color: colors.warning,
                        fontSize: 9,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w800,
                      )),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: colors.accent,
                onRefresh: _refresh,
                child: _posts.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 90),
                          Icon(Icons.people_outline_rounded, color: colors.textHint, size: 44),
                          const SizedBox(height: 12),
                          Text('No posts yet', textAlign: TextAlign.center, style: TextStyle(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          )),
                          const SizedBox(height: 5),
                          Text('Follow creators to see their posts here.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _posts.length + (_isRefreshing ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == _posts.length) {
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: Center(
                                child: Text('Updating preview…', style: TextStyle(
                                  color: colors.textSecondary,
                                  fontSize: 11,
                                )),
                              ),
                            );
                          }
                          return RizePostCard(
                            key: ValueKey(_posts[index].id),
                            post: _posts[index],
                            onUpdate: _updatePost,
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
