library;

import 'dart:io';

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

import '../../post/screens/gallery_screen.dart';
import '../navigation/studio_import.dart';
import '../theme/studio_colors.dart';

/// كاميرا الاستوديو الحقيقية: تصوير فيديو وصور، قلب الكاميرا، فلاش،
/// وبعد الالتقاط يُفتح المحرر الاحترافي بالملف الملتقط.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  bool _permissionsChecked = false;
  bool _permissionsOk = false;
  bool _handling = false;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final result = await [Permission.camera, Permission.microphone].request();
    if (!mounted) return;
    setState(() {
      _permissionsChecked = true;
      _permissionsOk = result[Permission.camera]?.isGranted ?? false;
    });
  }

  Future<StudioImport> _buildImport(String path, bool isVideo) async {
    if (!isVideo) {
      return StudioImport(path: path, isVideo: false);
    }
    final controller = VideoPlayerController.file(File(path));
    try {
      await controller.initialize();
      final size = controller.value.size;
      final us = controller.value.duration.inMicroseconds;
      return StudioImport(
        path: path,
        isVideo: true,
        durationUs: us > 0 ? us : 5000000,
        width: size.width > 0 ? size.width.toInt() : 1080,
        height: size.height > 0 ? size.height.toInt() : 1920,
      );
    } catch (_) {
      return StudioImport(path: path, isVideo: true);
    } finally {
      await controller.dispose();
    }
  }

  Future<void> _openEditor(String path, bool isVideo) async {
    if (_handling) return;
    _handling = true;
    try {
      final data = await _buildImport(path, isVideo);
      if (!mounted) return;
      await context.push('/editor', extra: data);
    } finally {
      _handling = false;
    }
  }

  void _onCapture(MediaCapture event) {
    if (event.status != MediaCaptureStatus.success) return;
    event.captureRequest.when(
      single: (single) {
        final path = single.file?.path;
        if (path != null) _openEditor(path, event.isVideo);
      },
      multiple: (multiple) {
        final files = multiple.fileBySensor.values;
        final path = files.isNotEmpty ? files.first?.path : null;
        if (path != null) _openEditor(path, event.isVideo);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: !_permissionsChecked
          ? const Center(child: CircularProgressIndicator())
          : !_permissionsOk
              ? _PermissionDenied(
                  onRetry: _requestPermissions,
                  onClose: () => context.pop(),
                )
              : Stack(
                  children: [
                    Positioned.fill(
                      child: CameraAwesomeBuilder.awesome(
                        saveConfig: SaveConfig.photoAndVideo(
                          initialCaptureMode: CaptureMode.video,
                        ),
                        sensorConfig: SensorConfig.single(
                          sensor: Sensor.position(SensorPosition.back),
                          aspectRatio: CameraAspectRatios.ratio_16_9,
                        ),
                        enablePhysicalButton: true,
                        onMediaCaptureEvent: _onCapture,
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _RoundIcon(
                              icon: Icons.close,
                              onTap: () => context.pop(),
                            ),
                            _RoundIcon(
                              icon: Icons.photo_library_outlined,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const GalleryScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}

class _PermissionDenied extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onClose;
  const _PermissionDenied({required this.onRetry, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off, color: Colors.white54, size: 64),
              const SizedBox(height: 16),
              const Text(
                'نحتاج إذن الكاميرا لتصوير الفيديو',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: StudioColors.accent,
                    foregroundColor: Colors.black),
                onPressed: onRetry,
                child: const Text('إعادة المحاولة'),
              ),
              TextButton(
                onPressed: () => openAppSettings(),
                child: const Text('فتح الإعدادات'),
              ),
              TextButton(onPressed: onClose, child: const Text('إغلاق')),
            ],
          ),
        ),
      ),
    );
  }
}
