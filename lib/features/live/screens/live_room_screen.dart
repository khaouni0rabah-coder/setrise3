import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/live_room_model.dart';
import '../models/live_comment_model.dart';
import '../data/mock_live_comments.dart';
import '../widgets/live_members_sheet.dart';
import '../controllers/coin_controller.dart';
import '../widgets/live_chat_bar.dart';
import '../widgets/floating_hearts.dart';
import '../widgets/pro_gift_sheet.dart';
import '../widgets/live_guests.dart';
import '../widgets/unified_host_dashboard.dart';
import '../widgets/viewer_list_sheet.dart';
import '../widgets/coin_balance_widget.dart';
import '../../shar/screens/share_sheet.dart';
import '../../shar/models/share_data.dart';
import '../../user/screens/user_preview_sheet.dart';
import '../../comment/screens/comments_screen.dart';
import '../../comment/models/comment_model.dart';
import '../widgets/live_role_bar.dart';
import '../widgets/live_top_bar.dart';
import '../widgets/live_access.dart';
import '../widgets/live_pk_panel.dart';
import '../widgets/live_games.dart';
import '../widgets/live_tap_layer.dart';
import '../widgets/creator_tier.dart';
import '../widgets/creator_style.dart';
import 'live_end_screen.dart';
import 'live_battle_screen.dart';
import 'leaderboard_screen.dart';
import 'daily_rewards_screen.dart';
import 'schedule_live_screen.dart';
import 'host_store_screen.dart';
import '../../shop/data/mock_products.dart';
import '../../shop/screens/product_detail_screen.dart';
import '../../shop/screens/sell_on_setrise_screen.dart';
import '../widgets/live_product_pin.dart';
import 'vip_upgrade_screen.dart';
import 'live_shop_integration_screen.dart';
import 'live_music_integration_screen.dart';
import 'live_challenge_detail_screen.dart';
import 'group_gift_detail_screen.dart';

