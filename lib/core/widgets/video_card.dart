/// Aurora UI v4.0 — Video Card (spec section 9.2).
///
/// Full-screen feed card, edge-to-edge, no radius. Action column on
/// the right (avatar 36px + 2px primary ring + content-adaptive glow,
/// 20px gaps, Like -> Comment -> Save -> Share icons at 30px with the
/// counter below in caption/textPrimary, 4px gap). Description area:
/// username + age, location pin + caption, description bodyMedium
/// maxLines 2 + "...more" (expandable on tap). Background gradient
/// rgba(0,0,0,0.6) -> transparent at 40% height, plus the
/// content-adaptive bottom gradient (section 5.3) when a content color
/// is supplied. Double-tap like: heart scales 0 -> 1.3 -> 1.0,
/// elasticOut, 600ms, medium haptic at start, at the tap coordinate
/// clamped 32px from any edge. Multi-photo posts use the Gallery
/// component in place of a single static image.
///
/// The video player itself is OUT of scope — the card takes a [child]
/// (the video surface) or an image provider; it never invents a player.
library;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_effects.dart';
import '../theme/app_icons.dart';
import '../theme/app_motion.dart';
import '../theme/app_physics.dart';
import '../theme/app_text_styles.dart';
import '../theme/gallery_widget.dart';
import 'aurora_cards.dart';

/// One action in the video card's right column.
class AuroraVideoAction {
  const AuroraVideoAction({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.isActive = false,
    this.onTap,
  });

  /// Outline icon (30px). [activeIcon] is the filled variant.
  final IconData icon;
  final IconData? activeIcon;

  /// Counter text below the icon (already formatted).
  final String label;

  /// Active state: same shape, filled — no size/position shift.
  final bool isActive;
  final VoidCallback? onTap;
}

/// Aurora Video Card (full-screen feed card).
class AuroraVideoCard extends StatefulWidget {
  const AuroraVideoCard({
    super.key,
    this.child,
    this.image,
    this.images,
    this.avatarImage,
    required this.username,
    this.age,
    this.location,
    this.description,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.savesCount = 0,
    this.sharesCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.onAvatarTap,
    this.onLike,
    this.onComment,
    this.onSave,
    this.onShare,
    this.onDoubleTap,
    this.contentColor,
  });

  /// Video surface (e.g. a VideoPlayer widget). Takes precedence over
  /// [images]/[image]. The card never builds a player itself.
  final Widget? child;

  /// Single static image (used when [child] and [images] are null).
  final ImageProvider? image;

  /// Multi-photo post: the Gallery component replaces the single
  /// static image (spec section 9.2).
  final List<ImageProvider>? images;

  /// Avatar picture (36px + 2px primary ring + adaptive glow).
  final ImageProvider? avatarImage;

  /// Username + age shown in the description area.
  final String username;
  final int? age;
  final String? location;
  final String? description;

  /// Action-column counters.
  final int likesCount;
  final int commentsCount;
  final int savesCount;
  final int sharesCount;

  final bool isLiked;
  final bool isSaved;

  final VoidCallback? onAvatarTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onSave;
  final VoidCallback? onShare;

  /// Fired on double-tap (in addition to the heart burst). When null,
  /// a double-tap calls [onLike] instead when the post is not liked.
  final VoidCallback? onDoubleTap;

  /// Raw dominant color of the media (optional). Clamped inside the
  /// card; drives the avatar glow, the like-burst tint and the
  /// content-adaptive bottom gradient.
  final Color? contentColor;

  @override
  State<AuroraVideoCard> createState() => _AuroraVideoCardState();
}

