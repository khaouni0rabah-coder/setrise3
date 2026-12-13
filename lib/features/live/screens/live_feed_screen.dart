import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../models/live_room_model.dart';
import '../data/mock_live_rooms.dart';
import '../widgets/swipe_card.dart';
import 'live_room_screen.dart';
import 'schedule_live_screen.dart';
import 'map_discovery_screen.dart';

class LiveFeedScreen extends StatefulWidget {
  const LiveFeedScreen({super.key});

  @override
  State<LiveFeedScreen> createState() => _LiveFeedScreenState();
}

class _LiveFeedScreenState extends State<LiveFeedScreen> {
  late List<LiveRoomModel> _rooms;
  int _currentIndex = 0;
  int _cardGeneration = 0;

  @override
  void initState() {
    super.initState();
    _rooms = mockLiveRooms.where((room) => room.isLive).toList()..shuffle();
  }

  void _onSwipeRight() {
    HapticFeedback.mediumImpact();
    _nextRoom();
  }

  void _onSwipeLeft() {
    HapticFeedback.lightImpact();
    _nextRoom();
  }

  void _nextRoom() {
    if (!mounted || _rooms.isEmpty) return;
    setState(() {
      if (_currentIndex < _rooms.length - 1) {
        _currentIndex++;
      } else {
        _rooms = mockLiveRooms.where((room) => room.isLive).toList()..shuffle();
        _currentIndex = 0;
      }
      _cardGeneration++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final remaining = math.max(0, _rooms.length - _currentIndex).toInt();
    final visibleCount = math.min(3, remaining).toInt();

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
              child: Row(
                children: [
                  Text(
                    'اكتشف البث المباشر',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'اكتشف على الخريطة',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MapDiscoveryScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.map_outlined),
                    color: colors.textPrimary,
                  ),
                  IconButton(
                    tooltip: 'جدولة بث',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScheduleLiveScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.calendar_month_outlined),
                    color: colors.textPrimary,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 6),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'معاينة محلية — الغرف وأعداد المشاهدين ليست بثوثاً حقيقية.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                ),
              ),
            ),
            Expanded(
              child: visibleCount == 0
                  ? _EmptyLiveState(
                      foreground: colors.textPrimary,
                      secondary: colors.textSecondary,
                      surface: colors.surfaceVariant,
                      border: colors.divider,
                    )
                  : Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        8,
                        12,
                        18,
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: List.generate(visibleCount, (paintIndex) {
                          // Stack paints later children above earlier ones.
                          // Reverse the paint order so offset 0 remains the
                          // visible, interactive card at the front.
                          final stackIndex = visibleCount - 1 - paintIndex;
                          final room = _rooms[_currentIndex + stackIndex];
                          return PositionedDirectional(
                            bottom: stackIndex * 10.0,
                            start: 0,
                            end: 0,
                            child: SwipeCard(
                              key: ValueKey('${room.id}_$_cardGeneration'),
                              room: room,
                              isTop: stackIndex == 0,
                              onSwipeRight: _onSwipeRight,
                              onSwipeLeft: _onSwipeLeft,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LiveRoomScreen(room: room),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyLiveState extends StatelessWidget {
  const _EmptyLiveState({
    required this.foreground,
    required this.secondary,
    required this.surface,
    required this.border,
  });

  final Color foreground;
  final Color secondary;
  final Color surface;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: surface,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sensors_off_outlined, size: 42, color: secondary),
            const SizedBox(height: 12),
            Text(
              'لا توجد بثوث مباشرة الآن',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'ارجع لاحقاً لاكتشاف بثوث جديدة.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: secondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
