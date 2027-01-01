import 'package:flutter/material.dart';

import '../services/local_post_service.dart';
import '../theme/app_colors.dart';
import 'local_post_viewer_screen.dart';

class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key});

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  late Future<List<LocalPost>> _future;

  @override
  void initState() {
    super.initState();
    _future = LocalPostService.instance.load();
  }

  void _reload() =>
      setState(() => _future = LocalPostService.instance.load());

  Future<void> _delete(LocalPost post) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المنشور؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف')),
        ],
      ),
    );
    if (ok != true) return;
    await LocalPostService.instance.remove(post.id);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PostColors.background,
      appBar: AppBar(
        backgroundColor: PostColors.background,
        foregroundColor: PostColors.textPrimary,
        title: const Text('منشوراتي'),
      ),
      body: FutureBuilder<List<LocalPost>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final posts = snap.data ?? [];
          if (posts.isEmpty) {
            return const Center(
              child: Text('ما فيه منشورات بعد',
                  style: TextStyle(color: PostColors.textSecondary)),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.6,
            ),
            itemCount: posts.length,
            itemBuilder: (context, i) {
              final post = posts[i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LocalPostViewerScreen(
                      mediaPath: post.path,
                      isVideo: post.isVideo,
                      caption: post.caption,
                      musicTrack: post.music,
                    ),
                  ),
                ),
                onLongPress: () => _delete(post),
                child: Container(
                  decoration: BoxDecoration(
                    color: PostColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        post.isVideo
                            ? Icons.play_circle_fill_rounded
                            : Icons.image_rounded,
                        color: PostColors.accent,
                        size: 36,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        post.caption.isEmpty ? '—' : post.caption,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: PostColors.textPrimary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
