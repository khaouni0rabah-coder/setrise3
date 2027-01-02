import 'dart:math';

import 'package:flutter/material.dart';

import '../models/chat_enums.dart';
import '../models/chat_media.dart';
import '../services/chat_media_service.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import 'chat_interactive_controls.dart';

/// Renders a single media surface with reserved layout space, real network
/// image loading + local retry fallback, or deterministic editorial procedural
/// artwork when running offline without remote media URLs.
class ChatMediaVisual extends StatefulWidget {
  const ChatMediaVisual({
    super.key,
    required this.attachment,
    this.fit = BoxFit.cover,
    this.showDurationBadge = false,
    this.borderRadius = BorderRadius.zero,
  });

  final ChatMediaAttachment attachment;
  final BoxFit fit;
  final bool showDurationBadge;
  final BorderRadiusGeometry borderRadius;

  @override
  State<ChatMediaVisual> createState() => _ChatMediaVisualState();
}

class _ChatMediaVisualState extends State<ChatMediaVisual> {
  int _retryNonce = 0;
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final theme = ChatThemeData.of(context);
    final palette = theme.palette;
    final att = widget.attachment;
    final remoteSource = (att.thumbnailUrl != null && att.thumbnailUrl!.isNotEmpty)
        ? att.thumbnailUrl!
        : att.url;

    Widget content;
    if (remoteSource != null && remoteSource.isNotEmpty) {
      if (_failed) {
        content = Container(
          color: palette.surfaceSubtle,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.broken_image_outlined,
                color: palette.textTertiary,
                size: 24,
              ),
              const SizedBox(height: ChatSpacing.xs),
              TextButton(
                onPressed: () {
                  setState(() {
                    _failed = false;
                    _retryNonce++;
                  });
                },
                child: Text(
                  'إعادة المحاولة',
                  style: ChatTypography.metadata.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      } else {
        content = Image.network(
          remoteSource,
          key: ValueKey<String>('$remoteSource#$_retryNonce'),
          fit: widget.fit,
          loadingBuilder: (
            BuildContext context,
            Widget child,
            ImageChunkEvent? progress,
          ) {
            if (progress == null) return child;
            return Container(
              color: palette.surfaceSubtle,
              alignment: Alignment.center,
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: palette.textSecondary,
                ),
              ),
            );
          },
          errorBuilder: (_, __, ___) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && !_failed) {
                setState(() => _failed = true);
              }
            });
            return Container(color: palette.surfaceSubtle);
          },
        );
      }
    } else {
      content = CustomPaint(
        painter: _EditorialMediaPainter(
          seed: att.proceduralSeed,
          isDark: theme.isDark,
          isVideo: att.type == MediaAssetType.video ||
              att.type == MediaAssetType.videoNote,
        ),
        child: const SizedBox.expand(),
      );
    }

    return ClipPath(
      clipper: _BorderRadiusClipper(widget.borderRadius),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          content,
          if (widget.showDurationBadge && att.duration > Duration.zero)
            PositionedDirectional(
              bottom: ChatSpacing.xs,
              start: ChatSpacing.xs,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: ChatSpacing.xs,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: palette.mediaScrim,
                  borderRadius: BorderRadius.circular(ChatRadii.badge),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.play_arrow_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      ChatMediaService.formatDuration(att.duration),
                      style: ChatTypography.counter.copyWith(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BorderRadiusClipper extends CustomClipper<Path> {
  const _BorderRadiusClipper(this.borderRadius);

  final BorderRadiusGeometry borderRadius;

  @override
  Path getClip(Size size) {
    final resolved = borderRadius.resolve(TextDirection.ltr);
    return Path()..addRRect(resolved.toRRect(Offset.zero & size));
  }

  @override
  bool shouldReclip(_BorderRadiusClipper oldClipper) =>
      oldClipper.borderRadius != borderRadius;
}

/// Museum-grade editorial monochrome & natural-light composition canvas used
/// for local seed/demo media items so albums, videos, and lightbox previews look
/// cohesive and high-craft without broken external URLs.
class _EditorialMediaPainter extends CustomPainter {
  const _EditorialMediaPainter({
    required this.seed,
    required this.isDark,
    required this.isVideo,
  });

  final int seed;
  final bool isDark;
  final bool isVideo;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(seed * 7919 + 13);
    final paletteIndex = seed % 5;

    // Natural photographic / architectural tones (media keeps native color).
    final List<List<Color>> themes = <List<Color>>[
      const <Color>[Color(0xFF1F242B), Color(0xFF3B424D), Color(0xFF9DA5B1)],
      const <Color>[Color(0xFF24201C), Color(0xFF4A3F35), Color(0xFFC2A88B)],
      const <Color>[Color(0xFF141920), Color(0xFF283442), Color(0xFF7F97B0)],
      const <Color>[Color(0xFF1C201E), Color(0xFF343D38), Color(0xFF93A399)],
      const <Color>[Color(0xFF1F1B24), Color(0xFF3C3546), Color(0xFFB3A7C4)],
    ];
    final tones = themes[paletteIndex];

    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[tones[0], tones[1]],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // Architectural light beam / horizon composition.
    final horizonY = size.height * (0.48 + rng.nextDouble() * 0.24);
    final glowCenter = Offset(
      size.width * (0.28 + rng.nextDouble() * 0.44),
      size.height * (0.24 + rng.nextDouble() * 0.30),
    );
    final glowRadius = size.shortestSide * (0.45 + rng.nextDouble() * 0.3);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          tones[2].alphaFactor(0.48),
          tones[1].alphaFactor(0.14),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));
    canvas.drawCircle(glowCenter, glowRadius, glowPaint);

    // Layered minimalist architectural silhouettes.
    final shapePaint = Paint()..color = tones[0].alphaFactor(0.72);
    final ridge = Path()
      ..moveTo(0, horizonY)
      ..lineTo(size.width * 0.32, horizonY - size.height * 0.12)
      ..lineTo(size.width * 0.66, horizonY + size.height * 0.04)
      ..lineTo(size.width, horizonY - size.height * 0.08)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(ridge, shapePaint);

    // Subtle geometric framing aperture / studio focal ring.
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.alphaFactor(0.16);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.44),
      size.shortestSide * 0.24,
      ringPaint,
    );

    // Soft vertical light columns for depth.
    final beamPaint = Paint()
      ..color = Colors.white.alphaFactor(0.055);
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.14,
        0,
        size.width * 0.11,
        size.height,
      ),
      beamPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.72,
        0,
        size.width * 0.07,
        size.height,
      ),
      beamPaint,
    );

    // Subtle cinema frame guide ticks for video media.
    if (isVideo) {
      final guidePaint = Paint()
        ..color = Colors.white.alphaFactor(0.18)
        ..strokeWidth = 1.0;
      const m = 12.0;
      const len = 14.0;
      canvas.drawLine(const Offset(m, m), const Offset(m + len, m), guidePaint);
      canvas.drawLine(const Offset(m, m), const Offset(m, m + len), guidePaint);
      canvas.drawLine(
        Offset(size.width - m, m),
        Offset(size.width - m - len, m),
        guidePaint,
      );
      canvas.drawLine(
        Offset(size.width - m, m),
        Offset(size.width - m, m + len),
        guidePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_EditorialMediaPainter oldDelegate) {
    return oldDelegate.seed != seed ||
        oldDelegate.isDark != isDark ||
        oldDelegate.isVideo != isVideo;
  }
}

