import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import 'app_router.dart';

/// Root widget for the SetRise app.
///
/// Aurora UI v4.0: theme is no longer forced to dark — [AuroraTheme]
/// provides light + dark, and the mode (Dark / Light / System, default
/// System) comes from [auroraThemeModeProvider], persisted in
/// SharedPreferences and changeable from Settings > Appearance.
class CreatorStudioApp extends ConsumerWidget {
  const CreatorStudioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(auroraThemeModeProvider);

    return MaterialApp.router(
      title: 'SetRise',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AuroraTheme.light(),
      darkTheme: AuroraTheme.dark(),
      routerConfig: router,
    );
  }
}
