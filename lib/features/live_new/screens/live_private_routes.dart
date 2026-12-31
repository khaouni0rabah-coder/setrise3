import 'package:go_router/go_router.dart';
import 'live_private_directory_screen.dart';
import 'live_private_setup_screen.dart';

/// ادمجها في راوترك الحالي.
final livePrivateRoutes = <RouteBase>[
  GoRoute(path: '/live-new/private', builder: (_, __) => const LivePrivateDirectoryScreen()),
  GoRoute(path: '/live-new/private/setup', builder: (_, __) => const LivePrivateSetupScreen()),
];
