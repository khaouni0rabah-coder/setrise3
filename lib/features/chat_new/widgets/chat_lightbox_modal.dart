import 'package:flutter/material.dart';

import '../models/chat_media.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_tokens.dart';
import 'chat_interactive_controls.dart';
import 'chat_media_widgets.dart';

/// Full-screen interactive media gallery & lightbox honoring SetRise Media
/// Gallery & Lightbox guardrails:
/// - Collision-safe Hero continuity per message + asset identity,
/// - Pinch-to-zoom and double-tap zoom via [InteractiveViewer],
/// - Vertical drag-to-dismiss only when at 1.0x base scale,
/// - Proportional scrim fade and spring-back on cancelled drags,
/// - Accessible explicit close button and system back dismissal.
class ChatMediaLightboxModal extends StatefulWidget {
  const ChatMediaLightboxModal({
    super.key,
    required this.messageId,
    required this.attachments,
    required this.initialIndex,
    this.onForward,
  });

  final String messageId;
  final List<ChatMediaAttachment> attachments;
  final int initialIndex;
  final VoidCallback? onForward;

  static Future<void> show(
    BuildContext context, {
    required String messageId,
    required List<ChatMediaAttachment> attachments,
    int initialIndex = 0,
    VoidCallback? onForward,
  }) {
    if (attachments.isEmpty) return Future<void>.value();
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: ChatMotion.effectiveDuration(
          context,
          ChatMotion.standard,
        ),
        reverseTransitionDuration: ChatMotion.effectiveDuration(
          context,
          ChatMotion.fast,
        ),
        pageBuilder: (_, __, ___) => ChatMediaLightboxModal(
          messageId: messageId,
          attachments: attachments,
          initialIndex: initialIndex.clamp(0, attachments.length - 1),
          onForward: onForward,
        ),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  State<ChatMediaLightboxModal> createState() => _ChatMediaLightboxModalState();
}

class _ChatMediaLightboxModalState extends State<ChatMediaLightboxModal>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _dismissController;
  late int _currentIndex;
  double _dismissOffsetY = 0.0;
  double _currentScale = 1.0;
  bool _isDraggingDismiss = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.attachments.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
    _dismissController = AnimationController(
      vsync: this,
      value: 0.0,
      lowerBound: 0.0,
      upperBound: 600.0,
    )..addListener(_onDismissTick);
  }

  void _onDismissTick() {
    if (!mounted) return;
    setState(() => _dismissOffsetY = _dismissController.value);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _dismissController
      ..removeListener(_onDismissTick)
      ..dispose();
    super.dispose();
  }

  void _handleVerticalDragStart(DragStartDetails details) {
    if (_currentScale > 1.03) return;
    _dismissController.stop();
    _isDraggingDismiss = true;
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    if (!_isDraggingDismiss || _currentScale > 1.03) return;
    final next = (_dismissOffsetY + details.delta.dy).clamp(-120.0, 560.0);
    setState(() => _dismissOffsetY = next);
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    if (!_isDraggingDismiss) return;
    _isDraggingDismiss = false;
    final velocity = details.primaryVelocity ?? 0.0;
    if (_dismissOffsetY.abs() >= ChatMetrics.lightboxDismissThreshold ||
        velocity.abs() >= 750) {
      ChatHaptics.light();
      Navigator.of(context).maybePop();
      return;
    }
    if (ChatMotion.isReducedMotion(context)) {
      setState(() => _dismissOffsetY = 0.0);
      return;
    }
    _dismissController.value = _dismissOffsetY.clamp(0.0, 600.0);
    _dismissController.animateWith(
      ChatMotion.createSwipeSpring(
        currentOffset: _dismissOffsetY.clamp(0.0, 600.0),
        velocity: velocity * 0.25,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dragProgress =
        (_dismissOffsetY.abs() / (ChatMetrics.lightboxDismissThreshold * 2.2))
            .clamp(0.0, 0.65);
    final scrimOpacity = 1.0 - dragProgress;
    final currentAttachment = widget.attachments[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.black.alphaFactor(scrimOpacity),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: _handleVerticalDragStart,
        onVerticalDragUpdate: _handleVerticalDragUpdate,
        onVerticalDragEnd: _handleVerticalDragEnd,
        onVerticalDragCancel: () {
          _isDraggingDismiss = false;
          setState(() => _dismissOffsetY = 0.0);
        },
        child: Transform.translate(
          offset: Offset(0, _dismissOffsetY),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              PageView.builder(
                controller: _pageController,
                physics: _currentScale > 1.03
                    ? const NeverScrollableScrollPhysics()
                    : const BouncingScrollPhysics(),
                itemCount: widget.attachments.length,
                onPageChanged: (int page) {
                  setState(() {
                    _currentIndex = page;
                    _currentScale = 1.0;
                  });
                },
                itemBuilder: (BuildContext context, int index) {
                  final att = widget.attachments[index];
                  return _ZoomableMediaPage(
                    messageId: widget.messageId,
                    attachment: att,
                    onScaleChanged: (double scale) {
                      if (_currentScale != scale) {
                        setState(() => _currentScale = scale);
                      }
                    },
                  );
                },
              ),
              // Top chrome with subtle grayscale scrim.
              PositionedDirectional(
                top: 0,
                start: 0,
                end: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.black.alphaFactor(0.72 * scrimOpacity),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ChatSpacing.sm,
                        vertical: ChatSpacing.xs,
                      ),
                      child: Row(
                        children: <Widget>[
                          ChatIconButton(
                            icon: Icons.close_rounded,
                            tooltip: 'إغلاق المعرض',
                            iconColor: Colors.white,
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          const SizedBox(width: ChatSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                if (widget.attachments.length > 1)
                                  Text(
                                    '${_currentIndex + 1} من ${widget.attachments.length}',
                                    style: ChatTypography.metadata.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                if (currentAttachment.fileName != null)
                                  Text(
                                    currentAttachment.fileName!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: ChatTypography.counter.copyWith(
                                      color: Colors.white.alphaFactor(0.75),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (widget.onForward != null)
                            ChatIconButton(
                              icon: Icons.forward_rounded,
                              tooltip: 'إعادة توجيه',
                              iconColor: Colors.white,
                              onPressed: () {
                                ChatHaptics.selection();
                                Navigator.of(context).maybePop();
                                widget.onForward?.call();
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Bottom caption overlay with grayscale scrim.
              if (currentAttachment.caption.trim().isNotEmpty)
                PositionedDirectional(
                  bottom: 0,
                  start: 0,
                  end: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: <Color>[
                          Colors.black.alphaFactor(0.78 * scrimOpacity),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          ChatSpacing.lg,
                          ChatSpacing.xl,
                          ChatSpacing.lg,
                          ChatSpacing.md,
                        ),
                        child: Text(
                          currentAttachment.caption,
                          style: ChatTypography.body.copyWith(
                            color: Colors.white.alphaFactor(scrimOpacity),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoomableMediaPage extends StatefulWidget {
  const _ZoomableMediaPage({
    required this.messageId,
    required this.attachment,
    required this.onScaleChanged,
  });

  final String messageId;
  final ChatMediaAttachment attachment;
  final ValueChanged<double> onScaleChanged;

  @override
  State<_ZoomableMediaPage> createState() => _ZoomableMediaPageState();
}

class _ZoomableMediaPageState extends State<_ZoomableMediaPage>
    with SingleTickerProviderStateMixin {
  final TransformationController _transformController =
      TransformationController();
  late final AnimationController _doubleTapController;
  Matrix4? _beginMatrix;
  Matrix4? _targetMatrix;

  @override
  void initState() {
    super.initState();
    _doubleTapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(_onDoubleTapTick);
  }

  void _onDoubleTapTick() {
    final begin = _beginMatrix;
    final end = _targetMatrix;
    if (begin != null && end != null) {
      _transformController.value = Matrix4Tween(
        begin: begin,
        end: end,
      ).transform(_doubleTapController.value);
      widget.onScaleChanged(_transformController.value.getMaxScaleOnAxis());
    }
  }

  @override
  void dispose() {
    _doubleTapController.removeListener(_onDoubleTapTick);
    _transformController.dispose();
    _doubleTapController.dispose();
    super.dispose();
  }

  void _handleDoubleTap(TapDownDetails details) {
    final isZoomed = _transformController.value.getMaxScaleOnAxis() > 1.1;
    final target = isZoomed
        ? Matrix4.identity()
        : (Matrix4.identity()..scale(2.2));
    _beginMatrix = _transformController.value.clone();
    _targetMatrix = target;
    if (ChatMotion.isReducedMotion(context)) {
      _transformController.value = target;
      widget.onScaleChanged(target.getMaxScaleOnAxis());
      return;
    }
    _doubleTapController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformController,
        minScale: 1.0,
        maxScale: 4.0,
        onInteractionUpdate: (_) {
          widget.onScaleChanged(_transformController.value.getMaxScaleOnAxis());
        },
        onInteractionEnd: (_) {
          final scale = _transformController.value.getMaxScaleOnAxis();
          if (scale < 1.04) {
            _transformController.value = Matrix4.identity();
            widget.onScaleChanged(1.0);
          }
        },
        child: Center(
          child: Hero(
            tag: widget.attachment.heroTag(widget.messageId),
            child: AspectRatio(
              aspectRatio: widget.attachment.aspectRatio,
              child: ChatMediaVisual(
                attachment: widget.attachment,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
