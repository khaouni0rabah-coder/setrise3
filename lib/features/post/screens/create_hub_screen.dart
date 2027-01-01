import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../live/screens/live_home_with_nav.dart';
import '../data/filters_data.dart';
import '../../studio/tencent/navigation/tencent_routes.dart';
import 'gallery_screen.dart';
import 'my_posts_screen.dart';
import 'publish_screen.dart';
import 'text_rize_screen.dart';
import '../widgets/music_picker_sheet.dart';

class CreateHubScreen extends StatelessWidget {
  const CreateHubScreen({super.key});

  /// Opens the Tencent editor and, when a video was exported, continues to the
  /// normal publish screen. Nothing else in the post flow is changed.
  Future<void> _openTencentStudio(BuildContext context) async {
    final result = await TencentRoutes.openStudio(context);
    if (result == null || !context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PublishScreen(
          mediaPath: result.videoPath,
          isVideo: true,
          filter: availableFilters.first,
          filterIntensity: 1.0,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PostColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: PostColors.textPrimary, size: 28),
                  ),
                  const Spacer(),
                  const Text(
                    'New Post',
                    style: TextStyle(
                      color: PostColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 28), // balance
                ],
              ),
              const SizedBox(height: 32),
              // Grid of options
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                  children: [
                    _OptionCard(
                      icon: Icons.video_library_rounded,
                      label: 'My Posts',
                      color: Colors.amberAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyPostsScreen()),
                      ),
                    ),
                    _OptionCard(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      color: Colors.blueAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GalleryScreen()),
                      ),
                    ),
                    _OptionCard(
                      icon: Icons.edit_rounded,
                      label: 'Text Rize',
                      color: Colors.greenAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TextRizeScreen()),
                      ),
                    ),
                    _OptionCard(
                      icon: Icons.shopping_bag_rounded,
                      label: 'Product',
                      color: Colors.orangeAccent,
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('وسم المنتج متاح من شاشة التحرير قريباً')),
                      ),
                    ),
                    _OptionCard(
                      icon: Icons.live_tv_rounded,
                      label: 'Go Live',
                      color: Colors.red,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LiveHomeWithNav()),
                      ),
                    ),
                    _OptionCard(
                      icon: Icons.music_note_rounded,
                      label: 'Sound',
                      color: Colors.purpleAccent,
                      onTap: () => showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (_) => MusicPickerSheet(
                          onTrackSelected: (name) => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => GalleryScreen(initialMusic: name)),
                          ),
                        ),
                      ),
                    ),
                    _OptionCard(
                      icon: Icons.movie_creation_rounded,
                      label: 'Tencent Studio',
                      color: Colors.tealAccent,
                      onTap: () => _openTencentStudio(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _OptionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
