import 'package:go_router/go_router.dart';
import 'live_discovery_screen.dart';
import 'live_feed_screen.dart';
import 'live_lobby_screen.dart';
import 'live_private_routes.dart';
import 'live_room_screen.dart';

final liveRoutes = <RouteBase>[
  GoRoute(path: '/live-new', builder: (_, __) => const LiveDiscoveryScreen()),
  GoRoute(path: '/live-new/feed', builder: (_, st) => LiveFeedScreen(
      category: st.uri.queryParameters['cat'] ?? 'المميزات',
      initialId: st.uri.queryParameters['id'] ?? '')),
  GoRoute(path: '/live-new/lobby', builder: (_, __) => const LiveLobbyScreen()),
  GoRoute(path: '/live-new/room', builder: (_, __) => const LiveRoomScreen()),
  ...livePrivateRoutes,
];
