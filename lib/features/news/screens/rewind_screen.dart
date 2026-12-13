import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_rize_rewind.dart';
import '../widgets/rize_post_card.dart';
import '../models/rize_post_model.dart';

class RewindScreen extends StatefulWidget {
  const RewindScreen({super.key});

  @override
  State<RewindScreen> createState() => _RewindScreenState();
}

class _RewindScreenState extends State<RewindScreen> {
  late final List<RizePostModel> _posts = List<RizePostModel>.from(mockRewind.topPosts);

  void _updatePost(RizePostModel updatedPost) {
    final index = _posts.indexWhere((post) => post.id == updatedPost.id);
    if (index < 0 || !mounted) return;
    setState(() => _posts[index] = updatedPost);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NewsColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios, color: NewsColors.textPrimary, size: 20),
                  ),
                  const SizedBox(width: 8),
                  const Text('Your Weekly Rewind', style: TextStyle(color: NewsColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'ملخص أسبوعي ببيانات تجريبية؛ تفاعلات الإعجاب والحفظ محلية لهذه الشاشة فقط.',
                style: TextStyle(color: NewsColors.textSecondary, height: 1.4),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [NewsColors.accent.withOpacity(0.2), NewsColors.surface]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 10),
                        Text('${mockRewind.totalLikes} likes this week',
                            style: const TextStyle(color: NewsColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 18)),
                        Text('${mockRewind.newFollowers} new followers',
                            style: const TextStyle(color: NewsColors.textSecondary, fontSize: 14)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Your Top Posts', style: TextStyle(color: NewsColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 18)),
                  ..._posts.map((post) => RizePostCard(post: post, onUpdate: _updatePost)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
