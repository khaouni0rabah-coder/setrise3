library;

import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/studio_colors.dart';
import '../widgets/studio_button.dart';

class CameraScreen extends ConsumerWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: StudioColors.canvas,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: CameraAwesomeBuilder.awesome(
                saveConfig: SaveConfig.video(),
                onMediaTap: (media) {
                  context.push('/editor');
                },
                sensorConfig: SensorConfig.single(
                  sensor: Sensor.position(SensorPosition.back),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(StudioSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StudioButton(
                      icon: Icons.close,
                      label: '',
                      variant: StudioButtonVariant.secondary,
                      onPressed: () => context.pop(),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: StudioSpacing.md,
                          vertical: StudioSpacing.sm),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius:
                            BorderRadius.circular(StudioRadius.pill),
                      ),
                      child: const Text('9:16',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ),
                    StudioButton(
                      icon: Icons.flash_off,
                      label: '',
                      variant: StudioButtonVariant.secondary,
                      onPressed: () => FeatureNotice.unavailable(context, 'الفلاش اليدوي'),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(StudioSpacing.xl,
                    StudioSpacing.lg, StudioSpacing.xl, StudioSpacing.xxxl),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.5)
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    StudioButton(
                      icon: Icons.photo_library,
                      label: '',
                      variant: StudioButtonVariant.secondary,
                      onPressed: () => context.push('/editor'),
                    ),
                    StudioButton(
                      icon: Icons.flip_camera_ios,
                      label: '',
                      variant: StudioButtonVariant.secondary,
                      onPressed: () => FeatureNotice.unavailable(context, 'تبديل الكاميرا اليدوي'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

