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
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _posts = generateMockRizePosts());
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
                  Text(
                    'Following',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: colors.accent,
                onRefresh: _refresh,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: _posts.length,
                  itemBuilder: (context, index) => RizePostCard(
                    key: ValueKey(_posts[index].id),
                    post: _posts[index],
                    onUpdate: _updatePost,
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
