import 'dart:async';

import 'package:flutter/material.dart';

import '../models/chat_conversation.dart';
import '../models/chat_enums.dart';
import '../models/chat_media.dart';
import '../models/chat_message.dart';
import '../models/chat_user.dart';
import '../services/chat_media_service.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import 'chat_interactive_controls.dart';
import 'chat_media_widgets.dart';

/// Interactive Telegram + Instagram Direct hybrid message bubble featuring:
/// - Direct finger-tracking swipe-to-reply with one-time threshold haptic and
///   spring-back settling,
/// - Double-tap quick reaction with localized floating feedback at tap offset,
/// - Long-press context menu,
/// - Rich media albums, inline video, circular video notes, voice waveforms,
///   polls, files, locations, contacts, and stickers,
/// - Delivery ticks, failure retry, edited/pinned/starred cues, and channel view
///   counters.
class ChatMessageBubble extends StatefulWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.conversation,
    required this.currentUserId,
    required this.isMine,
    required this.mediaService,
    required this.isSelectionMode,
    required this.isSelected,
    required this.isHighlighted,
    this.sender,
    this.replySenderName,
    this.showSenderHeader = false,
    this.showTail = true,
    this.onReplySwipe,
    this.onDoubleTapReact,
    this.onLongPressMenu,
    this.onToggleSelection,
    this.onToggleReaction,
    this.onVotePoll,
    this.onRetry,
    this.onTapReplyPreview,
    this.onOpenMediaLightbox,
    this.onTapSender,
  });

  final ChatMessage message;
  final ChatConversation conversation;
  final String currentUserId;
  final bool isMine;
  final ChatMediaService mediaService;
  final bool isSelectionMode;
  final bool isSelected;
  final bool isHighlighted;
  final ChatUser? sender;
  final String? replySenderName;
  final bool showSenderHeader;
  final bool showTail;
  final VoidCallback? onReplySwipe;
  final VoidCallback? onDoubleTapReact;
  final VoidCallback? onLongPressMenu;
  final VoidCallback? onToggleSelection;
  final void Function(String emoji)? onToggleReaction;
  final void Function(String optionId)? onVotePoll;
  final VoidCallback? onRetry;
  final void Function(String messageId)? onTapReplyPreview;
  final void Function(List<ChatMediaAttachment> attachments, int initialIndex)?
      onOpenMediaLightbox;
  final VoidCallback? onTapSender;

  @override
  State<ChatMessageBubble> createState() => _ChatMessageBubbleState();
}

