import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../models/live_room_model.dart';

class SwipeCard extends StatefulWidget {
  final LiveRoomModel room;
  final bool isTop;
  final VoidCallback onSwipeRight;
  final VoidCallback onSwipeLeft;
  final VoidCallback onTap;

  const SwipeCard({
    super.key,
    required this.room,
    required this.isTop,
    required this.onSwipeRight,
    required this.onSwipeLeft,
    required this.onTap,
  });

  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _exitController;
  double _dragX = 0;
  double _animationFrom = 0;
  double _animationTo = 0;
  bool _isDragging = false;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _exitController = AnimationController(
      vsync: this,
      duration: AuroraMotion.standard,
    );
  }

  @override
  void didUpdateWidget(covariant SwipeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.room.id != widget.room.id) {
      _dragX = 0;
      _isDragging = false;
      _isAnimating = false;
      _exitController.reset();
    }
  }

  @override
  void dispose() {
    _exitController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!widget.isTop || _isAnimating) return;
    setState(() {
      _dragX += details.delta.dx;
      _isDragging = true;
    });
  }

  Future<void> _onPanEnd(DragEndDetails details) async {
    if (!widget.isTop || _isAnimating) return;
    final width = MediaQuery.sizeOf(context).width;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final passedDistance = _dragX.abs() > width * 0.30;
    final passedVelocity = velocity.abs() > 900 && _dragX.abs() > 36;

    if (passedDistance || passedVelocity) {
      final direction = _dragX == 0 ? (velocity >= 0 ? 1.0 : -1.0) : _dragX.sign;
      await _animateOut(direction, width);
      return;
    }
    await _animateBack();
  }

  Future<void> _animateOut(double direction, double width) async {
    if (_isAnimating) return;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      if (direction > 0) {
        widget.onSwipeRight();
      } else {
        widget.onSwipeLeft();
      }
      return;
    }

    _animationFrom = _dragX;
    _animationTo = direction * (width + 48);
    setState(() {
      _isAnimating = true;
      _isDragging = false;
    });
    await _exitController.forward(from: 0);
    if (!mounted) return;
    if (direction > 0) {
      widget.onSwipeRight();
    } else {
      widget.onSwipeLeft();
    }
  }

  Future<void> _animateBack() async {
    if (_isAnimating) return;
    if (MediaQuery.of(context).disableAnimations) {
      setState(() {
        _dragX = 0;
        _isDragging = false;
      });
      return;
    }

    _animationFrom = _dragX;
    _animationTo = 0;
    setState(() => _isAnimating = true);
    await _exitController.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _dragX = 0;
      _isDragging = false;
      _isAnimating = false;
    });
    _exitController.reset();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final width = MediaQuery.sizeOf(context).width;

    return GestureDetector(
      onTap: (!widget.isTop || _isAnimating) ? null : widget.onTap,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      onPanCancel: () => _animateBack(),
      child: AnimatedBuilder(
        animation: _exitController,
        child: _buildCard(colors),
        builder: (context, child) {
          final progress = _isAnimating
              ? AuroraMotion.standardCurve.transform(_exitController.value)
              : 0.0;
          final dragX = _isAnimating
              ? _animationFrom + (_animationTo - _animationFrom) * progress
              : _dragX;
          final rotation = ((dragX / width).clamp(-1.0, 1.0) * 0.10).toDouble();
          return Transform.translate(
            offset: Offset(dragX, 0),
            child: Transform.rotate(angle: rotation, child: child),
          );
        },
      ),
    );
  }

  Widget _buildCard(AuroraColorTokens colors) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: colors.surfaceVariant,
        border: Border.all(color: colors.divider),
        boxShadow: _isDragging
            ? [
                BoxShadow(
                  color: colors.brandViolet.withOpacity(0.18),
                  blurRadius: 24,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
          aspectRatio: 0.70,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: colors.surface,
                child: Center(
                  child: Text(
                    widget.room.thumbnailEmoji ?? '🔴',
                    style: const TextStyle(fontSize: 80),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 14,
                start: 14,
                child: _LiveBadge(startColor: colors.success, endColor: colors.info),
              ),
              PositionedDirectional(
                top: 14,
                end: 14,
                child: _ViewerBadge(
                  count: widget.room.viewerCount,
                  surface: colors.surface.withOpacity(0.88),
                  foreground: colors.textPrimary,
                  secondary: colors.textSecondary,
                ),
              ),
              PositionedDirectional(
                bottom: 0,
                start: 0,
                end: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 44, 16, 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.82),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: colors.brandViolet,
                            foregroundColor: colors.onBrandViolet,
                            child: Text(
                              widget.room.hostAvatar,
                              style: const TextStyle(fontSize: 17),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              widget.room.hostName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.room.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      if (widget.room.category != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          widget.room.category!,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.78),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_isDragging && _dragX.abs() > 48)
                PositionedDirectional(
                  top: 62,
                  start: _dragX > 0 ? 18 : null,
                  end: _dragX < 0 ? 18 : null,
                  child: Transform.rotate(
                    angle: _dragX > 0 ? -0.08 : 0.08,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.secondary, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _dragX > 0
                                ? Icons.arrow_forward_rounded
                                : Icons.arrow_back_rounded,
                            color: colors.secondary,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'التالي',
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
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

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.startColor, required this.endColor});

  final Color startColor;
  final Color endColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [startColor, endColor]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, color: Colors.white, size: 6),
            SizedBox(width: 5),
            Text(
              'LIVE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewerBadge extends StatelessWidget {
  const _ViewerBadge({
    required this.count,
    required this.surface,
    required this.foreground,
    required this.secondary,
  });

  final int count;
  final Color surface;
  final Color foreground;
  final Color secondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.visibility_outlined, size: 13, color: secondary),
          const SizedBox(width: 5),
          Text(
            '$count',
            style: TextStyle(
              color: foreground,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
