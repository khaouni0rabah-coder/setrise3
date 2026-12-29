import 'package:go_router/go_router.dart';
import 'live_lobby_screen.dart';
import 'live_room_screen.dart';

/// ادمجها في GoRouter الحالي שלך (المسارات اقتراحية؛ عدّلها لتطابق راوترك).
final liveRoutes = <RouteBase>[
  GoRoute(path: '/live-new/lobby', builder: (_, __) => const LiveLobbyScreen()),
  GoRoute(path: '/live-new/room', builder: (_, __) => const LiveRoomScreen()),
];
