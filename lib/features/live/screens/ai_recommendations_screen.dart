import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/mock_live_rooms.dart';
import '../widgets/live_room_preview.dart';
import 'live_room_screen.dart';

class AiRecommendationsScreen extends StatelessWidget {
  const AiRecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    // Recommendations are currently derived from the local live-room seed.
    final recommended = mockLiveRooms.where((room) => room.isLive).toList();

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, colors),
            Expanded(
              child: recommended.isEmpty
                  ? Center(
                      child: Text(
                        'لا توجد توصيات متاحة الآن',
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: colors.textSecondary),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: recommended.length,
                      itemBuilder: (context, index) {
                        final room = recommended[index];
                        return LiveRoomPreview(
                          room: room,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LiveRoomScreen(room: room),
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

  Widget _buildTopBar(BuildContext context, AuroraColorTokens colors) =>
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 16, 8),
        child: Row(
          children: [
            BackButton(color: colors.textPrimary),
            const SizedBox(width: 4),
            Text(
              'موصى بها',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      );
}