class _ChatMessageBubbleState extends State<ChatMessageBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _swipeController;
  double _swipeOffset = 0.0;
  bool _thresholdCrossed = false;
  bool _isSwiping = false;
  Offset? _burstOffset;
  int _burstKey = 0;
  Timer? _burstTimer;
  double _lastTapUpMs = 0;

  bool get _canSwipeReply =>
      !widget.isSelectionMode &&
      widget.onReplySwipe != null &&
      widget.message.kind != MessageKind.system &&
      !widget.message.isDeleted;

  @override
  void initState() {
    super.initState();
    _swipeController = AnimationController(
      vsync: this,
      value: 0.0,
      lowerBound: -ChatMetrics.swipeReplyMaxOffset,
      upperBound: ChatMetrics.swipeReplyMaxOffset,
    )..addListener(_onSpringTick);
  }

  void _onSpringTick() {
    if (!mounted) return;
    setState(() {
      _swipeOffset = _swipeController.value;
    });
  }

  @override
  void dispose() {
    _burstTimer?.cancel();
    _swipeController
      ..removeListener(_onSpringTick)
      ..dispose();
    super.dispose();
  }

  void _handleHorizontalDragStart(DragStartDetails details) {
    if (!_canSwipeReply) return;
    _swipeController.stop();
    _isSwiping = true;
    _thresholdCrossed = false;
  }

  void _handleHorizontalDragUpdate(DragUpdateDetails details) {
    if (!_canSwipeReply || !_isSwiping) return;
    final direction = Directionality.of(context);
    // In LTR swipe right (+dx); in RTL swipe left (-dx) so the bubble glides
    // inward toward the opposite side of the row.
    final signedDelta =
        direction == TextDirection.rtl ? -details.delta.dx : details.delta.dx;
    var next = _swipeOffset + signedDelta;
    if (next < 0) {
      // Soft rubber-band resistance against reverse over-drag.
      next = (next * 0.2).clamp(-18.0, 0.0);
    } else if (next > ChatMetrics.swipeReplyMaxOffset) {
      final excess = next - ChatMetrics.swipeReplyMaxOffset;
      next = ChatMetrics.swipeReplyMaxOffset + (excess * 0.22);
    }

    if (!_thresholdCrossed && next >= ChatMetrics.swipeReplyThreshold) {
      _thresholdCrossed = true;
      ChatHaptics.selection();
    } else if (_thresholdCrossed && next < ChatMetrics.swipeReplyThreshold * 0.85) {
      _thresholdCrossed = false;
    }

    setState(() => _swipeOffset = next);
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    if (!_isSwiping) return;
    _isSwiping = false;
    final triggered = _swipeOffset >= ChatMetrics.swipeReplyThreshold;
    if (triggered) {
      widget.onReplySwipe?.call();
    }
    _animateSpringBack(details.primaryVelocity ?? 0.0);
  }

  void _animateSpringBack(double velocity) {
    if (ChatMotion.isReducedMotion(context)) {
      _swipeController.value = 0.0;
      setState(() => _swipeOffset = 0.0);
      return;
    }
    _swipeController.animateWith(
      ChatMotion.createSwipeSpring(
        currentOffset: _swipeOffset,
        velocity: velocity * 0.35,
      ),
    );
  }

  void _handleDoubleTapAt(Offset localOffset) {
    if (widget.isSelectionMode || widget.message.isDeleted) return;
    if (widget.onDoubleTapReact != null) {
      ChatHaptics.light();
      widget.onDoubleTapReact!.call();
      if (!ChatMotion.isReducedMotion(context)) {
        _burstTimer?.cancel();
        setState(() {
          _burstOffset = localOffset;
          _burstKey++;
        });
        _burstTimer = Timer(const Duration(milliseconds: 520), () {
          if (mounted) {
            setState(() => _burstOffset = null);
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ChatThemeData.of(context);
    final palette = theme.palette;
    final msg = widget.message;

    if (msg.kind == MessageKind.system) {
      return _SystemMessageChip(text: msg.text);
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxBubbleWidth =
        (screenWidth * ChatMetrics.maxBubbleWidthFraction).clamp(220.0, 440.0);

    final bubbleChild = _buildBubbleBody(context, maxBubbleWidth, theme);

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: widget.isMine ? 44 : 12,
        end: widget.isMine ? 12 : 44,
        top: widget.showTail ? 6 : 2,
        bottom: widget.showTail ? 4 : 2,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: _canSwipeReply ? _handleHorizontalDragStart : null,
        onHorizontalDragUpdate:
            _canSwipeReply ? _handleHorizontalDragUpdate : null,
        onHorizontalDragEnd: _canSwipeReply ? _handleHorizontalDragEnd : null,
        onHorizontalDragCancel: _canSwipeReply
            ? () {
                _isSwiping = false;
                _animateSpringBack(0.0);
              }
            : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            // Swipe-to-reply affordance revealed behind the moving bubble.
            if (_swipeOffset > 4)
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Opacity(
                    opacity: (_swipeOffset / ChatMetrics.swipeReplyThreshold)
                        .clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: _thresholdCrossed ? 1.12 : 0.88,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: _thresholdCrossed
                              ? palette.actionPrimary
                              : palette.surfaceRaised,
                          shape: BoxShape.circle,
                          border: Border.all(color: palette.outline),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.reply_rounded,
                          size: 18,
                          color: _thresholdCrossed
                              ? palette.onActionPrimary
                              : palette.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Transform.translate(
              offset: Offset(_swipeOffset, 0),
              child: Row(
                mainAxisAlignment: widget.isMine
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  if (widget.isSelectionMode) ...<Widget>[
                    _SelectionIndicator(selected: widget.isSelected),
                    const SizedBox(width: ChatSpacing.xs),
                  ],
                  if (!widget.isMine &&
                      widget.conversation.isGroup &&
                      widget.showTail) ...<Widget>[
                    GestureDetector(
                      onTap: widget.onTapSender,
                      child: ChatAvatar(
                        initials: widget.sender?.initials ?? '?',
                        size: ChatMetrics.avatarXs,
                        imageUrl: widget.sender?.avatarUrl,
                        signatureColors: widget.sender?.avatarSignature ??
                            const <int>[0xFF2B3038, 0xFF13161B],
                      ),
                    ),
                    const SizedBox(width: ChatSpacing.xs),
                  ],
                  Flexible(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (TapDownDetails details) {
                        final nowMs = DateTime.now().millisecondsSinceEpoch.toDouble();
                        if (nowMs - _lastTapUpMs <= ChatMetrics.doubleTapWindowMs) {
                          _lastTapUpMs = 0;
                          _handleDoubleTapAt(details.localPosition);
                        } else {
                          _lastTapUpMs = nowMs;
                        }
                      },
                      onTap: widget.isSelectionMode
                          ? widget.onToggleSelection
                          : null,
                      onLongPress: widget.isSelectionMode
                          ? widget.onToggleSelection
                          : () {
                              ChatHaptics.medium();
                              widget.onLongPressMenu?.call();
                            },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          bubbleChild,
                          if (_burstOffset != null)
                            Positioned(
                              left: _burstOffset!.dx - 18,
                              top: _burstOffset!.dy - 24,
                              child: IgnorePointer(
                                child: _FloatingReactionBurst(
                                  key: ValueKey<int>(_burstKey),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBubbleBody(
    BuildContext context,
    double maxBubbleWidth,
    ChatThemeData theme,
  ) {
    final palette = theme.palette;
    final reduced = ChatMotion.isReducedMotion(context);
    final msg = widget.message;
    final isSticker = msg.kind == MessageKind.sticker && msg.sticker != null;
    final isCircularVideo =
        msg.kind == MessageKind.videoNote && msg.primaryAttachment != null;

    if (isSticker || isCircularVideo) {
      return Column(
        crossAxisAlignment:
            widget.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (isSticker)
            ChatStickerCard(sticker: msg.sticker!)
          else
            ChatCircularVideoNote(
              messageId: msg.id,
              attachment: msg.primaryAttachment!,
              mediaService: widget.mediaService,
            ),
          const SizedBox(height: 4),
          _MetaLine(
            message: msg,
            isMine: widget.isMine,
            onDarkSurface: false,
            onRetry: widget.onRetry,
          ),
          if (msg.hasReactions) ...<Widget>[
            const SizedBox(height: 4),
            _ReactionRow(
              message: msg,
              currentUserId: widget.currentUserId,
              reactions: msg.reactions,
              onToggleReaction: widget.onToggleReaction,
            ),
          ],
        ],
      );
    }

    final bool isMediaHeavy =
        msg.kind == MessageKind.image || msg.kind == MessageKind.video;
    final Color bubbleColor = widget.isSelected
        ? palette.selectedOverlay
        : widget.isHighlighted
            ? palette.surfaceOverlay
            : (widget.isMine
                ? theme.outgoingBubbleColor
                : theme.incomingBubbleColor);

    final Color borderColor = widget.isSelected
        ? palette.actionPrimary
        : widget.isHighlighted
            ? palette.textSecondary
            : (widget.isMine
                ? theme.outgoingBubbleBorder
                : theme.incomingBubbleBorder);

    final Color fg = widget.isMine
        ? palette.onBubbleOutgoing
        : palette.onBubbleIncoming;
    final Color mutedFg = widget.isMine
        ? palette.onBubbleOutgoingMuted
        : palette.onBubbleIncomingMuted;

    final radius = theme.bubbleBorderRadius(isMine: widget.isMine);

    return AnimatedContainer(
      duration: reduced ? Duration.zero : ChatMotion.fast,
      curve: ChatMotion.standardCurve,
      constraints: BoxConstraints(
        maxWidth: isMediaHeavy ? maxBubbleWidth + 18 : maxBubbleWidth,
      ),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: radius,
        border: Border.all(
          color: borderColor,
          width: widget.isSelected || widget.isHighlighted ? 1.4 : 1.0,
        ),
      ),
      padding: EdgeInsets.all(isMediaHeavy ? 5 : ChatSpacing.sm),
      child: Column(
        crossAxisAlignment: isMediaHeavy
            ? CrossAxisAlignment.stretch
            : (widget.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start),
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (msg.isForwarded)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 6,
                end: 6,
                bottom: 4,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.forward_rounded, size: 13, color: mutedFg),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'معاد توجيهه من ${msg.forwardedFromName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ChatTypography.metadata.copyWith(color: mutedFg),
                    ),
                  ),
                ],
              ),
            ),
          if (widget.showSenderHeader && !widget.isMine && widget.conversation.isGroup)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 4,
                end: 4,
                bottom: 4,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      widget.sender?.displayName ?? 'عضو المجموعة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ChatTypography.metadata.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (widget.sender?.isVerified ?? false) ...<Widget>[
                    const SizedBox(width: 4),
                    ChatVerifiedBadge(size: 13, color: fg),
                  ],
                ],
              ),
            ),
          if (msg.replyTo != null)
            _ReplyPreviewBlock(
              reply: msg.replyTo!,
              resolvedSenderName: widget.replySenderName ?? msg.replyTo!.senderName,
              isMine: widget.isMine,
              onTap: () => widget.onTapReplyPreview?.call(msg.replyTo!.messageId),
            ),
          _buildPayload(context, maxBubbleWidth, fg, mutedFg),
          if (msg.failureReason != null && msg.status.isFailed)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 6, start: 4, end: 4),
              child: GestureDetector(
                onTap: widget.onRetry,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline_rounded,
                      size: 14,
                      color: palette.statusError,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${msg.failureReason} · إعادة المحاولة',
                        style: ChatTypography.metadata.copyWith(
                          color: palette.statusError,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: isMediaHeavy ? 4 : 5,
              start: isMediaHeavy ? 6 : 2,
              end: isMediaHeavy ? 6 : 2,
            ),
            child: _MetaLine(
              message: msg,
              isMine: widget.isMine,
              onDarkSurface: isMediaHeavy && msg.text.isEmpty,
              onRetry: widget.onRetry,
            ),
          ),
          if (msg.hasReactions) ...<Widget>[
            const SizedBox(height: 6),
            _ReactionRow(
              message: msg,
              currentUserId: widget.currentUserId,
              reactions: msg.reactions,
              isMine: widget.isMine,
              onToggleReaction: widget.onToggleReaction,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPayload(
    BuildContext context,
    double maxBubbleWidth,
    Color fg,
    Color mutedFg,
  ) {
    final msg = widget.message;
    final innerWidth = maxBubbleWidth;

    switch (msg.kind) {
      case MessageKind.text:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            msg.text,
            style: ChatTypography.body.copyWith(color: fg),
          ),
        );
      case MessageKind.image:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ChatMediaAlbumGrid(
              messageId: msg.id,
              attachments: msg.attachments,
              maxWidth: innerWidth,
              onOpenLightbox: (int idx) =>
                  widget.onOpenMediaLightbox?.call(msg.attachments, idx),
            ),
            if (msg.text.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 2),
                child: Text(
                  msg.text,
                  style: ChatTypography.body.copyWith(color: fg),
                ),
              ),
          ],
        );
      case MessageKind.video:
        final att = msg.primaryAttachment;
        if (att == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ChatInlineVideoCard(
              messageId: msg.id,
              attachment: att,
              mediaService: widget.mediaService,
              maxWidth: innerWidth,
              onSurfaceTap: widget.isSelectionMode
                  ? widget.onToggleSelection
                  : null,
              onOpenFullscreen: () =>
                  widget.onOpenMediaLightbox?.call(msg.attachments, 0),
            ),
            if (msg.text.trim().isNotEmpty || att.caption.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 2),
                child: Text(
                  msg.text.trim().isNotEmpty ? msg.text : att.caption,
                  style: ChatTypography.body.copyWith(color: fg),
                ),
              ),
          ],
        );
      case MessageKind.voice:
        final att = msg.primaryAttachment;
        if (att == null) return const SizedBox.shrink();
        return SizedBox(
          width: (innerWidth * 0.86).clamp(210.0, 290.0),
          child: ChatVoiceNoteBubble(
            messageId: msg.id,
            attachment: att,
            mediaService: widget.mediaService,
            isMine: widget.isMine,
          ),
        );
      case MessageKind.file:
        final att = msg.primaryAttachment;
        if (att == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ChatFileAttachmentCard(
              attachment: att,
              isMine: widget.isMine,
              onTap: () {
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(
                    content: Text(
                      'معاينة الملف: ${att.fileName ?? "ملف"} (${ChatMediaService.formatFileSize(att.fileSizeBytes)})',
                    ),
                  ),
                );
              },
            ),
            if (msg.text.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
                child: Text(
                  msg.text,
                  style: ChatTypography.body.copyWith(color: fg),
                ),
              ),
          ],
        );
      case MessageKind.poll:
        final poll = msg.poll;
        if (poll == null) return const SizedBox.shrink();
        return SizedBox(
          width: (innerWidth * 0.96).clamp(230.0, 340.0),
          child: ChatPollCard(
            poll: poll,
            currentUserId: widget.currentUserId,
            isMine: widget.isMine,
            onVote: (String optId) => widget.onVotePoll?.call(optId),
          ),
        );
      case MessageKind.location:
        final loc = msg.location;
        if (loc == null) return const SizedBox.shrink();
        return SizedBox(
          width: (innerWidth * 0.92).clamp(220.0, 310.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ChatLocationCard(location: loc, isMine: widget.isMine),
              if (msg.text.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
                  child: Text(
                    msg.text,
                    style: ChatTypography.body.copyWith(color: fg),
                  ),
                ),
            ],
          ),
        );
      case MessageKind.contact:
        final contact = msg.contact;
        if (contact == null) return const SizedBox.shrink();
        return SizedBox(
          width: (innerWidth * 0.92).clamp(220.0, 310.0),
          child: ChatContactCard(
            contact: contact,
            isMine: widget.isMine,
            onMessageTap: () {
              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                SnackBar(
                  content: Text('بدء محادثة مع ${contact.displayName}'),
                ),
              );
            },
          ),
        );
      case MessageKind.videoNote:
      case MessageKind.sticker:
      case MessageKind.system:
        return const SizedBox.shrink();
    }
  }
}

