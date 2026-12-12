import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/follow_controller.dart';
import '../data/mock_live_rooms.dart';
import '../models/live_room_model.dart';
import '../../user/screens/user_preview_sheet.dart';
import 'live_room_screen.dart';

class FollowingStreamersScreen extends StatelessWidget {
  final FollowController controller;
  const FollowingStreamersScreen({super.key, required this.controller});

  LiveRoomModel? _liveRoomFor(String hostId) {
    for (final room in mockLiveRooms) {
      if (room.hostId == hostId && room.isLive) return room;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final hosts = controller.followedHosts;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, colors),
            Expanded(
              child: hosts.isEmpty
                  ? Center(
                      child: Text(
                        'لم تتابع أي منشئي محتوى بعد',
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: colors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: hosts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final host = hosts[index];
                        final hostId = host['id'] as String;
                        final hostName = host['name'] as String;
                        final isLive = host['live'] == true;
                        final room = isLive ? _liveRoomFor(hostId) : null;

                        return Material(
                          color: colors.surfaceVariant,
                          borderRadius: BorderRadius.circular(18),
                          clipBehavior: Clip.antiAlias,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: colors.divider),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsetsDirectional.fromSTEB(
                                14,
                                6,
                                14,
                                6,
                              ),
                              onTap: room == null
                                  ? null
                                  : () => _openRoom(context, room),
                              leading: GestureDetector(
                                onTap: () => showUserPreviewSheet(
                                  context,
                                  userId: hostId,
                                  userName: hostName,
                                  username: '@$hostName',
                                  accent: colors.brandViolet,
                                ),
                                child: CircleAvatar(
                                  backgroundColor:
                                      colors.brandViolet.withOpacity(0.14),
                                  foregroundColor: colors.textPrimary,
                                  child: Text(
                                    host['avatar'] as String,
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                ),
                              ),
                              title: Text(
                                hostName,
                                style: TextStyle(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Row(
                                children: [
                                  if (isLive)
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: colors.success,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  if (isLive) const SizedBox(width: 6),
                                  Text(
                                    isLive ? 'مباشر الآن' : 'غير متصل',
                                    style: TextStyle(
                                      color: isLive
                                          ? colors.success
                                          : colors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: room != null
                                  ? TextButton(
                                      onPressed: () => _openRoom(context, room),
                                      style: TextButton.styleFrom(
                                        foregroundColor: colors.onBrandViolet,
                                        backgroundColor: colors.brandViolet,
                                        minimumSize: const Size(76, 40),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                      ),
                                      child: const Text('انضم'),
                                    )
                                  : Icon(
                                      Icons.circle_outlined,
                                      color: colors.textDisabled,
                                      size: 14,
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openRoom(BuildContext context, LiveRoomModel room) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LiveRoomScreen(room: room)),
    );
  }

  Widget _buildTopBar(BuildContext context, AuroraColorTokens colors) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 16, 8),
        child: Row(
          children: [
            BackButton(color: colors.textPrimary),
            const SizedBox(width: 4),
            Text(
              'المتابَعون',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      );
}
