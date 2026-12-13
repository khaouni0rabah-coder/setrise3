import 'package:flutter/material.dart';
import '../../../core/theme/aurora.dart';
import '../models/live_room_model.dart';
import '../services/recommendation_engine.dart';
import '../widgets/live_room_card.dart';
import 'live_room_screen.dart';

class LiveDiscoverScreen extends StatefulWidget {
  const LiveDiscoverScreen({super.key});

  @override
  State<LiveDiscoverScreen> createState() => _LiveDiscoverScreenState();
}

class _LiveDiscoverScreenState extends State<LiveDiscoverScreen> {
  final RecommendationEngine _engine = RecommendationEngine();
  List<LiveRoomModel> _rooms = [];
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }
    try {
      final rooms = await _engine.getRecommended(
        interests: ['تقنية', 'موسيقى'],
        viewedHostIds: [],
        likedCategories: ['ترفيه', 'فن'],
      );
      if (!mounted) return;
      setState(() {
        _rooms = rooms;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'اقتراحات معاينة محلية — لم يُربط خادم التوصيات بعد.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: colors.secondary))
                  : _hasError
                      ? _DiscoveryMessage(
                          icon: Icons.wifi_off_rounded,
                          title: 'تعذر تحميل الاقتراحات',
                          subtitle: 'تحقق من الاتصال ثم أعد المحاولة.',
                          actionLabel: 'إعادة المحاولة',
                          onAction: _loadRecommendations,
                        )
                      : _rooms.isEmpty
                          ? const _DiscoveryMessage(
                              icon: Icons.live_tv_outlined,
                              title: 'لا توجد بثوث مقترحة الآن',
                              subtitle: 'عد لاحقاً لاكتشاف بثوث جديدة.',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _rooms.length,
                              itemBuilder: (_, i) => LiveRoomCard(
                                room: _rooms[i],
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LiveRoomScreen(room: _rooms[i]),
                                  ),
                                ),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'رجوع',
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
          ),
          const SizedBox(width: 8),
          Text(
            'اكتشف البثوث',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _DiscoveryMessage extends StatelessWidget {
  const _DiscoveryMessage({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: colors.textSecondary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
