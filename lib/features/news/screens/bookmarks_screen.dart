import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';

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
    _bookmarkedPosts = generateMockRizePosts()
        .where((post) => post.isBookmarked)
        .toList();
  }

  void _updatePost(RizePostModel updated) {
    final currentIndex =
        _bookmarkedPosts.indexWhere((post) => post.id == updated.id);
    if (currentIndex < 0 || !mounted) return;
    setState(() {
      if (!updated.isBookmarked) {
        _bookmarkedPosts.removeAt(currentIndex);
      } else {
        _bookmarkedPosts[currentIndex] = updated;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = NewsAuroraPalette.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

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
                        Text('Bookmarks', style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        )),
                        Text('Posts you have saved', style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 11,
                        )),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: colors.brand.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${_bookmarkedPosts.length}', style: TextStyle(
                      color: colors.brand,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    )),
                  ),
                ],
              ),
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
                child: _bookmarkedPosts.isEmpty
                    ? _EmptyBookmarksState(
                        key: const ValueKey('empty-bookmarks'),
                        colors: colors,
                      )
                    : ListView.builder(
                        key: const ValueKey('saved-bookmarks'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _bookmarkedPosts.length,
                        itemBuilder: (context, index) => RizePostCard(
                          key: ValueKey(_bookmarkedPosts[index].id),
                          post: _bookmarkedPosts[index],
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

class _EmptyBookmarksState extends StatelessWidget {
  const _EmptyBookmarksState({super.key, required this.colors});

  final NewsAuroraPalette colors;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 92),
        Icon(Icons.bookmark_border_rounded, color: colors.textHint, size: 48),
        const SizedBox(height: 12),
        Text('No bookmarks yet', textAlign: TextAlign.center, style: TextStyle(
          color: colors.textPrimary,
          fontWeight: FontWeight.w700,
        )),
        const SizedBox(height: 6),
        Text('Posts you save will appear here.', textAlign: TextAlign.center, style: TextStyle(
          color: colors.textSecondary,
          fontSize: 12,
        )),
      ],
    );
  }
}
