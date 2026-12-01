import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/studio/navigation/studio_router.dart';
import '../features/studio/theme/studio_theme_provider.dart';

/// Root widget for the Creator Studio app.
///
/// Aurora UI v4.0: theme is no longer forced to dark — [AuroraTheme]
/// provides light + dark, and the mode (Dark / Light / System, default
/// System) comes from [studioThemeModeProvider], persisted in
/// SharedPreferences and changeable from Settings > Appearance.
class CreatorStudioApp extends ConsumerWidget {
  const CreatorStudioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(studioRouterProvider);
    final themeMode = ref.watch(studioThemeModeProvider);

    return MaterialApp.router(
      title: 'Creator Studio',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AuroraTheme.light(),
      darkTheme: AuroraTheme.dark(),
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.noScaling,
            padding: EdgeInsets.zero,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
