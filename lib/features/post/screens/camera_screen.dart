import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:imgly_editor/imgly_editor.dart' as imgly;

import '../data/filters_data.dart';
import '../services/imgly_config.dart';
import '../theme/app_colors.dart';
import '../widgets/music_picker_sheet.dart';
import 'editor_screen.dart';
import 'gallery_screen.dart';
import 'publish_screen.dart';

/// TikTok-style capture screen: flip, flash, duration modes, record button,
/// gallery shortcut. Video goes to the IMG.LY editor, then to publish.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _Mode {
  final String label;
  final int maxSeconds; // 0 = photo
  const _Mode(this.label, this.maxSeconds);
}

class _CameraScreenState extends State<CameraScreen> {
  static const _modes = [
    _Mode('صورة', 0),
    _Mode('15 ث', 15),
    _Mode('60 ث', 60),
    _Mode('10 د', 600),
  ];

  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _cameraIndex = 0;
  int _modeIndex = 1;
  bool _flash = false;
  bool _recording = false;
  bool _busy = false;
  String? _error;
  int _elapsed = 0;
  Timer? _timer;
  String? _music;

  _Mode get _mode => _modes[_modeIndex];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _error = 'لا توجد كاميرا في هذا الجهاز');
        return;
      }
      final back = _cameras.indexWhere(
          (c) => c.lensDirection == CameraLensDirection.back);
      _cameraIndex = back >= 0 ? back : 0;
      await _start(_cameras[_cameraIndex]);
    } catch (e) {
      if (mounted) setState(() => _error = 'تعذر فتح الكاميرا: $e');
    }
  }

  Future<void> _start(CameraDescription desc) async {
    final old = _controller;
    final c = CameraController(desc, ResolutionPreset.high, enableAudio: true);
    if (mounted) setState(() => _controller = null);
    await old?.dispose();
    try {
      await c.initialize();
      if (_flash) await c.setFlashMode(FlashMode.torch);
    } catch (e) {
      await c.dispose();
      if (mounted) setState(() => _error = 'تعذر فتح الكاميرا: $e');
      return;
    }
    if (!mounted) {
      await c.dispose();
      return;
    }
    setState(() {
      _controller = c;
      _error = null;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _flip() async {
    if (_cameras.length < 2 || _recording || _busy) return;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _start(_cameras[_cameraIndex]);
  }

  Future<void> _toggleFlash() async {
    final c = _controller;
    if (c == null) return;
    final next = !_flash;
    try {
      await c.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      setState(() => _flash = next);
    } catch (_) {}
  }

  Future<void> _onShutter() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized || _busy) return;
    HapticFeedback.mediumImpact();
    if (_mode.maxSeconds == 0) {
      _busy = true;
      try {
        final f = await c.takePicture();
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => EditorScreen(
              mediaPath: f.path,
              isVideo: false,
              initialMusic: _music,
            ),
          ),
        );
      } catch (e) {
        _toast('تعذر التقاط الصورة: $e');
      } finally {
        _busy = false;
      }
      return;
    }
    if (_recording) {
      await _stopRecording();
    } else {
      try {
        await c.startVideoRecording();
        _elapsed = 0;
        _timer = Timer.periodic(const Duration(seconds: 1), (t) {
          _elapsed++;
          if (mounted) setState(() {});
          if (_elapsed >= _mode.maxSeconds) _stopRecording();
        });
        setState(() => _recording = true);
      } catch (e) {
        _toast('تعذر بدء التسجيل: $e');
      }
    }
  }

  Future<void> _stopRecording() async {
    final c = _controller;
    if (c == null || !_recording || _busy) return;
    _busy = true;
    _timer?.cancel();
    try {
      final f = await c.stopVideoRecording();
      if (mounted) setState(() => _recording = false);
      await _editAndPublish(f.path);
    } catch (e) {
      if (mounted) setState(() => _recording = false);
      _toast('تعذر إنهاء التسجيل: $e');
    } finally {
      _busy = false;
    }
  }

  /// Recorded video -> IMG.LY editor -> publish screen.
  Future<void> _editAndPublish(String path) async {
    try {
      final result = await imgly.IMGLYEditor.openEditor(
        source: imgly.Source.fromVideo(Uri.file(path).toString()),
        preset: imgly.EditorPreset.video,
        settings: ImglyConfig.settings(),
      );
      if (!mounted) return;
      final artifact = result?.artifact;
      if (artifact == null) return;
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
            musicTrack: _music,
          ),
        ),
      );
    } catch (e) {
      _toast('Video Studio failed to open: $e');
    }
  }

  void _pickMusic() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MusicPickerSheet(
        onTrackSelected: (name) {
          Navigator.pop(context);
          setState(() => _music = name);
        },
      ),
    );
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _fmt(int s) =>
      '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  Widget _preview() {
    final c = _controller;
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white)),
        ),
      );
    }
    if (c == null || !c.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    final size = c.value.previewSize;
    if (size == null) return CameraPreview(c);
    return ClipRect(
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.height,
            height: size.width,
            child: CameraPreview(c),
          ),
        ),
      ),
    );
  }

  Widget _sideButton(IconData icon, String label, VoidCallback onTap,
      {bool active = false}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Icon(icon,
                color: active ? PostColors.accent : Colors.white, size: 28),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    color: active ? PostColors.accent : Colors.white,
                    fontSize: 11)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _preview(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child:
                        const Icon(Icons.close, color: Colors.white, size: 30),
                  ),
                  const Spacer(),
                  if (_recording)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: PostColors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(_fmt(_elapsed),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                    )
                  else
                    GestureDetector(
                      onTap: _pickMusic,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.music_note,
                                color: Colors.white, size: 18),
                            const SizedBox(width: 6),
                            Text(_music ?? 'إضافة صوت',
                                style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  const Spacer(),
                  const SizedBox(width: 30),
                ],
              ),
            ),
          ),
          // Side tools
          Positioned(
            left: 12,
            top: 0,
            bottom: 0,
            child: SafeArea(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _sideButton(Icons.flip_camera_android, 'قلب', _flip),
                    _sideButton(
                      _flash ? Icons.flash_on : Icons.flash_off,
                      'فلاش',
                      _toggleFlash,
                      active: _flash,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bottom controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_recording)
                    SizedBox(
                      height: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _modes.length; i++)
                            GestureDetector(
                              onTap: () => setState(() => _modeIndex = i),
                              child: Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: i == _modeIndex
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _modes[i].label,
                                  style: TextStyle(
                                    color: i == _modeIndex
                                        ? Colors.black
                                        : Colors.white70,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      GestureDetector(
                        onTap: _recording
                            ? null
                            : () => Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => GalleryScreen(
                                        initialMusic: _music),
                                  ),
                                ),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white54),
                          ),
                          child: const Icon(Icons.photo_library_rounded,
                              color: Colors.white),
                        ),
                      ),
                      GestureDetector(
                        onTap: _onShutter,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 80,
                          height: 80,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: _recording
                                    ? PostColors.red
                                    : Colors.white,
                                width: 4),
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            decoration: BoxDecoration(
                              color: _recording
                                  ? PostColors.red
                                  : Colors.white,
                              borderRadius:
                                  BorderRadius.circular(_recording ? 14 : 40),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
