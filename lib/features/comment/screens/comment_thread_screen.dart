import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_physics.dart';
import 'package:setrise/features/comment/adapters/comment_item_thread_mapper.dart';
import 'package:setrise/features/comment/controllers/comment_thread_controller.dart';
import 'package:setrise/features/comment/domain/comment_engagement.dart';
import 'package:setrise/features/comment/domain/comment_item.dart';
import 'package:setrise/features/comment/domain/comment_target.dart';
import 'package:setrise/features/comment/models/comment_thread_node.dart';
import 'package:setrise/features/comment/navigation/comment_deep_link.dart';
import 'package:setrise/features/comment/providers/comment_providers.dart';
import 'package:setrise/features/comment/widgets/comment_thread_view.dart';
import '../../user/screens/user_preview_sheet.dart';

/// Phase A-backed discussion UI for Set posts, Rize posts, News and Shop.
///
/// The current Phase A provider still uses a local demo viewer identity and an
/// in-memory repository. Replace those providers with authenticated identity
/// and an API-backed repository before shipping this screen to production.
class CommentThreadScreen extends ConsumerStatefulWidget {
  const CommentThreadScreen({
    super.key,
    required this.target,
    this.focusCommentId,
    this.contentOwnerId,
    this.isVerifiedUser,
    this.onOpenProfile,
    this.onShareComment,
  });

  final CommentTarget target;
  final String? focusCommentId;
  final String? contentOwnerId;
  final bool Function(String userId)? isVerifiedUser;
  final CommentThreadProfileCallback? onOpenProfile;
  final ValueChanged<CommentItem>? onShareComment;

  @override
  ConsumerState<CommentThreadScreen> createState() =>
      _CommentThreadScreenState();
}

class _CommentThreadScreenState extends ConsumerState<CommentThreadScreen> {
  final _composerController = TextEditingController();
  final _composerFocusNode = FocusNode();
  final _scrollController = ScrollController();

  CommentItem? _replyTarget;
  CommentItem? _focusedRoot;
  CommentItem? _focusedItem;
  bool _sending = false;
  bool _loadingFocus = false;
  String? _focusError;

