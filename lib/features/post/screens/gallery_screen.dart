import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../theme/app_colors.dart';
import 'editor_screen.dart';

/// معرض حقيقي (صور وفيديوهات الهاتف) مثل انستغرام وتيك توك.
class GalleryScreen extends StatefulWidget {
  final String? initialMusic;
  const GalleryScreen({super.key, this.initialMusic});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<AssetEntity> _assets = [];
  bool _loading = true;
  bool _denied = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final perm = await PhotoManager.requestPermissionExtend();
      if (!perm.hasAccess) {
        if (mounted) setState(() { _denied = true; _loading = false; });
        return;
      }
      final albums = await PhotoManager.getAssetPathList(
        onlyAll: true,
        type: RequestType.common,
      );
      if (albums.isEmpty) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final items = await albums.first.getAssetListPaged(page: 0, size: 150);
      if (mounted) setState(() { _assets = items; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _denied = true; _loading = false; });
    }
  }

  String _fmt(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _select(AssetEntity asset) async {
    final file = await asset.file;
    if (file == null || !mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          mediaPath: file.path,
          isVideo: asset.type == AssetType.video,
          initialMusic: widget.initialMusic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PostColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, color: PostColors.textPrimary, size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'المعرض',
                    style: TextStyle(color: PostColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  if (widget.initialMusic != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: PostColors.accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text('🎵 ${widget.initialMusic}',
                          style: const TextStyle(color: PostColors.accent, fontSize: 12)),
                    ),
                ],
              ),
            ),
            const Divider(color: PostColors.textSecondary, height: 1),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: PostColors.accent));
    }
    if (_denied) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, color: PostColors.textSecondary, size: 48),
            const SizedBox(height: 12),
            const Text('نحتاج إذن الوصول إلى الصور والفيديوهات',
                style: TextStyle(color: PostColors.textPrimary)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: PhotoManager.openSetting,
              child: const Text('فتح الإعدادات'),
            ),
          ],
        ),
      );
    }
    if (_assets.isEmpty) {
      return const Center(
        child: Text('لا توجد صور أو فيديوهات', style: TextStyle(color: PostColors.textSecondary)),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: _assets.length,
      itemBuilder: (context, index) {
        final asset = _assets[index];
        return GestureDetector(
          onTap: () => _select(asset),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FutureBuilder<Uint8List?>(
                future: asset.thumbnailDataWithSize(const ThumbnailSize(250, 250)),
                builder: (_, snap) {
                  final data = snap.data;
                  if (data == null) return Container(color: PostColors.surface);
                  return Image.memory(data, fit: BoxFit.cover, gaplessPlayback: true);
                },
              ),
              if (asset.type == AssetType.video)
                Positioned(
                  bottom: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.play_arrow, color: Colors.white, size: 14),
                        const SizedBox(width: 2),
                        Text(_fmt(asset.duration), style: const TextStyle(color: Colors.white, fontSize: 10)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
