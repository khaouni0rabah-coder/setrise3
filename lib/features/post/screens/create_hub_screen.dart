import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import '../../live/screens/live_home_with_nav.dart';
import 'editor_screen.dart';
import 'gallery_screen.dart';
import 'text_rize_screen.dart';
import '../widgets/music_picker_sheet.dart';
// import 'gallery_screen.dart'; // لاحقًا
// import 'publish_screen.dart'; // عند اختيار منتج أو نص

class CreateHubScreen extends StatelessWidget {
  const CreateHubScreen({super.key});

  Future<void> _capture(BuildContext context, {required bool video}) async {
    final picker = ImagePicker();
    final XFile? f = video
        ? await picker.pickVideo(source: ImageSource.camera, maxDuration: const Duration(minutes: 3))
        : await picker.pickImage(source: ImageSource.camera);
    if (f == null || !context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(mediaPath: f.path, isVideo: video)),
    );
  }

  void _cameraChoice(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: PostColors.surface,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.videocam, color: PostColors.accent),
              title: const Text('تصوير فيديو', style: TextStyle(color: PostColors.textPrimary)),
              onTap: () { Navigator.pop(ctx); _capture(context, video: true); },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera, color: PostColors.accent),
              title: const Text('التقاط صورة', style: TextStyle(color: PostColors.textPrimary)),
              onTap: () { Navigator.pop(ctx); _capture(context, video: false); },
            ),
          ],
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
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      color: Colors.redAccent,
                      onTap: () => _cameraChoice(context),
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
