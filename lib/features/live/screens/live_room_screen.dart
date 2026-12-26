import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/live_room_model.dart';
import '../models/live_comment_model.dart';
import '../data/mock_live_comments.dart';
import '../data/mock_viewers.dart';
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
import 'live_end_screen.dart';
import 'live_battle_screen.dart';
import 'leaderboard_screen.dart';
import 'daily_rewards_screen.dart';
import 'schedule_live_screen.dart';
import 'host_store_screen.dart';
import '../widgets/live_product_pin.dart';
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
  final _started = DateTime.now();
  final List<LiveCommentModel> _comments = [];
  bool _hearts = false;
  bool _micOn = true, _camOn = true;
  final Set<String> _admins = {}, _blacklist = {};
  bool _showPin = true;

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


  void _notice(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  /// أدوات غرفة المضيف: مشرفون وقائمة سوداء (محلياً حتى يتصل السيرفر).
  void _roomTools() {
    _sheet(StatefulBuilder(
      builder: (sheetContext, setSheet) => SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(
            leading: Icon(Icons.admin_panel_settings_outlined,
                color: Colors.white),
            title: Text('أدوات الغرفة',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900)),
            subtitle: Text('المشرف يحذف ويكتم ويطرد مؤقتاً، ولا يتحكم في المضيف',
                style: TextStyle(color: Colors.white60, fontSize: 11)),
          ),
          for (final v in mockViewers)
            ListTile(
              leading: CircleAvatar(child: Text(v.avatar)),
              title: Text(v.userName,
                  style: const TextStyle(color: Colors.white)),
              subtitle: Text(
                  _blacklist.contains(v.id)
                      ? 'محظور من الغرفة'
                      : _admins.contains(v.id)
                          ? 'مشرف'
                          : 'مشاهد',
                  style: const TextStyle(color: Colors.white60)),
              trailing: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (action) => setState(() {
                  setSheet(() {
                    if (action == 'admin') {
                      if (!_admins.remove(v.id)) _admins.add(v.id);
                    } else if (action == 'block') {
                      if (!_blacklist.remove(v.id)) {
                        _blacklist.add(v.id);
                        _admins.remove(v.id);
                      }
                    }
                  });
                }),
                itemBuilder: (_) => [
                  PopupMenuItem(
                      value: 'admin',
                      child: Text(_admins.contains(v.id)
                          ? 'إلغاء الإشراف'
                          : 'تعيين كمشرف')),
                  const PopupMenuItem(
                      value: 'kick', child: Text('طرد مؤقت')),
                  PopupMenuItem(
                      value: 'block',
                      child: Text(_blacklist.contains(v.id)
                          ? 'رفع الحظر'
                          : 'حظر نهائي')),
                ],
              ),
            ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('معاينة محلية، الصلاحيات الحقيقية تحتاج سيرفر',
                style: TextStyle(color: Colors.white60, fontSize: 11)),
          ),
        ]),
      ),
    ));
  }

  void _more() {
    final items = <(IconData, String, VoidCallback)>[
      if (widget.isHost) ...[
        (Icons.admin_panel_settings_outlined, 'أدوات الغرفة والمشرفون', _roomTools),
        (Icons.schedule_outlined, 'جدولة بث', () => _open(const ScheduleLiveScreen())),
        (Icons.flash_on_outlined, 'بدء تحدي PK', () => _open(const LiveBattleScreen())),
      ] else ...[
        (Icons.storefront_outlined, 'متجر صاحب البث',
            () => _open(HostStoreScreen(room: room))),
        (Icons.flag_outlined, 'الإبلاغ عن البث',
            () => _notice('تم تسجيل الإبلاغ محلياً، الإرسال يحتاج سيرفر')),
        (Icons.block_outlined, 'حظر صاحب البث',
            () => _notice('الحظر الحقيقي يحتاج سيرفر')),
      ],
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
                  child: widget.isHost && !_camOn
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
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999)),
                    child: Text(widget.isHost ? 'أنت صاحب البث' : 'أنت مشاهد',
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.remove_red_eye_outlined,
                      size: 15, color: Colors.white70),
                  const SizedBox(width: 4),
                  Text('${room.viewerCount}',
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(room.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70)),
                  ),
                ]),
                const Text('معاينة محلية، لا يوجد بث أو هدايا حقيقية',
                    style: TextStyle(color: Colors.white70, fontSize: 11)),
                Flexible(child: LiveGuestsGrid(isHost: widget.isHost)),
                Expanded(
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.bottomStart,
                    widthFactor: 0.8,
                    heightFactor: 1,
                    child: LiveChatBar(comments: _comments, isHost: widget.isHost),
                  ),
                ),
                if (_showPin)
                  LiveProductPin(
                    onOpenStore: () => _open(HostStoreScreen(room: room)),
                    onClose: widget.isHost
                        ? null
                        : () => setState(() => _showPin = false),
                  ),
                if (widget.isHost)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _btn(_micOn ? Icons.mic : Icons.mic_off,
                              _micOn ? 'كتم المايك' : 'تشغيل المايك',
                              () => setState(() => _micOn = !_micOn)),
                          _btn(
                              _camOn
                                  ? Icons.videocam
                                  : Icons.videocam_off,
                              _camOn ? 'إطفاء الكاميرا' : 'تشغيل الكاميرا',
                              () => setState(() => _camOn = !_camOn)),
                          _btn(Icons.flip_camera_ios_outlined, 'قلب الكاميرا',
                              () => ScaffoldMessenger.of(context)
                                  .showSnackBar(const SnackBar(
                                      content: Text(
                                          'قلب الكاميرا يحتاج كاميرا حقيقية')))),
                          _btn(Icons.tune, 'لوحة المضيف',
                              () => _sheet(UnifiedHostDashboard(
                                  onEndStream: () {
                                    Navigator.pop(context);
                                    _endLive();
                                  }))),
                          _btn(
                              _showPin
                                  ? Icons.push_pin
                                  : Icons.push_pin_outlined,
                              _showPin ? 'إخفاء منتجي' : 'تثبيت منتجي',
                              () => setState(() => _showPin = !_showPin)),
                          _btn(Icons.more_horiz, 'المزيد', _more),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black),
                            onPressed: _endLive,
                            child: const Text('إنهاء'),
                          ),
                        ]),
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
                  if (!widget.isHost) ...[
                    _btn(Icons.card_giftcard, 'هدية',
                        () => showProGiftSheet(context, _coins.balance)),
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
            ),
        ]),
      ),
    );
  }
}