class _AuroraVideoCardState extends State<AuroraVideoCard>
    with SingleTickerProviderStateMixin,
        AuroraAdaptiveContentMixin<AuroraVideoCard> {
  late final AnimationController _heartController;
  late final Animation<double> _heartScale;
  Offset? _heartPosition;
  bool _descriptionExpanded = false;

  @override
  ImageProvider? get auroraContentImageProvider {
    if (widget.child != null) return null;
    if (widget.images != null && widget.images!.isNotEmpty) {
      return widget.images!.first;
    }
    return widget.image;
  }

  @override
  Color? get auroraContentColorOverride => widget.contentColor;

  @override
  void initState() {
    super.initState();
    // Double-tap heart: 0 -> 1.3 -> 1.0, elasticOut, 600ms.
    // A single 0 -> 1 elasticOut tween overshoots to ~1.3 by itself.
    _heartController = AnimationController(
      vsync: this,
      duration: AuroraMotion.doubleTapLike,
    );
    _heartScale = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _heartController,
        curve: AuroraMotion.bouncyCurve,
      ),
    );
    _heartController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _heartPosition = null);
        _heartController.reset();
      }
    });
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void _onDoubleTapDown(TapDownDetails details) {
    final size = context.size;
    if (size == null) return;
    final clamp = AuroraPhysics.doubleTapHeartEdgeClamp;
    final local = (context.findRenderObject() as RenderBox?)
            ?.globalToLocal(details.globalPosition) ??
        details.localPosition;
    final x = local.dx.clamp(clamp, size.width - clamp).toDouble();
    final y = local.dy.clamp(clamp, size.height - clamp).toDouble();
    AuroraHaptics.medium();
    setState(() => _heartPosition = Offset(x, y));
    _heartController.forward(from: 0);
    if (widget.onDoubleTap != null) {
      widget.onDoubleTap!();
    } else if (!widget.isLiked) {
      widget.onLike?.call();
    }
  }

  Color get _likeColor {
    final colors = AuroraColors.ofContext(context);
    final contentColor = auroraAdaptiveContentColor;
    if (contentColor == null) return colors.like;
    return AuroraContentColor.likeBurst(
      colors.like,
      AuroraContentColor.clamp(contentColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final rawContentColor = auroraAdaptiveContentColor;
    final clamped = rawContentColor == null
        ? null
        : AuroraContentColor.clamp(rawContentColor);
    final bottomPadding = MediaQuery.of(context).padding.bottom + 16;

    return GestureDetector(
      onDoubleTapDown: _onDoubleTapDown,
      child: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildMedia(colors),
            // Top scrim: rgba(0,0,0,0.6) -> transparent at 40%.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: FractionallySizedBox(
                widthFactor: 1,
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.40,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.fromRGBO(0, 0, 0, 0.6),
                        Color.fromRGBO(0, 0, 0, 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom scrim: content-adaptive when a color is known,
            // plain fallback otherwise.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: MediaQuery.of(context).disableAnimations
                    ? Duration.zero
                    : AuroraMotion.standard,
                curve: AuroraMotion.standardCurve,
                height: MediaQuery.of(context).size.height * 0.45,
                decoration: BoxDecoration(
                  gradient: clamped != null
                      ? AuroraContentColor.bottomGradient(clamped)
                      : AuroraContentColor.fallbackBottomGradient,
                ),
              ),
            ),
            // Action column (right).
            Positioned(
              right: 10,
              bottom: bottomPadding,
              child: AuroraVideoActionColumn(
                avatarImage: widget.avatarImage,
                contentColor: clamped,
                onAvatarTap: widget.onAvatarTap,
                actions: [
                  AuroraVideoAction(
                    icon: Icons.favorite_border_rounded,
                    activeIcon: Icons.favorite_rounded,
                    label:
                        AuroraFormatters.formatCount(widget.likesCount),
                    isActive: widget.isLiked,
                    onTap: widget.onLike,
                  ),
                  AuroraVideoAction(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: AuroraFormatters.formatCount(
                        widget.commentsCount),
                    onTap: widget.onComment,
                  ),
                  AuroraVideoAction(
                    icon: Icons.bookmark_border_rounded,
                    activeIcon: Icons.bookmark_rounded,
                    label:
                        AuroraFormatters.formatCount(widget.savesCount),
                    isActive: widget.isSaved,
                    onTap: widget.onSave,
                  ),
                  AuroraVideoAction(
                    icon: Icons.send_rounded,
                    label: AuroraFormatters.formatCount(
                        widget.sharesCount),
                    onTap: widget.onShare,
                  ),
                ],
              ),
            ),
            // Description area (bottom-left).
            Positioned(
              left: 14,
              right: 80,
              bottom: bottomPadding,
              child: AuroraVideoDescription(
                username: widget.username,
                age: widget.age,
                location: widget.location,
                description: widget.description,
                expanded: _descriptionExpanded,
                onToggleExpanded: widget.description == null
                    ? null
                    : () => setState(
                        () => _descriptionExpanded = !_descriptionExpanded),
              ),
            ),
            // Double-tap heart, exactly at the tap coordinate.
            if (_heartPosition != null)
              Positioned(
                left: _heartPosition!.dx - 60,
                top: _heartPosition!.dy - 60,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _heartScale,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _heartScale.value,
                        child: child,
                      );
                    },
                    child: Icon(
                      Icons.favorite_rounded,
                      color: _likeColor,
                      size: 120,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedia(AuroraColorTokens colors) {
    if (widget.child != null) return widget.child!;
    if (widget.images != null && widget.images!.length > 1) {
      return AuroraGallery(
        images: widget.images!,
        context: AuroraGalleryContext.feed,
      );
    }
    final provider = widget.images != null && widget.images!.isNotEmpty
        ? widget.images!.first
        : widget.image;
    if (provider == null) {
      return Container(color: colors.surfaceVariant);
    }
    return Image(
      image: provider,
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: MediaQuery.of(context).disableAnimations
                                      ? Duration.zero
                                      : AuroraMotion.imageCrossfade,
          curve: Curves.linear,
          child: child,
        );
      },
      errorBuilder: (context, error, stackTrace) =>
          const AuroraBrokenImage(),
    );
  }
}

