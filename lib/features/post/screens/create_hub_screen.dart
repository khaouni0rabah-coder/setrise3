import 'package:flutter/material.dart';
import 'package:imgly_editor/imgly_editor.dart';
import '../theme/app_colors.dart';
import '../services/imgly_config.dart';
import '../../live/screens/live_home_with_nav.dart';
import 'camera_screen.dart';
import 'gallery_screen.dart';
import 'my_posts_screen.dart';
import 'text_rize_screen.dart';
import '../widgets/music_picker_sheet.dart';

class CreateHubScreen extends StatelessWidget {
  const CreateHubScreen({super.key});

  /// Opens the IMG.LY CreativeEditor (CE.SDK) video editor.
  ///
  /// A null license runs the SDK in evaluation mode with a watermark;
  /// replace it with the commercial license before publishing.
  Future<void> _openStudio(BuildContext context) async {
    try {
      final result = await IMGLYEditor.openEditor(
        preset: EditorPreset.video,
        settings: ImglyConfig.settings(),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result == null
                ? 'Video Studio closed without exporting'
                : 'Video Studio export finished',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video Studio failed to open: $e')),
      );
    }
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
                      icon: Icons.videocam_rounded,
                      label: 'Camera',
                      color: Colors.pinkAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CameraScreen()),
                      ),
                    ),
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
                      label: 'Video Studio',
                      color: Colors.tealAccent,
                      onTap: () => _openStudio(context),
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
