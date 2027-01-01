import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';

/// Tactile monochrome icon button guaranteeing a >= 44x44 touch target,
/// keyboard focus ring, instant <100ms press feedback, and stable layout bounds.
class ChatIconButton extends StatefulWidget {
  const ChatIconButton({
    super.key,
    required this.icon,
    this.activeIcon,
    required this.tooltip,
    this.onPressed,
    this.isActive = false,
    this.isLoading = false,
    this.badgeCount = 0,
    this.iconColor,
    this.backgroundColor,
    this.size = ChatMetrics.minTouchTarget,
    this.iconSize = ChatMetrics.iconSizeMd,
    this.hapticOnTap = true,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isActive, isLoading, hapticOnTap;
  final int badgeCount;
  final Color? iconColor, backgroundColor;
  final double size, iconSize;

  @override
  State<ChatIconButton> createState() => _ChatIconButtonState();
}

class _ChatIconButtonState extends State<ChatIconButton> {
  bool _isPressed = false;
  bool _isFocused = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _handleTap() {
    if (!_enabled) return;
    if (widget.hapticOnTap) ChatHaptics.selection();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);
    final targetSize = math.max(widget.size, ChatMetrics.minTouchTarget);
    final visualBox = math.min(widget.size, 38.0);
    final effectiveBg = widget.backgroundColor ??
        (widget.isActive ? palette.selectedOverlay : Colors.transparent);
    final effectiveFg = _enabled
        ? (widget.iconColor ??
            (widget.isActive ? palette.textPrimary : palette.textSecondary))
        : palette.textDisabled;
    final shownIcon = (widget.isActive && widget.activeIcon != null)
        ? widget.activeIcon!
        : widget.icon;

    return Semantics(
      button: true,
      enabled: _enabled,
      selected: widget.isActive,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        waitDuration: const Duration(milliseconds: 450),
        child: FocusableActionDetector(
          enabled: _enabled,
          onShowFocusHighlight: (bool f) {
            if (_isFocused != f) setState(() => _isFocused = f);
          },
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                _handleTap();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _enabled ? (_) => setState(() => _isPressed = true) : null,
            onTapUp: _enabled ? (_) => setState(() => _isPressed = false) : null,
            onTapCancel: _enabled ? () => setState(() => _isPressed = false) : null,
            onTap: _enabled ? _handleTap : null,
            child: SizedBox(
              width: targetSize,
              height: targetSize,
              child: Center(
                child: AnimatedContainer(
                  duration: reduced
                      ? Duration.zero
                      : (_isPressed ? const Duration(milliseconds: 70) : ChatMotion.micro),
                  curve: ChatMotion.microCurve,
                  width: visualBox,
                  height: visualBox,
                  decoration: BoxDecoration(
                    color: _isPressed ? palette.pressedOverlay : effectiveBg,
                    borderRadius: BorderRadius.circular(ChatRadii.control),
                    border: _isFocused
                        ? Border.all(color: palette.focusRing, width: 1.5)
                        : null,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: <Widget>[
                      if (widget.isLoading)
                        SizedBox(
                          width: widget.iconSize * 0.78,
                          height: widget.iconSize * 0.78,
                          child: CircularProgressIndicator(strokeWidth: 1.8, color: effectiveFg),
                        )
                      else
                        AnimatedSwitcher(
                          duration: reduced ? Duration.zero : ChatMotion.micro,
                          switchInCurve: ChatMotion.microCurve,
                          switchOutCurve: ChatMotion.microCurve,
                          transitionBuilder: (Widget child, Animation<double> anim) =>
                              FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.86, end: 1.0).animate(anim),
                              child: child,
                            ),
                          ),
                          child: Icon(
                            shownIcon,
                            key: ValueKey<IconData>(shownIcon),
                            size: widget.iconSize,
                            color: effectiveFg,
                          ),
                        ),
                      if (widget.badgeCount > 0)
                        PositionedDirectional(
                          top: 1,
                          end: 1,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1.5),
                            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: palette.unreadBadgeBg,
                              borderRadius: BorderRadius.circular(ChatRadii.pill),
                              border: Border.all(color: palette.canvas, width: 1.5),
                            ),
                            child: Text(
                              widget.badgeCount > 99 ? '99+' : '${widget.badgeCount}',
                              style: ChatTypography.counter.copyWith(
                                fontSize: 10,
                                color: palette.unreadBadgeFg,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum ChatActionButtonVariant { primary, secondary, ghost, destructive }

/// Transient confirmation cue rendered inside [ChatActionButton] without
/// changing button geometry (always driven by real confirmed outcomes).
enum ChatActionButtonFeedback { none, success, error }

/// SetRise monochrome action button honoring stable width during loading,
/// keyboard focus rings, tactile press feedback, and honest confirmation states.
class ChatActionButton extends StatefulWidget {
  const ChatActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = ChatActionButtonVariant.primary,
    this.isLoading = false,
    this.feedback = ChatActionButtonFeedback.none,
    this.expand = false,
    this.height = 44,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ChatActionButtonVariant variant;
  final bool isLoading, expand;
  final ChatActionButtonFeedback feedback;
  final double height;
  final String? semanticLabel;

  @override
  State<ChatActionButton> createState() => _ChatActionButtonState();
}

class _ChatActionButtonState extends State<ChatActionButton> {
  bool _isPressed = false;
  bool _isFocused = false;
  bool _isBusy = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading && !_isBusy;

  Future<void> _handlePress() async {
    if (!_enabled) return;
    ChatHaptics.selection();
    final callback = widget.onPressed;
    if (callback == null) return;
    setState(() => _isBusy = true);
    try {
      callback();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);
    final busy = widget.isLoading || _isBusy;

    final (Color bg, Color fg, Color border) = switch (widget.variant) {
      ChatActionButtonVariant.primary =>
        (palette.actionPrimary, palette.onActionPrimary, palette.actionPrimary),
      ChatActionButtonVariant.secondary =>
        (palette.actionSecondary, palette.onActionSecondary, palette.outline),
      ChatActionButtonVariant.ghost =>
        (Colors.transparent, palette.textPrimary, Colors.transparent),
      ChatActionButtonVariant.destructive => (
          palette.statusError.alphaFactor(0.14),
          palette.statusError,
          palette.statusError.alphaFactor(0.35),
        ),
    };

    final bool hasLeading =
        widget.icon != null || busy || widget.feedback != ChatActionButtonFeedback.none;

    final Widget leadingSlot = AnimatedSwitcher(
      duration: reduced ? Duration.zero : ChatMotion.micro,
      child: busy
          ? SizedBox(
              key: const ValueKey<String>('loading'),
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 1.8, color: fg),
            )
          : widget.feedback == ChatActionButtonFeedback.success
              ? Icon(Icons.check_rounded,
                  key: const ValueKey<String>('success'), size: 17, color: fg)
              : widget.feedback == ChatActionButtonFeedback.error
                  ? Icon(Icons.priority_high_rounded,
                      key: const ValueKey<String>('error'), size: 17, color: fg)
                  : widget.icon != null
                      ? Icon(widget.icon,
                          key: ValueKey<IconData>(widget.icon!), size: 17, color: fg)
                      : const SizedBox.shrink(key: ValueKey<String>('none')),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      child: FocusableActionDetector(
        enabled: _enabled,
        onShowFocusHighlight: (bool f) {
          if (_isFocused != f) setState(() => _isFocused = f);
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => setState(() => _isPressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _isPressed = false) : null,
          onTapCancel: _enabled ? () => setState(() => _isPressed = false) : null,
          onTap: _enabled ? _handlePress : null,
          child: AnimatedOpacity(
            duration: reduced ? Duration.zero : ChatMotion.micro,
            opacity: _enabled ? 1.0 : 0.45,
            child: AnimatedContainer(
              duration: reduced
                  ? Duration.zero
                  : (_isPressed ? const Duration(milliseconds: 70) : ChatMotion.micro),
              curve: ChatMotion.microCurve,
              height: math.max(widget.height, ChatMetrics.minTouchTarget),
              width: widget.expand ? double.infinity : null,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.md),
              decoration: BoxDecoration(
                color: _isPressed ? Color.alphaBlend(palette.pressedOverlay, bg) : bg,
                borderRadius: BorderRadius.circular(ChatRadii.control),
                border: Border.all(
                  color: _isFocused ? palette.focusRing : border,
                  width: _isFocused ? 1.6 : 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  leadingSlot,
                  if (hasLeading) const SizedBox(width: ChatSpacing.xs),
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ChatTypography.button.copyWith(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial monochrome avatar with deterministic gradient fallback,
/// optional remote image with graceful fallback, presence dot, and note ring.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.initials,
    this.size = ChatMetrics.avatarMd,
    this.imageUrl,
    this.signatureColors = const <int>[0xFF23272F, 0xFF14171C],
    this.isOnline = false,
    this.showStoryRing = false,
    this.isGroup = false,
    this.isChannel = false,
    this.semanticLabel,
  });

  final String initials;
  final double size;
  final String? imageUrl, semanticLabel;
  final List<int> signatureColors;
  final bool isOnline, showStoryRing, isGroup, isChannel;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);
    final hasRing = showStoryRing || isChannel;
    final ringPad = hasRing ? 3.0 : 0.0;
    final outerSize = size + (ringPad * 2);
    final dotSize = (size * 0.26).clamp(10.0, 14.0);

    final fallback = _AvatarFallback(
      initials: initials,
      size: size,
      palette: palette,
      signatureColors: signatureColors,
      isGroup: isGroup,
      isChannel: isChannel,
    );

    Widget core = ClipOval(
      child: (imageUrl != null && imageUrl!.trim().isNotEmpty)
          ? Image.network(
              imageUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );

    if (hasRing) {
      core = Container(
        width: outerSize,
        height: outerSize,
        padding: EdgeInsets.all(ringPad),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: showStoryRing ? palette.textPrimary : palette.outline,
            width: showStoryRing ? 1.6 : 1.2,
          ),
        ),
        child: core,
      );
    }

    return Semantics(
      label: semanticLabel ?? initials,
      image: true,
      child: SizedBox(
        width: outerSize,
        height: outerSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            core,
            PositionedDirectional(
              bottom: 0,
              end: 0,
              child: AnimatedScale(
                duration: reduced ? Duration.zero : ChatMotion.fast,
                curve: ChatMotion.standardCurve,
                scale: isOnline ? 1.0 : 0.0,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: palette.statusOnline,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.canvas, width: 2.0),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({
    required this.initials,
    required this.size,
    required this.palette,
    required this.signatureColors,
    required this.isGroup,
    required this.isChannel,
  });

  final String initials;
  final double size;
  final ChatPalette palette;
  final List<int> signatureColors;
  final bool isGroup, isChannel;

  @override
  Widget build(BuildContext context) {
    final start = Color(signatureColors.isNotEmpty
        ? signatureColors.first
        : (palette.isDark ? 0xFF2A2E36 : 0xFFE6E8EC));
    final end = Color(signatureColors.length > 1
        ? signatureColors[1]
        : (palette.isDark ? 0xFF14171C : 0xFFD5D9E0));
    final fg = palette.isDark ? const Color(0xFFF7F7F8) : const Color(0xFF111316);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[start, end],
        ),
        border: Border.all(color: palette.outline.alphaFactor(0.75), width: 0.9),
      ),
      child: (isGroup || isChannel) && initials.trim().length <= 1
          ? Icon(isChannel ? Icons.campaign_rounded : Icons.group_outlined,
              size: size * 0.44, color: fg)
          : Text(
              initials,
              style: TextStyle(
                fontSize: (size * 0.34).clamp(11.0, 28.0),
                fontWeight: FontWeight.w700,
                color: fg,
                letterSpacing: -0.2,
              ),
            ),
    );
  }
}

/// Crisp monochrome verified checkmark badge.
class ChatVerifiedBadge extends StatelessWidget {
  const ChatVerifiedBadge({super.key, this.size = 14, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Icon(
        Icons.verified_rounded,
        size: size,
        color: color ?? ChatThemeData.of(context).palette.textPrimary,
        semanticLabel: 'موثّق',
      );
}

/// Compact pill unread badge with muted & mention states.
class ChatUnreadBadge extends StatelessWidget {
  const ChatUnreadBadge({
    super.key,
    required this.count,
    this.isMuted = false,
    this.hasMention = false,
  });

  final int count;
  final bool isMuted, hasMention;

  @override
  Widget build(BuildContext context) {
    if (count <= 0 && !hasMention) return const SizedBox.shrink();
    final palette = ChatThemeData.of(context).palette;
    final label = count > 99 ? '99+' : (count > 0 ? '$count' : '@');
    final bg = isMuted ? palette.surfaceRaised : palette.unreadBadgeBg;
    final fg = isMuted ? palette.textSecondary : palette.unreadBadgeFg;

    return Container(
      constraints: const BoxConstraints(minWidth: 21, minHeight: 21),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(ChatRadii.pill),
        border: Border.all(color: palette.outlineSubtle, width: 0.8),
      ),
      child: Text(label, style: ChatTypography.counter.copyWith(color: fg, height: 1.05)),
    );
  }
}

/// Restrained 3-dot typing or voice-recording indicator honoring reduced motion.
class ChatTypingIndicator extends StatefulWidget {
  const ChatTypingIndicator({
    super.key,
    this.label,
    this.isRecording = false,
    this.dotColor,
  });

  final String? label;
  final bool isRecording;
  final Color? dotColor;

  @override
  State<ChatTypingIndicator> createState() => _ChatTypingIndicatorState();
}

class _ChatTypingIndicatorState extends State<ChatTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 960),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ChatMotion.isReducedMotion(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final color = widget.dotColor ??
        (widget.isRecording ? palette.statusLive : palette.textSecondary);
    final reduced = ChatMotion.isReducedMotion(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedBuilder(
          animation: _controller,
          builder: (_, __) => Row(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(3, (int i) {
              final phase = ((_controller.value + (i * 0.22)) % 1.0) * 2 * math.pi;
              final lift = reduced ? 0.0 : -math.sin(phase).clamp(0.0, 1.0) * 2.6;
              final opacity = reduced ? 0.85 : (0.35 + (math.sin(phase) * 0.32).clamp(0.0, 0.65));
              return Padding(
                padding: EdgeInsetsDirectional.only(end: i < 2 ? 3.0 : 0.0),
                child: Transform.translate(
                  offset: Offset(0, lift),
                  child: Opacity(
                    opacity: opacity,
                    child: Container(
                      width: 4.5,
                      height: 4.5,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              widget.label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ChatTypography.metadata.copyWith(color: color),
            ),
          ),
        ],
      ],
    );
  }
}

/// Smoothly morphing 44x44 Send / Voice-Record button honoring Telegram ergonomics.
class SendMicMorphButton extends StatelessWidget {
  const SendMicMorphButton({
    super.key,
    required this.canSend,
    required this.isRecording,
    required this.isSubmitting,
    required this.onSend,
    required this.onStartRecord,
    required this.onStopRecord,
    this.tooltipSend = 'إرسال',
    this.tooltipRecord = 'تسجيل رسالة صوتية',
  });

  final bool canSend, isRecording, isSubmitting;
  final VoidCallback onSend, onStartRecord, onStopRecord;
  final String tooltipSend, tooltipRecord;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);

    final (IconData icon, String tooltip, VoidCallback? action, Color bg, Color fg) =
        isRecording
            ? (Icons.stop_rounded, 'إيقاف التسجيل', onStopRecord, palette.statusLive, Colors.white)
            : canSend
                ? (
                    Icons.arrow_upward_rounded,
                    tooltipSend,
                    isSubmitting ? null : onSend,
                    palette.actionPrimary,
                    palette.onActionPrimary,
                  )
                : (
                    Icons.mic_none_rounded,
                    tooltipRecord,
                    onStartRecord,
                    palette.surfaceRaised,
                    palette.textPrimary,
                  );

    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (action == null) return;
            isRecording ? ChatHaptics.medium() : ChatHaptics.light();
            action();
          },
          child: SizedBox(
            width: ChatMetrics.minTouchTarget,
            height: ChatMetrics.minTouchTarget,
            child: Center(
              child: AnimatedContainer(
                duration: reduced ? Duration.zero : ChatMotion.fast,
                curve: ChatMotion.standardCurve,
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                  boxShadow: isRecording
                      ? <BoxShadow>[
                          BoxShadow(
                            color: palette.statusLive.alphaFactor(0.32),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: isSubmitting
                    ? Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 1.8, color: fg),
                        ),
                      )
                    : AnimatedSwitcher(
                        duration: reduced ? Duration.zero : ChatMotion.micro,
                        switchInCurve: ChatMotion.standardCurve,
                        switchOutCurve: ChatMotion.microCurve,
                        transitionBuilder: (Widget child, Animation<double> anim) =>
                            FadeTransition(
                          opacity: anim,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.72, end: 1.0).animate(anim),
                            child: RotationTransition(
                              turns: Tween<double>(begin: -0.12, end: 0.0).animate(anim),
                              child: child,
                            ),
                          ),
                        ),
                        child: Icon(
                          icon,
                          key: ValueKey<String>(icon.codePoint.toString()),
                          size: 19,
                          color: fg,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