/// The video card's right action column (spec section 9.2).
///
/// Avatar 36px + 2px primary ring + soft content-adaptive glow
/// (6–8% opacity, 8px blur), then 20px gaps between the Like ->
/// Comment -> Save -> Share actions. Icon 30px, counter below in
/// caption/textPrimary, 4px gap.
class AuroraVideoActionColumn extends StatelessWidget {
  const AuroraVideoActionColumn({
    super.key,
    this.avatarImage,
    this.contentColor,
    this.onAvatarTap,
    required this.actions,
  });

  final ImageProvider? avatarImage;

  /// Already-clamped content color (or null). Drives the avatar glow.
  final Color? contentColor;
  final VoidCallback? onAvatarTap;
  final List<AuroraVideoAction> actions;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final children = <Widget>[
      GestureDetector(
        onTap: onAvatarTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.primary, width: 2),
            boxShadow: contentColor == null
                ? null
                : [AuroraContentColor.avatarGlow(contentColor!)],
            color: colors.surfaceVariant,
          ),
          child: ClipOval(
            child: avatarImage == null
                ? Icon(Icons.person_rounded,
                    color: colors.textPrimary, size: 20)
                : Image(
                    image: avatarImage!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.person_rounded,
                      color: colors.textPrimary,
                      size: 20,
                    ),
                  ),
          ),
        ),
      ),
    ];
    for (var i = 0; i < actions.length; i++) {
      children.add(const SizedBox(height: 20));
      children.add(_ActionItem(action: actions[i]));
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({required this.action});

  final AuroraVideoAction action;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final iconColor = action.isActive ? colors.like : Colors.white;
    return GestureDetector(
      onTap: action.onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Icon(
                action.isActive
                    ? (action.activeIcon ?? action.icon)
                    : action.icon,
                color: iconColor,
                size: AuroraIcons.videoActionSize,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            action.label,
            style: AuroraTextStyles.caption.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// The video card's description area (spec section 9.2).
///
/// Username + age, location pin icon + caption, description
/// bodyMedium maxLines 2 + "...more" (expandable on tap).
class AuroraVideoDescription extends StatelessWidget {
  const AuroraVideoDescription({
    super.key,
    required this.username,
    this.age,
    this.location,
    this.description,
    this.expanded = false,
    this.onToggleExpanded,
  });

  final String username;
  final int? age;
  final String? location;
  final String? description;

  /// True once the user tapped "...more".
  final bool expanded;
  final VoidCallback? onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          age == null ? username : '$username, $age',
          style: AuroraTextStyles.username.copyWith(color: Colors.white),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (location != null) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on_rounded,
                  color: Colors.white, size: 14),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  location!,
                  style: AuroraTextStyles.caption
                      .copyWith(color: Colors.white.withOpacity(0.9)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
        if (description != null) ...[
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onToggleExpanded,
            child: Text(
              description!,
              style: AuroraTextStyles.bodyMedium
                  .copyWith(color: Colors.white),
              maxLines: expanded ? null : 2,
              overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
          ),
          if (!expanded && onToggleExpanded != null)
            GestureDetector(
              onTap: onToggleExpanded,
              child: Text(
                '...more',
                style: AuroraTextStyles.bodyMedium.copyWith(
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ],
    );
  }
}
