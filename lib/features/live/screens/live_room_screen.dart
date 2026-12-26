import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/app_colors.dart';
import '../models/live_room_model.dart';
import '../models/live_comment_model.dart';
import '../data/mock_gifts.dart';
import '../data/mock_live_comments.dart';
import '../controllers/coin_controller.dart';
import '../controllers/follow_controller.dart';
import '../widgets/enhanced_gift_panel.dart';
import '../widgets/live_chat_bar.dart';
import '../widgets/floating_hearts.dart';
import '../widgets/unified_host_dashboard.dart';
import '../widgets/viewer_list_sheet.dart';
import '../widgets/coin_balance_widget.dart';
import '../../shar/screens/share_sheet.dart';
import '../../shar/models/share_data.dart';
import '../../user/screens/user_preview_sheet.dart';
import '../../comment/screens/comments_screen.dart';
import '../../comment/models/comment_model.dart';
import 'live_end_screen.dart';
import 'live_guest_invite_screen.dart';
import 'vip_upgrade_screen.dart';
import 'live_shop_integration_screen.dart';
import 'live_music_integration_screen.dart';
import 'live_challenge_detail_screen.dart';
import 'group_gift_detail_screen.dart';

class LiveRoomScreen extends StatefulWidget {
  final LiveRoomModel room;
  final bool isHost;
  const LiveRoomScreen({super.key, required this.room, this.isHost = false});
  @override
  State<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends State<LiveRoomScreen> {
  final _input = TextEditingController();
  final _coins = CoinController();
  final _follow = FollowController();
  final _started = DateTime.now();
  final List<LiveCommentModel> _comments = [];
  bool _gifts = false, _hearts = false;

  LiveRoomModel get room => widget.room;

  @override
  void initState() {
    super.initState();
    if (!widget.isHost) _comments.addAll(mockLiveComments);
  }

  @override
  void dispose() {
    _input.dispose();
    _coins.dispose();
    _follow.dispose();
    super.dispose();
  }

  void _send(String value) {
    final text = value.trim();
    if (text.isEmpty) return;
    setState(() => _comments.insert(
        0,
        LiveCommentModel(
            id: 'c_${DateTime.now().microsecondsSinceEpoch}',
            userId: 'me',
            userName: 'أنت',
            text: text,
            isGift: false,
            sentAt: DateTime.now())));
    _input.clear();
  }

  void _like() {
    setState(() => _hearts = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _hearts = false);
    });
  }

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  void _sheet(Widget child) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LiveColors.surface,
      builder: (_) => SafeArea(child: child));

  Future<void> _endLive() async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(title: const Text('إنهاء البث؟'), actions: [
              TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('متابعة البث')),
              FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('إنهاء')),
            ]));
    if (ok != true || !mounted) return;
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => LiveEndScreen(
                viewers: 0,
                gifts: 0,
                durationMinutes:
                    DateTime.now().difference(_started).inMinutes)));
  }

  void _more() {
    final items = <(IconData, String, VoidCallback)>[
      (Icons.forum_outlined, 'كل التعليقات', () => _open(CommentsScreen(
          contextId: room.id,
          contextName: room.hostName,
          accent: LiveColors.accent,
          contextType: CommentContextType.live))),
      (Icons.emoji_events_outlined, 'التحديات', () => _open(const LiveChallengeDetailScreen())),
      (Icons.group_outlined, 'هدية جماعية', () => _open(const GroupGiftDetailScreen())),
      (Icons.shopping_bag_outlined, 'المتجر', () => _open(const LiveShopIntegrationScreen())),
      (Icons.music_note_outlined, 'الموسيقى', () => _open(const LiveMusicIntegrationScreen())),
      (Icons.workspace_premium_outlined, 'ترقية VIP', () => _open(const VipUpgradeScreen())),
    ];
    _sheet(SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        CoinBalanceWidget(controller: _coins),
        for (final (icon, label, action) in items)
          ListTile(
              leading: Icon(icon, color: Colors.white),
              title: Text(label, style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                action();
              }),
      ]),
    ));
  }

  Widget _btn(IconData icon, String label, VoidCallback onTap) => IconButton(
      tooltip: label,
      onPressed: onTap,
      icon: Icon(icon),
      style: IconButton.styleFrom(
          backgroundColor: Colors.black54, foregroundColor: Colors.white));

  @override
  Widget build(BuildContext context) {
    final following = UserRelations.isFollowing(room.hostId, false);
    return PopScope(
      canPop: !widget.isHost,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _endLive();
      },
      child: Scaffold(
        backgroundColor: LiveColors.bg,
        body: Stack(fit: StackFit.expand, children: [
          GestureDetector(
              behavior: HitTestBehavior.opaque,
              onDoubleTap: _like,
              onTap: () => FocusScope.of(context).unfocus(),
              child: Center(
                  child: Text(room.thumbnailEmoji ?? '🔴',
                      style: const TextStyle(fontSize: 96)))),
          FloatingHearts(show: _hearts),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(children: [
                Row(children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () => showUserPreviewSheet(context,
                          userId: room.hostId,
                          userName: room.hostName,
                          username: '@${room.hostName}'),
                      leading: CircleAvatar(child: Text(room.hostAvatar)),
                      title: Text(room.hostName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white)),
                    ),
                  ),
                  if (!widget.isHost)
                    FilledButton.tonal(
                        onPressed: () => setState(() =>
                            UserRelations.setFollowing(room.hostId, !following)),
                        child: Text(following ? 'متابَع' : 'متابعة')),
                  _btn(Icons.people_outline, 'المشاهدون',
                      () => _sheet(const ViewerListSheet())),
                  _btn(Icons.close, widget.isHost ? 'إنهاء البث' : 'خروج',
                      widget.isHost ? _endLive : () => Navigator.pop(context)),
                ]),
                const Text('معاينة محلية، لا يوجد بث أو هدايا حقيقية',
                    style: TextStyle(color: Colors.white70, fontSize: 11)),
                Expanded(
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.bottomStart,
                    widthFactor: 0.8,
                    heightFactor: 0.55,
                    child: LiveChatBar(comments: _comments),
                  ),
                ),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      onSubmitted: _send,
                      textInputAction: TextInputAction.send,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                          hintText: 'اكتب تعليقاً',
                          hintStyle: TextStyle(color: Colors.white60),
                          filled: true,
                          fillColor: Colors.black54,
                          isDense: true),
                    ),
                  ),
                  if (widget.isHost) ...[
                    _btn(Icons.person_add_alt, 'دعوة ضيف',
                        () => _open(LiveGuestInviteScreen(followCtrl: _follow))),
                    _btn(Icons.tune, 'لوحة المضيف',
                        () => _sheet(UnifiedHostDashboard(onEndStream: () {
                              Navigator.pop(context);
                              _endLive();
                            }))),
                  ] else ...[
                    _btn(Icons.card_giftcard, 'هدية',
                        () => setState(() => _gifts = true)),
                    _btn(Icons.favorite_border, 'إعجاب', _like),
                  ],
                  _btn(Icons.share_outlined, 'مشاركة', () => ShareSheet.show(context,
                      data: ShareData(
                          id: room.id,
                          title: room.title,
                          subtitle: room.hostName,
                          accentColor: LiveColors.accent))),
                  if (!widget.isHost) _btn(Icons.more_horiz, 'المزيد', _more),
                ]),
              ]),
            ),
          ),
          if (_gifts)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: EnhancedGiftPanel(
                gifts: mockGifts,
                onSend: (gift, message) {
                  FeatureNotice.unavailable(context, 'إرسال ${gift.name}');
                  setState(() => _gifts = false);
                },
                onClose: () => setState(() => _gifts = false),
              ),
            ),
        ]),
      ),
    );
  }
}