class _ReplyPreviewBlock extends StatelessWidget {
  const _ReplyPreviewBlock({
    required this.reply,
    required this.resolvedSenderName,
    required this.isMine,
    this.onTap,
  });

  final ChatReplyPreview reply;
  final String resolvedSenderName;
  final bool isMine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final fg =
        isMine ? palette.onBubbleOutgoing : palette.onBubbleIncoming;
    final muted = isMine
        ? palette.onBubbleOutgoingMuted
        : palette.onBubbleIncomingMuted;
    final barColor = isMine ? palette.onBubbleOutgoing : palette.replyBar;

    return Padding(
      padding: const EdgeInsets.only(bottom: ChatSpacing.xs),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ChatRadii.chip),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: fg.alphaFactor(0.08),
            borderRadius: BorderRadius.circular(ChatRadii.chip),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 3,
                height: 32,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(ChatRadii.pill),
                ),
              ),
              const SizedBox(width: ChatSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      resolvedSenderName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ChatTypography.metadata.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      reply.snippet,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ChatTypography.metadata.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReactionRow extends StatelessWidget {
  const _ReactionRow({
    required this.message,
    required this.currentUserId,
    required this.reactions,
    this.isMine = false,
    this.onToggleReaction,
  });

  final ChatMessage message;
  final String currentUserId;
  final List<ChatReaction> reactions;
  final bool isMine;
  final void Function(String emoji)? onToggleReaction;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);
    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: reactions.map((ChatReaction reaction) {
        final selected = reaction.reactedBy(currentUserId);
        return Semantics(
          button: true,
          selected: selected,
          label: 'تفاعل ${reaction.emoji} ${reaction.count}',
          child: GestureDetector(
            onTap: () {
              ChatHaptics.selection();
              onToggleReaction?.call(reaction.emoji);
            },
            child: AnimatedContainer(
              duration: reduced ? Duration.zero : ChatMotion.micro,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: selected
                    ? palette.actionPrimary
                    : palette.surfaceSubtle,
                borderRadius: BorderRadius.circular(ChatRadii.pill),
                border: Border.all(
                  color: selected ? palette.actionPrimary : palette.outline,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(reaction.emoji, style: const TextStyle(fontSize: 13)),
                  const SizedBox(width: 4),
                  Text(
                    '${reaction.count}',
                    style: ChatTypography.counter.copyWith(
                      color: selected
                          ? palette.onActionPrimary
                          : palette.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({
    required this.message,
    required this.isMine,
    required this.onDarkSurface,
    this.onRetry,
  });

  final ChatMessage message;
  final bool isMine;
  final bool onDarkSurface;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final muted = onDarkSurface
        ? Colors.white.alphaFactor(0.84)
        : (isMine ? palette.onBubbleOutgoingMuted : palette.onBubbleIncomingMuted);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        if (message.isPinned) ...<Widget>[
          Icon(Icons.push_pin_rounded, size: 12, color: muted),
          const SizedBox(width: 4),
        ],
        if (message.isStarred) ...<Widget>[
          Icon(Icons.star_rounded, size: 12, color: muted),
          const SizedBox(width: 4),
        ],
        if (message.isEdited) ...<Widget>[
          Text(
            'معدّلة',
            style: ChatTypography.metadata.copyWith(
              color: muted,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 4),
        ],
        if (message.viewCount > 0) ...<Widget>[
          Icon(Icons.visibility_outlined, size: 12, color: muted),
          const SizedBox(width: 3),
          Text(
            ChatMediaService.formatCompactCount(message.viewCount),
            style: ChatTypography.counter.copyWith(
              color: muted,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 5),
        ],
        Text(
          ChatMediaService.formatTimeOfDay(message.createdAt),
          style: ChatTypography.counter.copyWith(
            color: muted,
            fontSize: 11,
          ),
        ),
        if (isMine) ...<Widget>[
          const SizedBox(width: 4),
          _StatusTick(status: message.status, onRetry: onRetry),
        ],
      ],
    );
  }
}

class _StatusTick extends StatelessWidget {
  const _StatusTick({required this.status, this.onRetry});

  final MessageDeliveryStatus status;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return switch (status) {
      MessageDeliveryStatus.sending => Icon(
          Icons.schedule_rounded,
          size: 14,
          color: palette.onBubbleOutgoingMuted,
        ),
      MessageDeliveryStatus.sent => Icon(
          Icons.check_rounded,
          size: 15,
          color: palette.onBubbleOutgoingMuted,
          semanticLabel: 'تم الإرسال',
        ),
      MessageDeliveryStatus.delivered => Icon(
          Icons.done_all_rounded,
          size: 15,
          color: palette.onBubbleOutgoingMuted,
          semanticLabel: 'تم التسليم',
        ),
      MessageDeliveryStatus.read => Icon(
          Icons.done_all_rounded,
          size: 15,
          color: palette.onBubbleOutgoing,
          semanticLabel: 'تمت القراءة',
        ),
      MessageDeliveryStatus.failed => GestureDetector(
          onTap: onRetry,
          child: Icon(
            Icons.error_outline_rounded,
            size: 15,
            color: palette.statusError,
            semanticLabel: 'فشل الإرسال — إعادة المحاولة',
          ),
        ),
    };
  }
}

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return AnimatedContainer(
      duration: ChatMotion.effectiveDuration(context, ChatMotion.micro),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? palette.actionPrimary : Colors.transparent,
        border: Border.all(
          color: selected ? palette.actionPrimary : palette.outline,
          width: 1.6,
        ),
      ),
      alignment: Alignment.center,
      child: selected
          ? Icon(Icons.check_rounded, size: 14, color: palette.onActionPrimary)
          : null,
    );
  }
}

class _SystemMessageChip extends StatelessWidget {
  const _SystemMessageChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: ChatSpacing.xs),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: palette.surfaceSubtle,
          borderRadius: BorderRadius.circular(ChatRadii.pill),
          border: Border.all(color: palette.outlineSubtle),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: ChatTypography.metadata.copyWith(color: palette.textSecondary),
        ),
      ),
    );
  }
}

class _FloatingReactionBurst extends StatefulWidget {
  const _FloatingReactionBurst({super.key});

  @override
  State<_FloatingReactionBurst> createState() => _FloatingReactionBurstState();
}

class _FloatingReactionBurstState extends State<_FloatingReactionBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final scale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.4, end: 1.25)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.25, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 55,
      ),
    ]).animate(_controller);
    final opacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
      ),
    );
    final rise = Tween<double>(begin: 0.0, end: -22.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return Transform.translate(
          offset: Offset(0, rise.value),
          child: Opacity(
            opacity: opacity.value,
            child: Transform.scale(
              scale: scale.value,
              child: child,
            ),
          ),
        );
      },
      child: Icon(
        Icons.favorite_rounded,
        size: 32,
        color: palette.brightness == Brightness.dark
            ? Colors.white
            : palette.statusLive,
      ),
    );
  }
}
