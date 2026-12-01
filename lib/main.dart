import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/app_bootstrap.dart';
import 'core/theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait (this is a 9:16 creator tool)
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);

  // Edge-to-edge with transparent status bar
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
    overlays: SystemUiOverlay.values,
  );
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      // Aurora background #0B0F14 (was Colors.black).
      systemNavigationBarColor: AuroraColors.dark.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Bootstrap the app (initializes all services)
  final container = await AppBootstrap().compose();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CreatorStudioApp(),
    ),
  );
}