class LiveRoomScreen extends StatefulWidget {
  final LiveRoomModel room;
  final bool isHost;
  final LiveRole? role;
  const LiveRoomScreen(
      {super.key, required this.room, this.isHost = false, this.role});
  @override
  State<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends State<LiveRoomScreen> {
  final _input = TextEditingController();
  final _coins = CoinController();
  final _started = DateTime.now();
  final List<LiveCommentModel> _comments = [];
  bool _hearts = false;
  bool _micOn = true, _camOn = true;
  final LiveStage _stage = LiveStage();
  bool _showPin = true;
  Timer? _preview;
  bool _previewOver = false;
  bool _pk = false;
  var _product = mockProducts.first;

  void _pickProduct() => _sheet(SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: ListView(children: [
          for (final p in mockProducts)
            ListTile(
              title:
                  Text(p.name, style: const TextStyle(color: Colors.white)),
              subtitle: Text(p.price.toStringAsFixed(0),
                  style: const TextStyle(color: Colors.white60)),
              trailing:
                  const Icon(Icons.push_pin_outlined, color: Colors.white),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _product = p;
                  _showPin = true;
                });
              },
            ),
        ]),
      ));

  LiveRoomModel get room => widget.room;
  late LiveRole _role =
      widget.role ?? (widget.isHost ? LiveRole.host : LiveRole.viewer);
  bool get _isHost => _role == LiveRole.host;

  @override
  void initState() {
    super.initState();
    if (!_isHost) _comments.addAll(mockLiveComments);
    _stage.addListener(_refresh);
    final a = LiveAccess.of(room.id);
    if (!_isHost && !a.canEnter('u1') && a.previewSeconds > 0) {
      _preview = Timer(Duration(seconds: a.previewSeconds),
          () => setState(() => _previewOver = true));
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _coins.dispose();
    _preview?.cancel();
    _stage.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _members() => _sheet(_role.canModerate
      ? LiveMembersSheet(stage: _stage, role: _role)
      : const ViewerListSheet());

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


  void _notice(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  void _more() {
    final items = <(IconData, String, VoidCallback)>[
      if (_isHost) ...[
        (Icons.admin_panel_settings_outlined, 'المشاهدون وطلبات الضيوف', _members),
        (Icons.sell_outlined, 'اختيار منتج للبث', _pickProduct),
        (Icons.palette_outlined, 'تخصيص الإطار',
            () => _sheet(CreatorStyleSheet(userId: room.hostId))),
        (Icons.lock_outline, 'الخصوصية والأرباح',
            () => _sheet(LiveAccessSheet(access: LiveAccess.of(room.id)))),
        (Icons.schedule_outlined, 'جدولة بث', () => _open(const ScheduleLiveScreen())),
      ] else ...[
        (Icons.storefront_outlined, 'متجر صاحب البث',
            () => _open(HostStoreScreen(room: room))),
        (Icons.flag_outlined, 'الإبلاغ عن البث',
            () => _notice('تم تسجيل الإبلاغ محلياً، الإرسال يحتاج سيرفر')),
        (Icons.block_outlined, 'حظر صاحب البث',
            () => _notice('الحظر الحقيقي يحتاج سيرفر')),
      ],
      (Icons.flash_on_outlined, 'تحدي PK', () => setState(() => _pk = true)),
      (Icons.workspace_premium_outlined, 'مستوى صانع المحتوى',
          () => _sheet(CreatorCard(userId: room.hostId, name: room.hostName))),
      (Icons.casino_outlined, 'عجلة الحظ',
          () => _sheet(LiveWheel(isHost: _isHost))),
      (Icons.poll_outlined, 'تصويت',
          () => _sheet(const SingleChildScrollView(child: LivePoll()))),
      (Icons.add_business_outlined, 'أريد أبيع منتج',
          () => _open(const SellOnSetRiseScreen())),
      (Icons.redeem_outlined, 'المكافآت اليومية', () => _open(const DailyRewardsScreen())),
      (Icons.leaderboard_outlined, 'المتصدرين', () => _open(const LeaderboardScreen())),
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

  @override
  Widget build(BuildContext context) {
    final access = LiveAccess.of(room.id);
    if (!_isHost &&
        !access.canEnter('u1') &&
        (access.previewSeconds == 0 || _previewOver)) {
      return LiveAccessGate(
          access: access,
          hostName: room.hostName,
          onUnlocked: () => setState(() {}));
    }
    final following = UserRelations.isFollowing(room.hostId, false);
    return PopScope(
      canPop: !_isHost,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _endLive();
      },
      child: Scaffold(
        backgroundColor: LiveColors.bg,
        body: Stack(fit: StackFit.expand, children: [
          LiveTapLayer(
              child: Center(
                  child: _isHost && !_camOn
                      ? const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.videocam_off,
                                color: Colors.white54, size: 72),
                            SizedBox(height: 10),
                            Text('الكاميرا مطفأة',
                                style: TextStyle(color: Colors.white70)),
                          ],
                        )
                      : Text(room.thumbnailEmoji ?? '🔴',
                          style: const TextStyle(fontSize: 96)))),
          FloatingHearts(show: _hearts),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(children: [
                LiveTopBar(
                  room: room,
                  role: _role,
                  following: following,
                  onProfile: () => showUserPreviewSheet(context,
                      userId: room.hostId,
                      userName: room.hostName,
                      username: '@${room.hostName}'),
                  onFollow: () => setState(() =>
                      UserRelations.setFollowing(room.hostId, !following)),
                  onViewers: _members,
                  onClose: _isHost ? _endLive : () => Navigator.pop(context),
                ),
                LiveGoalBar(access: access),
                if (_pk)
                  Flexible(
                      child: LivePkPanel(
                          room: room,
                          isHost: _isHost,
                          onClose: () => setState(() => _pk = false))),
                if (room.category == 'ضيوف متعددين' ||
                    _role == LiveRole.guest ||
                    _stage.seats.any((v) => v != null))
                  Flexible(child: LiveGuestsGrid(isHost: _isHost, seats: _stage.seats)),
                Expanded(
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.bottomStart,
                    widthFactor: 0.8,
                    heightFactor: 1,
                    child: LiveChatBar(
                        comments: _comments
                            .where((c) => !_stage.blocked.contains(c.userId))
                            .toList(),
                        isHost: _role.canModerate),
                  ),
                ),
                if (_showPin)
                  LiveProductPin(
                    product: _product,
                    onOpenStore: () => _open(_isHost
                        ? HostStoreScreen(room: room)
                        : ProductDetailScreen(product: _product)),
                    onClose: _isHost
                        ? null
                        : () => setState(() => _showPin = false),
                  ),
                const LiveJoinBanner(),
                LiveRoleBar(
                  role: _role,
                  input: _input,
                  onSend: _send,
                  micOn: _micOn,
                  camOn: _camOn,
                  pinned: _showPin,
                  onMic: () => setState(() => _micOn = !_micOn),
                  onCam: () => setState(() => _camOn = !_camOn),
                  onFlip: () => _notice('قلب الكاميرا يحتاج كاميرا حقيقية'),
                  onDashboard: () =>
                      _sheet(UnifiedHostDashboard(onEndStream: () {
                    Navigator.pop(context);
                    _endLive();
                  })),
                  onPin: () => setState(() => _showPin = !_showPin),
                  onLeaveSeat: () => setState(() => _role = LiveRole.viewer),
                  onGift: () => showProGiftSheet(context, _coins.balance),
                  onLike: _like,
                  onShare: () => ShareSheet.show(context,
                      data: ShareData(
                          id: room.id,
                          title: room.title,
                          subtitle: room.hostName,
                          accentColor: LiveColors.accent)),
                  onMore: _more,
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
