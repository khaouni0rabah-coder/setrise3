import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../theme/app_colors.dart';
import 'package:imgly_editor/imgly_editor.dart' as imgly;
import '../data/filters_data.dart';
import '../services/imgly_config.dart';
import 'publish_screen.dart';
import 'editor_screen.dart';

/// معرض حقيقي بتصميم انستغرام/تيك توك: معاينة كبيرة، تبويبات، ألبومات، تحميل متدرّج.
class GalleryScreen extends StatefulWidget {
  final String? initialMusic;
  const GalleryScreen({super.key, this.initialMusic});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  static const int _pageSize = 60;

  final ScrollController _scroll = ScrollController();
  List<AssetPathEntity> _albums = [];
  AssetPathEntity? _album;
  List<AssetEntity> _assets = [];
  AssetEntity? _selected;

  RequestType _type = RequestType.common;
  int _page = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  bool _denied = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _init();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      final perm = await PhotoManager.requestPermissionExtend();
      if (!perm.hasAccess) {
        if (mounted) setState(() { _denied = true; _loading = false; });
        return;
      }
      await _loadAlbums();
    } catch (_) {
      if (mounted) setState(() { _denied = true; _loading = false; });
    }
  }

  Future<void> _loadAlbums({String? keepAlbumId}) async {
    setState(() => _loading = true);
    final albums = await PhotoManager.getAssetPathList(type: _type);
    AssetPathEntity? current;
    if (albums.isNotEmpty) {
      current = albums.firstWhere(
        (a) => a.id == keepAlbumId,
        orElse: () => albums.firstWhere((a) => a.isAll, orElse: () => albums.first),
      );
    }
    _albums = albums;
    _album = current;
    await _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    if (_album == null) {
      if (mounted) setState(() { _assets = []; _selected = null; _loading = false; });
      return;
    }
    _page = 0;
    _hasMore = true;
    final items = await _album!.getAssetListPaged(page: 0, size: _pageSize);
    if (!mounted) return;
    setState(() {
      _assets = items;
      _selected = items.isNotEmpty ? items.first : null;
      _hasMore = items.length == _pageSize;
      _loading = false;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _onScroll() {
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 600) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _album == null) return;
    _loadingMore = true;
    final next = _page + 1;
    final items = await _album!.getAssetListPaged(page: next, size: _pageSize);
    if (!mounted) return;
    setState(() {
      _page = next;
      _assets = [..._assets, ...items];
      _hasMore = items.length == _pageSize;
    });
    _loadingMore = false;
  }

  void _setType(RequestType t) {
    if (t == _type) return;
    _type = t;
    _loadAlbums(keepAlbumId: _album?.id);
  }

  String _fmt(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String _albumName(AssetPathEntity a) {
    if (a.isAll) return 'الكل';
    return a.name;
  }

  Future<void> _pickAlbum() async {
    final chosen = await showModalBottomSheet<AssetPathEntity>(
      context: context,
      backgroundColor: PostColors.surface,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.6),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final a in _albums)
                ListTile(
                  leading: const Icon(Icons.photo_album_outlined, color: PostColors.accent),
                  title: Text(_albumName(a), style: const TextStyle(color: PostColors.textPrimary)),
                  trailing: FutureBuilder<int>(
                    future: a.assetCountAsync,
                    builder: (_, s) => Text('${s.data ?? ''}',
                        style: const TextStyle(color: PostColors.textSecondary)),
                  ),
                  selected: a.id == _album?.id,
                  onTap: () => Navigator.pop(ctx, a),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null || chosen.id == _album?.id) return;
    setState(() { _album = chosen; _loading = true; });
    await _loadFirstPage();
  }

  Future<void> _next() async {
    final asset = _selected;
    if (asset == null) return;
    final file = await asset.file;
    if (file == null || !mounted) return;
    if (asset.type == AssetType.video) {
      await _editVideoWithImgly(file.path);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(
          mediaPath: file.path,
          isVideo: false,
          initialMusic: widget.initialMusic,
        ),
      ),
    );
  }

  /// Video: gallery -> IMG.LY editor -> publish screen.
  Future<void> _editVideoWithImgly(String path) async {
    try {
      final result = await imgly.IMGLYEditor.openEditor(
        source: imgly.Source.fromVideo(Uri.file(path).toString()),
        preset: imgly.EditorPreset.video,
        settings: ImglyConfig.settings(),
      );
      if (!mounted) return;
      final artifact = result?.artifact;
      if (artifact == null) return; // closed without exporting
      final uri = Uri.tryParse(artifact);
      final exported =
          (uri != null && uri.scheme == 'file') ? uri.toFilePath() : artifact;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PublishScreen(
            mediaPath: exported,
            isVideo: true,
            filter: availableFilters.first,
            filterIntensity: 0,
            musicTrack: widget.initialMusic,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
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
        child: Column(
          children: [
            _topBar(),
            if (!_denied && _selected != null) _preview(),
            if (!_denied) _tabs(),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _topBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, color: PostColors.textPrimary, size: 28),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _albums.isEmpty ? null : _pickAlbum,
              child: Row(
                children: [
                  Text(
                    _album == null ? 'المعرض' : _albumName(_album!),
                    style: const TextStyle(
                        color: PostColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const Icon(Icons.keyboard_arrow_down, color: PostColors.textPrimary),
                ],
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _selected == null ? null : _next,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _selected == null ? Colors.white24 : PostColors.accent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('التالي',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      );

  Widget _preview() {
    final asset = _selected!;
    return AspectRatio(
      aspectRatio: 1.25,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: Colors.black),
          FutureBuilder<Uint8List?>(
            key: ValueKey(asset.id),
            future: asset.thumbnailDataWithSize(const ThumbnailSize(900, 900)),
            builder: (_, snap) {
              final data = snap.data;
              if (data == null) {
                return const Center(child: CircularProgressIndicator(color: PostColors.accent));
              }
              return Image.memory(data, fit: BoxFit.contain, gaplessPlayback: true);
            },
          ),
          if (asset.type == AssetType.video)
            const Center(child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 56)),
          if (asset.type == AssetType.video)
            Positioned(
              bottom: 8,
              right: 8,
              child: _badge(_fmt(asset.duration)),
            ),
        ],
      ),
    );
  }

  Widget _badge(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10)),
      );

  Widget _tabs() {
    Widget chip(String label, RequestType t) {
      final on = _type == t;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: on,
          selectedColor: PostColors.accent,
          backgroundColor: PostColors.surface,
          labelStyle: TextStyle(color: on ? Colors.white : PostColors.textPrimary),
          onSelected: (_) => _setType(t),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          chip('الكل', RequestType.common),
          chip('فيديو', RequestType.video),
          chip('صور', RequestType.image),
          const Spacer(),
          if (widget.initialMusic != null)
            Text('🎵 ${widget.initialMusic}',
                style: const TextStyle(color: PostColors.accent, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _body() {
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
        child: Text('لا توجد عناصر', style: TextStyle(color: PostColors.textSecondary)),
      );
    }
    return GridView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: _assets.length,
      itemBuilder: (context, index) {
        final asset = _assets[index];
        final isSel = asset.id == _selected?.id;
        return GestureDetector(
          onTap: () => setState(() => _selected = asset),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FutureBuilder<Uint8List?>(
                future: asset.thumbnailDataWithSize(const ThumbnailSize(200, 200)),
                builder: (_, snap) {
                  final data = snap.data;
                  if (data == null) return Container(color: PostColors.surface);
                  return Image.memory(data, fit: BoxFit.cover, gaplessPlayback: true);
                },
              ),
              if (asset.type == AssetType.video)
                Positioned(bottom: 4, right: 4, child: _badge(_fmt(asset.duration))),
              if (isSel)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    border: Border.all(color: PostColors.accent, width: 3),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
