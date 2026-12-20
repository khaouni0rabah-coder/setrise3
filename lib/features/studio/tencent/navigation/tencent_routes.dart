import 'package:flutter/material.dart';

import '../models/tencent_media_result.dart';
import '../screens/tencent_studio_screen.dart';

/// Navigation entry point of the Tencent editor. It does not touch the app's
/// router or the old studio, so the rest of SetRise is unaffected.
class TencentRoutes {
  const TencentRoutes._();

  static const String studioRouteName = 'tencent_studio';

  /// Opens the Tencent studio. Completes with the exported video, or null when
  /// the user left without exporting.
  static Future<TencentMediaResult?> openStudio(BuildContext context) {
    return Navigator.of(context).push<TencentMediaResult>(
      MaterialPageRoute<TencentMediaResult>(
        settings: const RouteSettings(name: studioRouteName),
        builder: (_) => const TencentStudioScreen(),
      ),
    );
  }
}