/// Telegram / Instagram Direct smart multi-photo album grid with collision-safe
/// Hero tags and tap-to-open lightbox indices.
class ChatMediaAlbumGrid extends StatelessWidget {
  const ChatMediaAlbumGrid({
    super.key,
    required this.messageId,
    required this.attachments,
    required this.maxWidth,
    required this.onOpenLightbox,
  });

  final String messageId;
  final List<ChatMediaAttachment> attachments;
  final double maxWidth;
  final void Function(int initialIndex) onOpenLightbox;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    if (attachments.isEmpty) return const SizedBox.shrink();

    if (attachments.length == 1) {
      final att = attachments.first;
      final targetHeight = (maxWidth / att.aspectRatio).clamp(160.0, 340.0);
      return GestureDetector(
        onTap: () => onOpenLightbox(0),
        child: Hero(
          tag: att.heroTag(messageId),
          child: Container(
            width: maxWidth,
            height: targetHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ChatRadii.media),
              border: Border.all(color: palette.outlineSubtle),
            ),
            child: ChatMediaVisual(
              attachment: att,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(ChatRadii.media),
            ),
          ),
        ),
      );
    }

    if (attachments.length == 2) {
      const cellHeight = 196.0;
      final cellWidth = (maxWidth - 3) / 2;
      return SizedBox(
        width: maxWidth,
        height: cellHeight,
        child: Row(
          children: <Widget>[
            Expanded(child: _buildCell(context, 0, cellWidth, cellHeight)),
            const SizedBox(width: 3),
            Expanded(child: _buildCell(context, 1, cellWidth, cellHeight)),
          ],
        ),
      );
    }

    if (attachments.length == 3) {
      const totalHeight = 232.0;
      const leftWidth = 160.0;
      final rightWidth = (maxWidth - leftWidth - 3).clamp(80.0, 220.0);
      return SizedBox(
        width: maxWidth,
        height: totalHeight,
        child: Row(
          children: <Widget>[
            SizedBox(
              width: leftWidth.clamp(110.0, maxWidth * 0.56),
              height: totalHeight,
              child: _buildCell(context, 0, leftWidth, totalHeight),
            ),
            const SizedBox(width: 3),
            Expanded(
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: _buildCell(context, 1, rightWidth, totalHeight / 2),
                  ),
                  const SizedBox(height: 3),
                  Expanded(
                    child: _buildCell(context, 2, rightWidth, totalHeight / 2),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 4+ items: balanced 2x2 Telegram grid with +N overlay on the 4th slot.
    const cellHeight = 118.0;
    final cellWidth = (maxWidth - 3) / 2;
    final overflowCount = attachments.length - 4;
    return SizedBox(
      width: maxWidth,
      height: cellHeight * 2 + 3,
      child: Column(
        children: <Widget>[
          SizedBox(
            height: cellHeight,
            child: Row(
              children: <Widget>[
                Expanded(child: _buildCell(context, 0, cellWidth, cellHeight)),
                const SizedBox(width: 3),
                Expanded(child: _buildCell(context, 1, cellWidth, cellHeight)),
              ],
            ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: cellHeight,
            child: Row(
              children: <Widget>[
                Expanded(child: _buildCell(context, 2, cellWidth, cellHeight)),
                const SizedBox(width: 3),
                Expanded(
                  child: _buildCell(
                    context,
                    3,
                    cellWidth,
                    cellHeight,
                    overlayCount: overflowCount > 0 ? overflowCount + 1 : 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(
    BuildContext context,
    int index,
    double width,
    double height, {
    int overlayCount = 0,
  }) {
    final palette = ChatThemeData.of(context).palette;
    final att = attachments[index];
    final radius = ChatRadii.media - 4;
    return GestureDetector(
      onTap: () => onOpenLightbox(index),
      child: Hero(
        tag: att.heroTag(messageId),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: palette.outlineSubtle),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              ChatMediaVisual(
                attachment: att,
                fit: BoxFit.cover,
                showDurationBadge: att.type == MediaAssetType.video,
                borderRadius: BorderRadius.circular(radius),
              ),
              if (overlayCount > 0)
                Container(
                  decoration: BoxDecoration(
                    color: palette.mediaScrim,
                    borderRadius: BorderRadius.circular(radius),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '+$overlayCount',
                    style: ChatTypography.screenTitle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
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

/// Inline chat video card with poster reservation, play/pause control,
/// interactive progress scrubber, mute toggle, and fullscreen trigger bound to
/// single-active [ChatMediaService].
class ChatInlineVideoCard extends StatelessWidget {
  const ChatInlineVideoCard({
    super.key,
    required this.messageId,
    required this.attachment,
    required this.mediaService,
    required this.maxWidth,
    required this.onOpenFullscreen,
    this.onSurfaceTap,
  });

  final String messageId;
  final ChatMediaAttachment attachment;
  final ChatMediaService mediaService;
  final double maxWidth;
  final VoidCallback onOpenFullscreen;
  final VoidCallback? onSurfaceTap;

  @override
  Widget build(BuildContext context) {
    final theme = ChatThemeData.of(context);
    final palette = theme.palette;
    final reduced = ChatMotion.isReducedMotion(context);
    final aspect = attachment.aspectRatio.clamp(0.75, 1.85);
    final height = (maxWidth / aspect).clamp(170.0, 270.0);

    return ValueListenableBuilder<ChatPlaybackState?>(
      valueListenable: mediaService.activeSession,
      builder: (BuildContext context, ChatPlaybackState? session, Widget? _) {
        final isMineSession = session != null &&
            session.messageId == messageId &&
            session.attachmentId == attachment.id;
        final isPlaying = isMineSession && session.isPlaying;
        final progress = isMineSession ? session.progress : 0.0;
        final isMuted = isMineSession ? session.isMuted : attachment.isMutedByDefault;
        final elapsed = isMineSession ? session.position : Duration.zero;

        return SizedBox(
          width: maxWidth,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              GestureDetector(
                onTap: onSurfaceTap ?? () => _togglePlayback(),
                child: ChatMediaVisual(
                  attachment: attachment,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(ChatRadii.media),
                ),
              ),
              // Functional grayscale vignette scrim for crisp overlay controls.
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(ChatRadii.media),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.black.alphaFactor(isPlaying ? 0.34 : 0.14),
                        Colors.transparent,
                        Colors.black.alphaFactor(0.58),
                      ],
                      stops: const <double>[0.0, 0.48, 1.0],
                    ),
                  ),
                ),
              ),
              // Top controls: Mute + Fullscreen.
              PositionedDirectional(
                top: ChatSpacing.xs,
                start: ChatSpacing.xs,
                end: ChatSpacing.xs,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    if (isMineSession)
                      _VideoOverlayChip(
                        icon: isMuted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        label: isMuted ? 'صامت' : 'صوت',
                        onTap: () {
                          ChatHaptics.selection();
                          mediaService.toggleMute(messageId, attachment.id);
                        },
                      )
                    else
                      _VideoOverlayChip(
                        icon: Icons.videocam_outlined,
                        label: ChatMediaService.formatDuration(
                          attachment.duration > Duration.zero
                              ? attachment.duration
                              : const Duration(seconds: 15),
                        ),
                        onTap: _togglePlayback,
                      ),
                    ChatIconButton(
                      icon: Icons.fullscreen_rounded,
                      tooltip: 'ملء الشاشة',
                      size: 36,
                      iconSize: 20,
                      iconColor: Colors.white,
                      backgroundColor: Colors.black.alphaFactor(0.52),
                      onPressed: () {
                        ChatHaptics.selection();
                        onOpenFullscreen();
                      },
                    ),
                  ],
                ),
              ),
              // Center Play/Pause button inside fixed 52x52 circle.
              Center(
                child: Semantics(
                  button: true,
                  label: isPlaying ? 'إيقاف الفيديو مؤقتاً' : 'تشغيل الفيديو',
                  child: GestureDetector(
                    onTap: _togglePlayback,
                    child: AnimatedContainer(
                      duration: reduced ? Duration.zero : ChatMotion.micro,
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.black.alphaFactor(isPlaying ? 0.42 : 0.62),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.alphaFactor(0.32),
                          width: 1.2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: AnimatedSwitcher(
                        duration: reduced ? Duration.zero : ChatMotion.micro,
                        child: Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          key: ValueKey<bool>(isPlaying),
                          size: 30,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Bottom interactive timeline scrubber.
              PositionedDirectional(
                bottom: ChatSpacing.xs,
                start: ChatSpacing.sm,
                end: ChatSpacing.sm,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          ChatMediaService.formatDuration(elapsed),
                          style: ChatTypography.counter.copyWith(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          ChatMediaService.formatDuration(
                            attachment.duration > Duration.zero
                                ? attachment.duration
                                : const Duration(seconds: 15),
                          ),
                          style: ChatTypography.counter.copyWith(
                            color: Colors.white.alphaFactor(0.8),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (TapDownDetails details) {
                            final ratio = (details.localPosition.dx /
                                    constraints.maxWidth)
                                .clamp(0.0, 1.0);
                            _seekTo(ratio);
                          },
                          onHorizontalDragUpdate: (DragUpdateDetails details) {
                            final ratio = (details.localPosition.dx /
                                    constraints.maxWidth)
                                .clamp(0.0, 1.0);
                            _seekTo(ratio);
                          },
                          child: SizedBox(
                            height: 16,
                            child: Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(ChatRadii.pill),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(
                                    begin: 0,
                                    end: progress,
                                  ),
                                  duration: reduced
                                      ? Duration.zero
                                      : const Duration(milliseconds: 110),
                                  builder: (_, value, __) {
                                    return LinearProgressIndicator(
                                      value: value,
                                      minHeight: 3.5,
                                      backgroundColor:
                                          Colors.white.alphaFactor(0.28),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        palette.brightness == Brightness.dark
                                            ? Colors.white
                                            : palette.actionPrimary,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _togglePlayback() {
    ChatHaptics.light();
    mediaService.togglePlay(
      messageId: messageId,
      attachmentId: attachment.id,
      duration: attachment.duration,
      isVideo: true,
    );
  }

  void _seekTo(double ratio) {
    final current = mediaService.sessionFor(messageId, attachment.id);
    if (current == null) {
      mediaService.togglePlay(
        messageId: messageId,
        attachmentId: attachment.id,
        duration: attachment.duration,
        isVideo: true,
      );
    }
    mediaService.seek(
      messageId: messageId,
      attachmentId: attachment.id,
      target: Duration(
        milliseconds: (attachment.duration.inMilliseconds * ratio).round(),
      ),
    );
  }
}

class _VideoOverlayChip extends StatelessWidget {
  const _VideoOverlayChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.black.alphaFactor(0.54),
            borderRadius: BorderRadius.circular(ChatRadii.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 15, color: Colors.white),
              const SizedBox(width: 5),
              Text(
                label,
                style: ChatTypography.counter.copyWith(
                  color: Colors.white,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Telegram-style circular video note with animated perimeter progress ring.
class ChatCircularVideoNote extends StatelessWidget {
  const ChatCircularVideoNote({
    super.key,
    required this.messageId,
    required this.attachment,
    required this.mediaService,
  });

  final String messageId;
  final ChatMediaAttachment attachment;
  final ChatMediaService mediaService;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    const diameter = 186.0;

    return ValueListenableBuilder<ChatPlaybackState?>(
      valueListenable: mediaService.activeSession,
      builder: (BuildContext context, ChatPlaybackState? session, Widget? _) {
        final matches = session != null &&
            session.messageId == messageId &&
            session.attachmentId == attachment.id;
        final isPlaying = matches && session.isPlaying;
        final progress = matches ? session.progress : 0.0;
        final remaining = matches
            ? (session.duration - session.position)
            : (attachment.duration > Duration.zero
                ? attachment.duration
                : const Duration(seconds: 14));

        return Semantics(
          button: true,
          label: isPlaying
              ? 'إيقاف رسالة الفيديو الدائرية'
              : 'تشغيل رسالة الفيديو الدائرية',
          child: GestureDetector(
            onTap: () {
              ChatHaptics.light();
              mediaService.togglePlay(
                messageId: messageId,
                attachmentId: attachment.id,
                duration: attachment.duration > Duration.zero
                    ? attachment.duration
                    : const Duration(seconds: 14),
                isVideo: true,
              );
            },
            child: SizedBox(
              width: diameter,
              height: diameter,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CircularProgressRingPainter(
                        progress: progress,
                        trackColor: palette.outline,
                        activeColor: palette.actionPrimary,
                      ),
                    ),
                  ),
                  ClipOval(
                    child: SizedBox(
                      width: diameter - 10,
                      height: diameter - 10,
                      child: Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          ChatMediaVisual(
                            attachment: attachment,
                            fit: BoxFit.cover,
                          ),
                          Container(
                            color: Colors.black.alphaFactor(
                              isPlaying ? 0.16 : 0.34,
                            ),
                          ),
                          Center(
                            child: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 36,
                              color: Colors.white,
                            ),
                          ),
                          Positioned(
                            bottom: 12,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.alphaFactor(0.62),
                                  borderRadius:
                                      BorderRadius.circular(ChatRadii.pill),
                                ),
                                child: Text(
                                  ChatMediaService.formatDuration(
                                    remaining.isNegative
                                        ? Duration.zero
                                        : remaining,
                                  ),
                                  style: ChatTypography.counter.copyWith(
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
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
          ),
        );
      },
    );
  }
}

class _CircularProgressRingPainter extends CustomPainter {
  const _CircularProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 2;
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final activePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = activeColor;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress.clamp(0.0, 1.0),
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_CircularProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.activeColor != activeColor;
  }
}

/// Interactive voice note player with seekable waveform bars, play/pause,
/// speed toggle (1x / 1.5x / 2x), and tabular duration readout.
class ChatVoiceNoteBubble extends StatelessWidget {
  const ChatVoiceNoteBubble({
    super.key,
    required this.messageId,
    required this.attachment,
    required this.mediaService,
    required this.isMine,
  });

  final String messageId;
  final ChatMediaAttachment attachment;
  final ChatMediaService mediaService;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final theme = ChatThemeData.of(context);
    final palette = theme.palette;
    final primaryFg =
        isMine ? palette.onBubbleOutgoing : palette.onBubbleIncoming;
    final mutedFg = isMine
        ? palette.onBubbleOutgoingMuted
        : palette.onBubbleIncomingMuted;

    return ValueListenableBuilder<ChatPlaybackState?>(
      valueListenable: mediaService.activeSession,
      builder: (BuildContext context, ChatPlaybackState? session, Widget? _) {
        final matches = session != null &&
            session.messageId == messageId &&
            session.attachmentId == attachment.id;
        final isPlaying = matches && session.isPlaying;
        final progress = matches ? session.progress : 0.0;
        final speed = matches ? session.speed : 1.0;
        final total = attachment.duration > Duration.zero
            ? attachment.duration
            : const Duration(seconds: 12);
        final displayDuration = matches && session.position > Duration.zero
            ? session.position
            : total;

        final samples = attachment.waveformSamples.isNotEmpty
            ? attachment.waveformSamples
            : const <double>[
                0.25, 0.52, 0.78, 0.60, 0.42, 0.85, 0.70, 0.45,
                0.62, 0.90, 0.58, 0.36, 0.66, 0.81, 0.49, 0.30,
                0.55, 0.74, 0.61, 0.38, 0.48, 0.68, 0.40, 0.24,
              ];

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Fixed 42x42 play/pause trigger.
            Semantics(
              button: true,
              label: isPlaying
                  ? 'إيقاف الرسالة الصوتية'
                  : 'تشغيل الرسالة الصوتية',
              child: GestureDetector(
                onTap: () {
                  ChatHaptics.light();
                  mediaService.togglePlay(
                    messageId: messageId,
                    attachmentId: attachment.id,
                    duration: attachment.duration > Duration.zero
                        ? attachment.duration
                        : const Duration(seconds: 12),
                    isVideo: false,
                  );
                },
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: primaryFg.alphaFactor(0.14),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 24,
                    color: primaryFg,
                  ),
                ),
              ),
            ),
            const SizedBox(width: ChatSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (TapDownDetails details) {
                          final ratio = (details.localPosition.dx /
                                  constraints.maxWidth)
                              .clamp(0.0, 1.0);
                          _seekTo(ratio);
                        },
                        onHorizontalDragUpdate: (DragUpdateDetails details) {
                          final ratio = (details.localPosition.dx /
                                  constraints.maxWidth)
                              .clamp(0.0, 1.0);
                          _seekTo(ratio);
                        },
                        child: SizedBox(
                          height: 30,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _WaveformPainter(
                              samples: samples,
                              progress: progress,
                              activeColor: primaryFg,
                              inactiveColor: mutedFg.alphaFactor(0.38),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        ChatMediaService.formatDuration(displayDuration),
                        style: ChatTypography.counter.copyWith(
                          color: mutedFg,
                          fontSize: 11.5,
                        ),
                      ),
                      // Fixed-width speed toggle pill.
                      Semantics(
                        button: true,
                        label: 'سرعة التشغيل ${speed}x',
                        child: GestureDetector(
                          onTap: () {
                            ChatHaptics.selection();
                            if (!matches) {
                              mediaService.togglePlay(
                                messageId: messageId,
                                attachmentId: attachment.id,
                                duration: attachment.duration > Duration.zero
                                    ? attachment.duration
                                    : const Duration(seconds: 12),
                                isVideo: false,
                              );
                            }
                            mediaService.cycleSpeed(messageId, attachment.id);
                          },
                          child: Container(
                            width: 38,
                            height: 22,
                            decoration: BoxDecoration(
                              color: primaryFg.alphaFactor(0.14),
                              borderRadius: BorderRadius.circular(ChatRadii.pill),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${speed % 1 == 0 ? speed.toInt() : speed}x',
                              style: ChatTypography.counter.copyWith(
                                color: primaryFg,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _seekTo(double ratio) {
    if (mediaService.sessionFor(messageId, attachment.id) == null) {
      mediaService.togglePlay(
        messageId: messageId,
        attachmentId: attachment.id,
        duration: attachment.duration > Duration.zero
            ? attachment.duration
            : const Duration(seconds: 12),
        isVideo: false,
      );
    }
    mediaService.seek(
      messageId: messageId,
      attachmentId: attachment.id,
      target: Duration(
        milliseconds: (attachment.duration.inMilliseconds * ratio).round(),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({
    required this.samples,
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final List<double> samples;
  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    final count = samples.length;
    if (count == 0) return;
    const barWidth = 2.6;
    final gap = count > 1
        ? ((size.width - (count * barWidth)) / (count - 1)).clamp(1.2, 4.0)
        : 2.0;
    final totalWidth = count * barWidth + (count - 1) * gap;
    final startX = ((size.width - totalWidth) / 2).clamp(0.0, size.width);
    final activeCount = (progress * count).round();

    for (var i = 0; i < count; i++) {
      final amp = samples[i].clamp(0.14, 1.0);
      final h = (size.height * amp).clamp(4.0, size.height);
      final left = startX + i * (barWidth + gap);
      final top = (size.height - h) / 2;
      final paint = Paint()
        ..color = i < activeCount ? activeColor : inactiveColor;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barWidth, h),
          const Radius.circular(1.3),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor ||
        oldDelegate.samples.length != samples.length;
  }
}

/// Interactive Telegram/Instagram poll with animated result bars and live
/// vote toggling.
class ChatPollCard extends StatelessWidget {
  const ChatPollCard({
    super.key,
    required this.poll,
    required this.currentUserId,
    required this.isMine,
    required this.onVote,
  });

  final ChatPoll poll;
  final String currentUserId;
  final bool isMine;
  final void Function(String optionId) onVote;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);
    final fg = isMine ? palette.onBubbleOutgoing : palette.onBubbleIncoming;
    final muted = isMine
        ? palette.onBubbleOutgoingMuted
        : palette.onBubbleIncomingMuted;
    final totalVotes = poll.totalVotes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.bar_chart_rounded, size: 16, color: muted),
            const SizedBox(width: 6),
            Text(
              poll.isAnonymous ? 'استطلاع رأي مجهول' : 'استطلاع رأي مباشر',
              style: ChatTypography.metadata.copyWith(color: muted),
            ),
          ],
        ),
        const SizedBox(height: ChatSpacing.xs),
        Text(
          poll.question,
          style: ChatTypography.bodyEmphasis.copyWith(color: fg),
        ),
        const SizedBox(height: ChatSpacing.sm),
        for (final option in poll.options) ...<Widget>[
          _buildOption(context, option, totalVotes, fg, muted, palette, reduced),
          const SizedBox(height: ChatSpacing.xs),
        ],
        const SizedBox(height: 2),
        Text(
          '$totalVotes صوت',
          style: ChatTypography.metadata.copyWith(color: muted),
        ),
      ],
    );
  }

  Widget _buildOption(
    BuildContext context,
    ChatPollOption option,
    int totalVotes,
    Color fg,
    Color muted,
    ChatPalette palette,
    bool reduced,
  ) {
    final selected = option.voterIds.contains(currentUserId);
    final ratio = totalVotes > 0 ? option.voteCount / totalVotes : 0.0;
    final pct = (ratio * 100).round();

    return Semantics(
      button: !poll.isClosed,
      selected: selected,
      label: '${option.label}، $pct بالمئة',
      child: InkWell(
        onTap: poll.isClosed
            ? null
            : () {
                ChatHaptics.selection();
                onVote(option.id);
              },
        borderRadius: BorderRadius.circular(ChatRadii.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? fg : Colors.transparent,
                      border: Border.all(
                        color: selected ? fg : muted.alphaFactor(0.6),
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: selected
                        ? Icon(Icons.check_rounded, size: 12, color: palette.canvas)
                        : null,
                  ),
                  const SizedBox(width: ChatSpacing.xs),
                  Expanded(
                    child: Text(
                      option.label,
                      style: ChatTypography.secondaryBody.copyWith(
                        color: fg,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  const SizedBox(width: ChatSpacing.xs),
                  Text(
                    '$pct%',
                    style: ChatTypography.counter.copyWith(color: muted),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(ChatRadii.pill),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: ratio),
                  duration: reduced ? Duration.zero : ChatMotion.standard,
                  curve: ChatMotion.standardCurve,
                  builder: (_, value, __) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: 5,
                      backgroundColor: fg.alphaFactor(0.14),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        fg.alphaFactor(selected ? 0.92 : 0.52),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Document / file attachment card.
class ChatFileAttachmentCard extends StatelessWidget {
  const ChatFileAttachmentCard({
    super.key,
    required this.attachment,
    required this.isMine,
    this.onTap,
  });

  final ChatMediaAttachment attachment;
  final bool isMine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final fg = isMine ? palette.onBubbleOutgoing : palette.onBubbleIncoming;
    final muted = isMine
        ? palette.onBubbleOutgoingMuted
        : palette.onBubbleIncomingMuted;
    final name = attachment.fileName ?? 'ملف مرفق';
    final ext = name.contains('.') ? name.split('.').last.toUpperCase() : 'FILE';

    return InkWell(
      onTap: () {
        ChatHaptics.selection();
        onTap?.call();
      },
      borderRadius: BorderRadius.circular(ChatRadii.control),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: fg.alphaFactor(0.14),
              borderRadius: BorderRadius.circular(ChatRadii.control),
            ),
            alignment: Alignment.center,
            child: Text(
              ext.length > 4 ? ext.substring(0, 4) : ext,
              style: ChatTypography.counter.copyWith(
                color: fg,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: ChatSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ChatTypography.bodyEmphasis.copyWith(
                    color: fg,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ChatMediaService.formatFileSize(attachment.fileSizeBytes),
                  style: ChatTypography.metadata.copyWith(color: muted),
                ),
              ],
            ),
          ),
          Icon(Icons.download_rounded, size: 20, color: muted),
        ],
      ),
    );
  }
}

/// Shared location pin card with subtle architectural coordinate grid.
class ChatLocationCard extends StatelessWidget {
  const ChatLocationCard({
    super.key,
    required this.location,
    required this.isMine,
  });

  final ChatLocationAttachment location;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final fg = isMine ? palette.onBubbleOutgoing : palette.onBubbleIncoming;
    final muted = isMine
        ? palette.onBubbleOutgoingMuted
        : palette.onBubbleIncomingMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          height: 112,
          decoration: BoxDecoration(
            color: fg.alphaFactor(0.08),
            borderRadius: BorderRadius.circular(ChatRadii.media - 4),
            border: Border.all(color: fg.alphaFactor(0.14)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              CustomPaint(
                painter: _LocationGridPainter(lineColor: fg.alphaFactor(0.12)),
                child: const SizedBox.expand(),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: fg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.location_on_rounded,
                  size: 22,
                  color: palette.canvas,
                ),
              ),
              if (location.isLive)
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: palette.statusLive,
                      borderRadius: BorderRadius.circular(ChatRadii.pill),
                    ),
                    child: Text(
                      'موقع مباشر · ${location.liveMinutesRemaining} د',
                      style: ChatTypography.counter.copyWith(
                        color: Colors.white,
                        fontSize: 10.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: ChatSpacing.xs),
        Text(
          location.title,
          style: ChatTypography.bodyEmphasis.copyWith(color: fg, fontSize: 14),
        ),
        const SizedBox(height: 2),
        Text(
          '${location.address} · ${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: ChatTypography.metadata.copyWith(color: muted),
        ),
      ],
    );
  }
}

class _LocationGridPainter extends CustomPainter {
  const _LocationGridPainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;
    for (double x = 18; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 18; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_LocationGridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

/// Contact sharing card.
class ChatContactCard extends StatelessWidget {
  const ChatContactCard({
    super.key,
    required this.contact,
    required this.isMine,
    this.onMessageTap,
  });

  final ChatContactAttachment contact;
  final bool isMine;
  final VoidCallback? onMessageTap;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final fg = isMine ? palette.onBubbleOutgoing : palette.onBubbleIncoming;
    final muted = isMine
        ? palette.onBubbleOutgoingMuted
        : palette.onBubbleIncomingMuted;

    return Row(
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: fg.alphaFactor(0.14),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(Icons.person_outline_rounded, color: fg, size: 22),
        ),
        const SizedBox(width: ChatSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                contact.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ChatTypography.bodyEmphasis.copyWith(color: fg, fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                contact.phoneNumber,
                style: ChatTypography.metadata.copyWith(color: muted),
              ),
            ],
          ),
        ),
        if (onMessageTap != null)
          TextButton(
            onPressed: onMessageTap,
            style: TextButton.styleFrom(
              foregroundColor: fg,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: const Text('مراسلة'),
          ),
      ],
    );
  }
}

/// Editorial monochrome/expressive sticker card.
class ChatStickerCard extends StatelessWidget {
  const ChatStickerCard({
    super.key,
    required this.sticker,
  });

  final ChatStickerItem sticker;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Container(
      width: 148,
      height: 148,
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(ChatRadii.sheet),
        border: Border.all(color: palette.outline),
      ),
      padding: const EdgeInsets.all(ChatSpacing.sm),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            sticker.glyph,
            style: TextStyle(
              fontSize: 42,
              height: 1.1,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: ChatSpacing.xs),
          Text(
            sticker.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ChatTypography.sectionTitle.copyWith(
              color: palette.textPrimary,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sticker.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ChatTypography.counter.copyWith(
              color: palette.textTertiary,
              letterSpacing: 1.1,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
