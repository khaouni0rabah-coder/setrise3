import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:setrise/core/theme/aurora.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../data/formatters.dart';
import '../../settings/screens/settings_screen.dart';
import '../../user/screens/user_preview_sheet.dart' show UserRelations;
import '../../shar/screens/share_sheet.dart';
import '../../shar/models/share_data.dart';
import '../../setrize/screens/set_screen.dart';
import '../../shop/screens/shop_home_screen.dart';
import '../../music/screens/for_you_screen.dart';
import '../../chat/screens/chat.dart';
import '../../chat/models/models.dart' as chat;
import '../../post/screens/local_post_viewer_screen.dart';
import '../../post/services/local_post_service.dart';

class ProfileScreen extends StatefulWidget {
  final String? userId;
  const ProfileScreen({super.key, this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  bool _isFollowing = false;
  bool _isBlocked = false;

  bool get _isMe => widget.userId == null || widget.userId == 'me';
  String get _targetId => widget.userId ?? 'me';

  // The current repository does not expose profile records yet. These values
  // remain clearly marked as preview data rather than being presented as API data.
  final String _displayName = 'Ahmed K.';
  final String _username = '@ahmed_k';
  final String _bio = 'Just dropped the new SetRise update 🔥 #setrise #tech';
  final int _postsCount = 47;
  final int _followersCount = 1234;
  final int _followingCount = 380;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    if (!_isMe) {
      _isFollowing = UserRelations.isFollowing(_targetId, false);
      _isBlocked = UserRelations.blocked.contains(_targetId);
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ProfileColors.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final motionDuration = reduceMotion ? Duration.zero : AuroraMotion.standard;

    if (_isBlocked) {
      return Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.block_rounded,
                      size: 42, color: colors.textSecondary),
                  const SizedBox(height: 14),
                  Text('This account is blocked',
                      style: ProfileTextStyles.h5.copyWith(
                        color: colors.textPrimary,
                      )),
                  const SizedBox(height: 8),
                  Text(
                    'Blocking is currently stored on this device for this session.',
                    textAlign: TextAlign.center,
                    style: ProfileTextStyles.body2.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _ProfileActionButton(
                    label: 'Unblock',
                    icon: Icons.lock_open_rounded,
                    primary: true,
                    onTap: _unblockUser,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
                duration: motionDuration,
                curve: AuroraMotion.passiveMountCurve,
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, (1 - value) * 8),
                    child: child,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(colors),
                    _buildProfileHeader(colors),
                    _buildActions(colors),
                    _buildStoriesPlaceholder(colors),
                    _buildStats(colors),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              colors: colors,
              tabBar: TabBar(
                controller: _tabCtrl,
                indicatorColor: colors.brandViolet,
                indicatorWeight: 2.5,
                indicatorSize: TabBarIndicatorSize.label,
                labelColor: colors.brandViolet,
                unselectedLabelColor: colors.textSecondary,
                overlayColor: WidgetStatePropertyAll(
                  colors.brandViolet.withOpacity(0.07),
                ),
                tabs: const [
                  Tab(icon: Icon(Icons.grid_view_rounded, size: 21), text: 'Set'),
                  Tab(icon: Icon(Icons.article_outlined, size: 21), text: 'Rize'),
                  Tab(icon: Icon(Icons.shopping_bag_outlined, size: 21), text: 'Shop'),
                  Tab(icon: Icon(Icons.music_note_rounded, size: 21), text: 'Music'),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _buildSetRizeGrid(colors),
            _buildRizeList(colors),
            _buildShopGrid(colors),
            _buildMusicList(colors),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(AuroraColorTokens colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: MediaQuery.of(context).disableAnimations
                  ? Duration.zero
                  : AuroraMotion.standard,
              child: Text(
                _isMe ? 'Profile' : _displayName,
                key: ValueKey(_isMe ? 'my-profile' : _targetId),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ProfileTextStyles.h4.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
          if (_isMe)
            IconButton(
              tooltip: 'Settings',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              icon: Icon(Icons.settings_outlined,
                  color: colors.textPrimary, size: 23),
              style: IconButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: colors.textPrimary,
                minimumSize: const Size(48, 48),
              ),
            )
          else
            IconButton(
              tooltip: 'More options',
              onPressed: _showMoreOptions,
              icon: Icon(Icons.more_horiz, color: colors.textPrimary),
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(AuroraColorTokens colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 88,
            height: 88,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [colors.brandViolet, colors.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surface,
                border: Border.all(color: colors.background, width: 2),
              ),
              child: Icon(Icons.person_rounded,
                  size: 44, color: colors.textSecondary),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ProfileTextStyles.labelLarge.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (!_isMe) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.verified_rounded,
                          size: 16, color: colors.secondary),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(_username,
                    style: ProfileTextStyles.body2.copyWith(
                      color: colors.textSecondary,
                    )),
                const SizedBox(height: 7),
                Text(
                  _bio,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: ProfileTextStyles.body2.copyWith(
                    color: colors.textPrimary,
                    height: 1.42,
                  ),
                ),
                const SizedBox(height: 7),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.divider),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      'PREVIEW DATA',
                      style: ProfileTextStyles.labelSmall.copyWith(
                        color: colors.textSecondary,
                        letterSpacing: 0.7,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(AuroraColorTokens colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Row(
        children: [
          Expanded(
            child: _ProfileActionButton(
              label: _isMe ? 'Edit Profile' : (_isFollowing ? 'Following' : 'Follow'),
              icon: _isMe
                  ? Icons.edit_outlined
                  : (_isFollowing ? Icons.check_rounded : Icons.person_add_alt_1),
              primary: _isMe ? false : !_isFollowing,
              onTap: _isMe ? _showEditProfileUnavailable : _toggleFollow,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ProfileActionButton(
              label: _isMe ? 'Share Profile' : 'Message',
              icon: _isMe ? Icons.ios_share_rounded : Icons.chat_bubble_outline,
              primary: false,
              onTap: _isMe ? _shareProfile : _openChat,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoriesPlaceholder(AuroraColorTokens colors) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_awesome_outlined,
                color: colors.textSecondary, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Stories',
                    style: ProfileTextStyles.labelMedium.copyWith(
                      color: colors.textPrimary,
                    )),
                const SizedBox(height: 2),
                Text(
                  _isMe
                      ? 'Your stories will appear here.'
                      : 'No active stories to show.',
                  style: ProfileTextStyles.labelSmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              color: colors.textDisabled, size: 20),
        ],
      ),
    );
  }

  Widget _buildStats(AuroraColorTokens colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          _stat(colors, Formatters.formatCount(_postsCount), 'Posts'),
          _statDivider(colors),
          _stat(colors, Formatters.formatCount(_followersCount), 'Followers'),
          _statDivider(colors),
          _stat(colors, Formatters.formatCount(_followingCount), 'Following'),
        ],
      ),
    );
  }

  Widget _stat(AuroraColorTokens colors, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: ProfileTextStyles.h5.copyWith(
                color: colors.textPrimary,
              )),
          const SizedBox(height: 3),
          Text(label,
              style: ProfileTextStyles.labelSmall.copyWith(
                color: colors.textSecondary,
              )),
        ],
      ),
    );
  }

  Widget _statDivider(AuroraColorTokens colors) => Container(
        width: 1,
        height: 28,
        color: colors.divider,
        margin: const EdgeInsets.symmetric(horizontal: 7),
      );

  Widget _buildMyPostsGrid(AuroraColorTokens colors) {
    return ValueListenableBuilder<int>(
      valueListenable: LocalPostService.revision,
      builder: (context, _, __) => FutureBuilder<List<LocalPost>>(
        future: LocalPostService.instance.load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final posts = snap.data ?? const <LocalPost>[];
          if (posts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'منشوراتك على هذا الهاتف تظهر هنا بعد النشر.',
                  textAlign: TextAlign.center,
                  style: ProfileTextStyles.body2.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(3),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 3,
              mainAxisSpacing: 3,
              childAspectRatio: 0.78,
            ),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LocalPostViewerScreen(
                      mediaPath: post.path,
                      isVideo: post.isVideo,
                      caption: post.caption,
                      musicTrack: post.music,
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (post.isVideo)
                        ColoredBox(color: colors.surfaceVariant)
                      else
                        Image.file(
                          File(post.path),
                          fit: BoxFit.cover,
                          cacheWidth: 400,
                          errorBuilder: (_, __, ___) =>
                              ColoredBox(color: colors.surfaceVariant),
                        ),
                      if (post.isVideo)
                        Center(
                          child: Icon(Icons.play_circle_fill_rounded,
                              color: colors.textPrimary.withOpacity(0.8),
                              size: 34),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSetRizeGrid(AuroraColorTokens colors) {
    if (_isMe) return _buildMyPostsGrid(colors);
    final tileColors = [
      colors.surfaceVariant,
      Color.lerp(colors.surfaceVariant, colors.brandViolet, 0.20)!,
      Color.lerp(colors.surfaceVariant, colors.secondary, 0.16)!,
      colors.surface,
      Color.lerp(colors.surfaceVariant, colors.social, 0.14)!,
      colors.surfaceVariant,
      Color.lerp(colors.surfaceVariant, colors.brandViolet, 0.12)!,
      colors.surface,
      Color.lerp(colors.surfaceVariant, colors.secondary, 0.12)!,
    ];
    return GridView.builder(
      padding: const EdgeInsets.all(3),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 3,
        mainAxisSpacing: 3,
        childAspectRatio: 0.78,
      ),
      itemCount: tileColors.length,
      itemBuilder: (context, index) => _PreviewTile(
        color: tileColors[index],
        icon: Icons.play_arrow_rounded,
        label: Formatters.formatCount((index + 1) * 1200),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SetScreen()),
        ),
      ),
    );
  }

  Widget _buildRizeList(AuroraColorTokens colors) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 9),
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: colors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.article_outlined,
                    color: colors.secondary, size: 18),
                const SizedBox(width: 8),
                Text('Post ${index + 1}',
                    style: ProfileTextStyles.labelMedium.copyWith(
                      color: colors.textPrimary,
                    )),
                const Spacer(),
                Text('PREVIEW',
                    style: ProfileTextStyles.labelSmall.copyWith(
                      color: colors.textDisabled,
                      fontSize: 9,
                    )),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'This is a sample Rize post content. #trending',
              style: ProfileTextStyles.body2.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopGrid(AuroraColorTokens colors) {
    final productColors = [
      colors.brandViolet,
      colors.success,
      colors.secondary,
      colors.social,
    ];
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.18,
      ),
      itemCount: productColors.length,
      itemBuilder: (context, index) => _PreviewTile(
        color: productColors[index].withOpacity(0.12),
        icon: Icons.shopping_bag_outlined,
        label: 'Item ${index + 1}  •  \$${(index + 1) * 10}',
        iconColor: productColors[index],
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ShopHomeScreen()),
        ),
      ),
    );
  }

  Widget _buildMusicList(AuroraColorTokens colors) {
    return ListView.separated(
      padding: const EdgeInsets.all(10),
      itemCount: 5,
      separatorBuilder: (_, __) => Divider(color: colors.divider, height: 1),
      itemBuilder: (context, index) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: colors.success.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.music_note_rounded, color: colors.success),
        ),
        title: Text('Track ${index + 1}',
            style: ProfileTextStyles.labelMedium.copyWith(
              color: colors.textPrimary,
            )),
        subtitle: Text('Artist • Preview',
            style: ProfileTextStyles.labelSmall.copyWith(
              color: colors.textSecondary,
            )),
        trailing: Icon(Icons.play_circle_outline_rounded,
            color: colors.textSecondary, size: 24),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ForYouScreen()),
        ),
      ),
    );
  }

  void _toggleFollow() {
    if (_isMe || widget.userId == null) return;
    HapticFeedback.selectionClick();
    setState(() => _isFollowing = !_isFollowing);
    UserRelations.setFollowing(_targetId, _isFollowing);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 1200),
        content: Text(_isFollowing
            ? 'Following $_displayName for this session'
            : 'Unfollowed $_displayName for this session'),
      ),
    );
  }

  void _shareProfile() {
    ShareSheet.show(
      context,
      data: ShareData(
        id: _targetId,
        title: _displayName,
        subtitle: _bio,
        accentColor: AuroraColors.ofContext(context).brandViolet,
        // No public profile domain/route has been deployed yet.
      ),
    );
  }

  void _openChat() {
    final userId = widget.userId;
    if (userId == null || userId.isEmpty) {
      _showMessage('A user identifier is required to start a conversation.');
      return;
    }
    final conversation = chat.Conversation(
      id: 'user_$userId',
      user: chat.User(
        id: userId,
        name: _displayName,
        username: _username,
        avatar: '🧑',
        type: chat.ConvType.friend,
      ),
      type: chat.ConvType.friend,
      lastMessage: null,
      unread: 0,
      isArchived: false,
      isMuted: false,
      updatedAt: DateTime.now(),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(conversation: conversation)),
    );
  }

  void _showMoreOptions() {
    final colors = AuroraColors.ofContext(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: colors.divider),
        ),
        padding: EdgeInsets.fromLTRB(
          0,
          10,
          0,
          12 + MediaQuery.of(sheetContext).padding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: colors.textDisabled,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            ListTile(
              leading: Icon(Icons.flag_outlined, color: colors.warning),
              title: Text('Report User',
                  style: TextStyle(color: colors.textPrimary)),
              onTap: () {
                Navigator.pop(sheetContext);
                _reportUser();
              },
            ),
            ListTile(
              leading: Icon(Icons.block_rounded, color: colors.error),
              title: Text('Block User',
                  style: TextStyle(color: colors.error)),
              onTap: () {
                Navigator.pop(sheetContext);
                _confirmBlockUser();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reportUser() async {
    const reasons = [
      'Abusive or harmful content',
      'Spam or unwanted contact',
      'Impersonation or fraud',
      'Other',
    ];
    final colors = AuroraColors.ofContext(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        backgroundColor: colors.surface,
        title: Text('Report user',
            style: TextStyle(color: colors.textPrimary)),
        children: [
          for (final item in reasons)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, item),
              child: Text(item, style: TextStyle(color: colors.textPrimary)),
            ),
        ],
      ),
    );
    if (reason == null || !mounted) return;
    UserRelations.reported.add(_targetId);
    _showMessage('Report saved on this device for this session: $reason');
  }

  Future<void> _confirmBlockUser() async {
    final colors = AuroraColors.ofContext(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text('Block $_displayName?',
            style: TextStyle(color: colors.textPrimary)),
        content: Text(
          'The block is stored locally for this session. Server-side blocking is not connected yet.',
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel', style: TextStyle(color: colors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Block', style: TextStyle(color: colors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    UserRelations.blocked.add(_targetId);
    UserRelations.setFollowing(_targetId, false);
    setState(() {
      _isBlocked = true;
      _isFollowing = false;
    });
  }

  void _unblockUser() {
    UserRelations.blocked.remove(_targetId);
    setState(() => _isBlocked = false);
    _showMessage('Account unblocked on this device for this session.');
  }

  void _showEditProfileUnavailable() {
    _showMessage(
      'Profile editing is not connected to an account data source yet.',
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ProfileActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  const _ProfileActionButton({
    required this.label,
    required this.icon,
    required this.primary,
    required this.onTap,
  });

  @override
  State<_ProfileActionButton> createState() => _ProfileActionButtonState();
}

class _ProfileActionButtonState extends State<_ProfileActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = reduceMotion ? Duration.zero : AuroraMotion.micro;
    final background = widget.primary ? colors.brandViolet : colors.surface;
    final foreground = widget.primary ? colors.onBrandViolet : colors.textPrimary;

    return AnimatedScale(
      scale: _pressed && !reduceMotion ? 0.975 : 1,
      duration: duration,
      curve: AuroraMotion.microCurve,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onTap();
          },
          onHighlightChanged: (value) => setState(() => _pressed = value),
          splashColor: foreground.withOpacity(0.08),
          child: AnimatedContainer(
            duration: duration,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: widget.primary ? colors.brandViolet : colors.divider,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: duration,
                  child: Icon(
                    widget.icon,
                    key: ValueKey(widget.icon),
                    size: 17,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: AnimatedSwitcher(
                    duration: duration,
                    switchInCurve: AuroraMotion.standardCurve,
                    child: Text(
                      widget.label,
                      key: ValueKey(widget.label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ProfileTextStyles.labelMedium.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final Color? iconColor;
  final VoidCallback onTap;

  const _PreviewTile({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(11),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Icon(icon,
                  color: iconColor ?? colors.textPrimary.withOpacity(0.72),
                  size: 31),
            ),
            Positioned(
              left: 8,
              bottom: 7,
              child: Row(
                children: [
                  Icon(Icons.play_arrow_rounded,
                      color: colors.textPrimary, size: 14),
                  const SizedBox(width: 2),
                  Text(label,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        shadows: [
                          Shadow(
                            color: colors.background.withOpacity(0.5),
                            blurRadius: 4,
                          ),
                        ],
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final AuroraColorTokens colors;

  _TabBarDelegate({required this.tabBar, required this.colors});

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(bottom: BorderSide(color: colors.divider)),
      ),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar || oldDelegate.colors != colors;
}
