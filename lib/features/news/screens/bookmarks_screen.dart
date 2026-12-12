import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_rize_posts.dart';
import '../widgets/rize_post_card.dart';
import '../models/rize_post_model.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  late List<RizePostModel> _bookmarkedPosts;

  @override
  void initState() {
    super.initState();
    _bookmarkedPosts = generateMockRizePosts().where((post) => post.isBookmarked).toList();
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
                    'Bookmarks',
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
              child: _bookmarkedPosts.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 92),
                        Icon(Icons.bookmark_border_rounded,
                            color: colors.textHint, size: 48),
                        const SizedBox(height: 12),
                        Center(
                          child: Text(
                            'No bookmarks yet',
                            style: TextStyle(color: colors.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: Text(
                            'Posts you save will appear here.',
                            style: TextStyle(color: colors.textHint, fontSize: 12),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: _bookmarkedPosts.length,
                      itemBuilder: (context, index) => RizePostCard(
                        key: ValueKey(_bookmarkedPosts[index].id),
                        post: _bookmarkedPosts[index],
                        onUpdate: (updated) {
                          setState(() {
                            final currentIndex = _bookmarkedPosts
                                .indexWhere((post) => post.id == updated.id);
                            if (currentIndex < 0) return;
                            if (!updated.isBookmarked) {
                              _bookmarkedPosts.removeAt(currentIndex);
                            } else {
                              _bookmarkedPosts[currentIndex] = updated;
                            }
                          });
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