  @override
  void initState() {
    super.initState();
    if (widget.focusCommentId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadFocusedThread());
    }
  }

  @override
  void dispose() {
    _composerController.dispose();
    _composerFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  CommentThreadController _controller() =>
      ref.read(commentThreadControllerProvider(widget.target));

  Future<void> _loadFocusedThread() async {
    if (!mounted || _loadingFocus) return;
    setState(() {
      _loadingFocus = true;
      _focusError = null;
    });

    try {
      final controller = _controller();
      // Refresh first so the deep-link lookup belongs to the latest generation.
      await controller.ensureInitialLoaded();
      final selectedId = widget.focusCommentId!;
      final selected = await controller.fetchComment(selectedId);
      if (selected == null) throw StateError('Comment not found');

      final ancestry = <CommentItem>[selected];
      final visited = <String>{selected.id};
      var cursor = selected;
      while (cursor.parentId != null) {
        final parentId = cursor.parentId!;
        if (!visited.add(parentId)) {
          throw StateError('Invalid cyclic comment ancestry');
        }
        final parent = await controller.fetchComment(parentId);
        if (parent == null) break;
        ancestry.add(parent);
        cursor = parent;
      }

      final rootToSelected = ancestry.reversed.toList(growable: false);
      for (final pathItem in rootToSelected) {
        controller.cacheFetchedComment(pathItem);
      }
      for (var index = 0; index < rootToSelected.length; index++) {
        final parent = rootToSelected[index];
        if (parent.replyCount <= 0) continue;
        await controller.loadReplies(parent.id);

        // A deep-linked reply may not be in the first reply page. Fetch pages
        // until the next node in the ancestry is available or no pages remain.
        if (index + 1 < rootToSelected.length) {
          final nextId = rootToSelected[index + 1].id;
          var attempts = 0;
          while (controller.hasMoreReplies(parent.id) &&
              !(controller.replies[parent.id] ?? const <CommentItem>[])
                  .any((item) => item.id == nextId) &&
              attempts < 50) {
            final previousLength =
                (controller.replies[parent.id] ?? const <CommentItem>[]).length;
            await controller.loadMoreReplies(parent.id);
            final currentLength =
                (controller.replies[parent.id] ?? const <CommentItem>[]).length;
            attempts++;
            if (currentLength <= previousLength) break;
          }
          // Keep the direct-linked child available even if a stale cursor or
          // backend page boundary did not include it in the loaded page yet.
          controller.cacheFetchedComment(rootToSelected[index + 1]);
        }
      }

      if (!mounted) return;
      setState(() {
        _focusedRoot = rootToSelected.first;
        _focusedItem = selected;
        _replyTarget = selected.isDeleted ? null : selected;
      });
    } catch (error) {
      if (mounted) setState(() => _focusError = error.toString());
    } finally {
      if (mounted) setState(() => _loadingFocus = false);
    }
  }

  List<CommentThreadNode> _buildTree(CommentThreadController controller) {
    final roots = _focusedRoot == null
        ? controller.comments
        : <CommentItem>[_focusedRoot!];
    return commentItemsToThreadNodes(
      roots,
      controller.replies,
      contentOwnerId: widget.contentOwnerId ?? widget.target.ownerId,
      isVerifiedUser: widget.isVerifiedUser,
    );
  }

  Future<void> _sendComment() async {
    final text = _composerController.text.trim();
    if (_sending || text.isEmpty) return;

    setState(() => _sending = true);
    try {
      final controller = _controller();
      final target = _replyTarget ?? _focusedItem;
      if (target == null) {
        await controller.createComment(text);
      } else {
        await controller.createReply(target.id, text);
      }
      if (!mounted) return;
      _composerController.clear();
      HapticFeedback.lightImpact();
      setState(() => _replyTarget = _focusedItem);
      _composerFocusNode.unfocus();
    } catch (error) {
      if (mounted) _showMessage('Could not send comment: $error');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _startReply(CommentThreadNode node) {
    final controller = _controller();
    final item = controller.findLoadedComment(node.id);
    if (item == null || item.isDeleted) {
      _showMessage('Load this comment before replying.');
      return;
    }
    setState(() => _replyTarget = item);
    _composerFocusNode.requestFocus();
  }

  Future<void> _toggleLike(CommentThreadNode node) async {
    final controller = _controller();
    final item = controller.findLoadedComment(node.id);
    if (item == null || item.isDeleted) return;
    HapticFeedback.lightImpact();
    final next = item.viewerEngagement.kind == CommentEngagementKind.like
        ? const CommentEngagement.none()
        : const CommentEngagement.like();
    await controller.setEngagement(node.id, next);
  }

  Future<void> _loadReplies(CommentThreadNode node) async {
    final controller = _controller();
    final loaded = controller.replies[node.id] ?? const <CommentItem>[];
    if (loaded.isEmpty) {
      await controller.loadReplies(node.id);
    } else {
      await controller.loadMoreReplies(node.id);
    }
  }

  void _openThread(CommentThreadNode node) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CommentThreadScreen(
          target: widget.target,
          focusCommentId: node.id,
          contentOwnerId: widget.contentOwnerId,
          isVerifiedUser: widget.isVerifiedUser,
          onOpenProfile: widget.onOpenProfile,
          onShareComment: widget.onShareComment,
        ),
      ),
    );
  }

  void _openProfile(CommentThreadAuthor author) {
    final callback = widget.onOpenProfile;
    if (callback != null) {
      callback(author);
      return;
    }

    // Use the app's existing profile preview instead of inventing follower or
    // post statistics. Real counts can be supplied once the profile provider
    // is available to this feature.
    showUserPreviewSheet(
      context,
      userId: author.id,
      userName: author.displayName,
      username: author.handle,
      avatarUrl: author.avatarUrl,
      isVerified: widget.isVerifiedUser?.call(author.id) ?? false,
      accent: AuroraColors.ofContext(context).brandViolet,
    );
  }

  void _showOptions(CommentThreadNode node) {
    final controller = _controller();
    final item = controller.findLoadedComment(node.id);
    if (item == null || item.isDeleted) return;
    HapticFeedback.selectionClick();

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            _optionTile(
              sheetContext,
              Icons.favorite_border_rounded,
              'Like',
              () => _runOption(
                sheetContext,
                () => controller.setEngagement(
                  item.id,
                  const CommentEngagement.like(),
                ),
              ),
            ),
            for (final emoji in const ['❤️', '😂', '😮', '😢', '🔥'])
              _optionTile(
                sheetContext,
                Icons.emoji_emotions_outlined,
                'React $emoji',
                () => _runOption(
                  sheetContext,
                  () => controller.setEngagement(
                    item.id,
                    CommentEngagement.reaction(emoji),
                  ),
                ),
              ),
            _optionTile(
              sheetContext,
              Icons.thumb_down_alt_outlined,
              'Dislike (private)',
              () => _runOption(
                sheetContext,
                () => controller.setEngagement(
                  item.id,
                  const CommentEngagement.dislike(),
                ),
              ),
            ),
            _optionTile(
              sheetContext,
              Icons.visibility_off_outlined,
              'Not interested',
              () => _runOption(
                sheetContext,
                () => controller.markNotInterested(item.id),
              ),
            ),
            _optionTile(
              sheetContext,
              Icons.reply_rounded,
              'Reply',
              () {
                Navigator.pop(sheetContext);
                _startReply(node);
              },
            ),
            _optionTile(
              sheetContext,
              item.isSaved ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined,
              item.isSaved ? 'Remove saved comment' : 'Save comment',
              () => _runOption(
                sheetContext,
                () => controller.toggleSaved(item.id),
              ),
            ),
            if (widget.onShareComment != null)
              _optionTile(
                sheetContext,
                Icons.share_outlined,
                'Share comment',
                () {
                  Navigator.pop(sheetContext);
                  widget.onShareComment!(item);
                },
              )
            else
              _optionTile(
                sheetContext,
                Icons.link_rounded,
                'Copy comment link',
                () async {
                  Navigator.pop(sheetContext);
                  await Clipboard.setData(
                    ClipboardData(
                      text: CommentDeepLink.forComment(target: widget.target, comment: item).toString(),
                    ),
                  );
                  _showMessage('Comment link copied');
                },
              ),
            if (item.authorId == controller.currentUserId)
              _optionTile(
                sheetContext,
                Icons.delete_outline_rounded,
                'Delete comment',
                () => _runOption(
                  sheetContext,
                  () => controller.deleteOwnComment(item.id),
                ),
                color: AuroraColors.ofContext(context).error,
              )
            else
              _optionTile(
                sheetContext,
                Icons.flag_outlined,
                'Report comment',
                () {
                  Navigator.pop(sheetContext);
                  _showReportReasons(item.id);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuickReactions(CommentThreadNode node) {
    final controller = _controller();
    final item = controller.findLoadedComment(node.id);
    if (item == null || item.isDeleted) return;

    HapticFeedback.mediumImpact();
    const reactions = ['❤️', '😂', '😮', '😢', '🔥'];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Quick reaction',
                style: Theme.of(sheetContext).textTheme.titleSmall,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final emoji in reactions)
                    Semantics(
                      button: true,
                      label: 'React $emoji',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          try {
                            await controller.setEngagement(
                              item.id,
                              CommentEngagement.reaction(emoji),
                            );
                            HapticFeedback.lightImpact();
                          } catch (error) {
                            if (mounted) {
                              _showMessage('Could not react: $error');
                            }
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 27),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.reply_rounded),
                title: const Text('Reply to this comment'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _startReply(node);
                },
              ),
              ListTile(
                leading: const Icon(Icons.more_horiz_rounded),
                title: const Text('More options'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showOptions(node);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: color == null ? null : TextStyle(color: color)),
      onTap: onTap,
      dense: true,
    );
  }

  Future<void> _runOption(
    BuildContext sheetContext,
    Future<void> Function() action,
  ) async {
    Navigator.pop(sheetContext);
    try {
      await action();
    } catch (error) {
      if (mounted) _showMessage('Action failed: $error');
    }
  }

  void _showReportReasons(String commentId) {
    const reasons = [
      'Spam',
      'Harassment or bullying',
      'Hate speech',
      'False information',
      'Inappropriate content',
      'Other',
    ];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Report comment'),
              subtitle: Text('Choose the reason for your report.'),
            ),
            for (final reason in reasons)
              ListTile(
                title: Text(reason),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  try {
                    await _controller().reportComment(
                      commentId,
                      reason: reason,
                    );
                    if (mounted) _showMessage('Report submitted');
                  } catch (error) {
                    if (mounted) _showMessage('Could not submit report: $error');
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(commentThreadControllerProvider(widget.target));
    final comments = _buildTree(controller);
    final title = widget.focusCommentId == null ? 'Comments' : 'Thread';
    final colors = AuroraColors.ofContext(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Text(
              widget.target.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_loadingFocus) const LinearProgressIndicator(minHeight: 2),
          if (_focusError != null)
            MaterialBanner(
              content: Text('Could not open thread: $_focusError'),
              actions: [
                TextButton(
                  onPressed: _loadFocusedThread,
                  child: const Text('Retry'),
                ),
              ],
            ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (widget.focusCommentId == null &&
                    notification.metrics.extentAfter < 320 &&
                    controller.hasMore &&
                    !controller.isLoadingMore) {
                  controller.loadMore();
                }
                return false;
              },
              child: RefreshIndicator(
                onRefresh: controller.loadInitial,
                child: ListView(
                  controller: _scrollController,
                  // A soft spring at the edges makes long comment threads feel
                  // less rigid without changing the scroll layout itself.
                  physics: const AuroraBouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  children: [
                    if (controller.status == CommentLoadStatus.loading &&
                        comments.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (controller.status == CommentLoadStatus.error &&
                        comments.isEmpty)
                      _InlineError(
                        message: controller.errorMessage ?? 'Unable to load comments',
                        onRetry: controller.loadInitial,
                      )
                    else
                      CommentThreadView(
                        comments: comments,
                        onLike: _toggleLike,
                        onReply: _startReply,
                        onOpenThread: _openThread,
                        onOpenProfile: _openProfile,
                        onMore: _showOptions,
                        onSave: (node) async {
                          try {
                            await _controller().toggleSaved(node.id);
                          } catch (error) {
                            if (mounted) _showMessage('Could not save comment: $error');
                          }
                        },
                        onShare: (node) {
                          final item = _controller().findLoadedComment(node.id);
                          if (item != null && widget.onShareComment != null) {
                            widget.onShareComment!(item);
                          } else {
                            _showOptions(node);
                          }
                        },
                        onSwipeRight: _toggleLike,
                        onSwipeLeft: _showOptions,
                        onLongPress: _showQuickReactions,
                        onLoadReplies: _loadReplies,
                        emptyState: _EmptyComments(onStart: () {
                          _composerFocusNode.requestFocus();
                        }),
                      ),
                    if (controller.isLoadingMore)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    if (controller.errorMessage != null && comments.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          controller.errorMessage!,
                          style: TextStyle(
                            color: colors.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          _buildComposer(),
        ],
      ),
    );
  }

  Widget _buildComposer() {
    final theme = Theme.of(context);
    final colors = AuroraColors.ofContext(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return SafeArea(
      top: false,
      child: Material(
        color: colors.surface,
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSize(
                duration: reduceMotion ? Duration.zero : AuroraMotion.standard,
                curve: AuroraMotion.standardCurve,
                alignment: Alignment.topCenter,
                child: _replyTarget == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(Icons.reply_rounded,
                                size: 16, color: colors.secondary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Replying to ${_replyTarget!.username.startsWith('@') ? _replyTarget!.username : '@${_replyTarget!.username}'}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Cancel reply',
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  setState(() => _replyTarget = _focusedItem),
                              icon: Icon(Icons.close_rounded,
                                  size: 18, color: colors.textSecondary),
                            ),
                          ],
                        ),
                      ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _composerController,
                      focusNode: _composerFocusNode,
                      enabled: !(_focusedItem?.isDeleted ?? false),
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: (_focusedItem?.isDeleted ?? false)
                            ? 'This comment was deleted'
                            : _replyTarget == null
                                ? 'Write a comment…'
                                : 'Reply to ${_replyTarget!.authorName}…',
                        isDense: true,
                        filled: true,
                        fillColor: colors.surfaceVariant,
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textDisabled,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                      ),
                      onSubmitted: (_) {
                        if (!(_focusedItem?.isDeleted ?? false)) _sendComment();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Send comment',
                    onPressed: _sending || (_focusedItem?.isDeleted ?? false)
                        ? null
                        : _sendComment,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.brandViolet,
                      foregroundColor: colors.onBrandViolet,
                      disabledBackgroundColor:
                          colors.brandViolet.withOpacity(0.12),
                      disabledForegroundColor: colors.textDisabled,
                      minimumSize: const Size(44, 44),
                    ),
                    icon: AnimatedSwitcher(
                      duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
                      child: _sending
                          ? const SizedBox(
                              key: ValueKey('sending'),
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              key: ValueKey('send'),
                              Icons.send_rounded,
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.cloud_off_outlined, color: colors.error, size: 32),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _EmptyComments extends StatelessWidget {
  const _EmptyComments({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
      child: Column(
        children: [
          Icon(
            Icons.forum_outlined,
            size: 44,
            color: colors.secondary,
          ),
          const SizedBox(height: 10),
          Text(
            'No comments yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Start the conversation with the first comment.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onStart,
            child: const Text('Write a comment'),
          ),
        ],
      ),
    );
  }
}
