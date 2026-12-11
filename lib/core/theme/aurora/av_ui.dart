// Aurora v4 §7 states · §8 Stadium · §13 rows · §15 details · §17 error/empty.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'av_colors.dart';
import 'av_effects.dart';
import 'av_motion.dart';
import 'av_type_metrics.dart';

class AvButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool filled, destructive, small;

  const AvButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.filled = true,
    this.destructive = false,
    this.small = false,
  });

  @override
  State<AvButton> createState() => _AvButtonState();
}

class _AvButtonState extends State<AvButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final on = widget.onTap != null;
    final h = widget.small ? 40.0 : AvSize.button;
    final motionDuration = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : AvMotion.micro;
    final base = widget.destructive
        ? c.error
        : (widget.filled ? c.primary : Colors.transparent);
    final fg = widget.destructive
        ? c.onError
        : (widget.filled ? c.onPrimary : c.textPrimary);

    return Opacity(
      opacity: on ? 1 : AvColors.disabledContent,
      child: AnimatedScale(
        scale: _down && on ? 0.98 : 1,
        duration: motionDuration,
        curve: AvMotion.microCurve,
        child: GestureDetector(
          onTapDown: on ? (_) => setState(() => _down = true) : null,
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: on
              ? () {
                  HapticFeedback.mediumImpact();
                  widget.onTap!();
                }
              : null,
          child: AnimatedContainer(
            duration: motionDuration,
            curve: AvMotion.microCurve,
            height: h,
            padding: EdgeInsets.symmetric(
              horizontal: widget.small ? 16 : 24,
            ),
            decoration: ShapeDecoration(
              shape: StadiumBorder(
                side: widget.filled || widget.destructive
                    ? BorderSide.none
                    : BorderSide(color: AvColors.hairline(c), width: 1),
              ),
              color: on ? base : base.withOpacity(AvColors.disabledContainer),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (_down)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: AvColors.pressed(fg),
                      ),
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(
                        widget.icon,
                        size: AvSize.iconSmall,
                        color: fg,
                      ),
                      const SizedBox(width: AvSpace.s8),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        overflow: TextOverflow.ellipsis,
                        style: AvText.button.copyWith(color: fg),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AvIconBtn extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? tint;
  final double size;
  final String? badge;

  const AvIconBtn({
    super.key,
    required this.icon,
    this.onTap,
    this.tint,
    this.size = AvSize.icon,
    this.badge,
  });

  @override
  State<AvIconBtn> createState() => _AvIconBtnState();
}

class _AvIconBtnState extends State<AvIconBtn> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final on = widget.onTap != null;
    final color = on ? (widget.tint ?? c.textPrimary) : c.textDisabled;
    final motionDuration = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : AvMotion.micro;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: on ? (_) => setState(() => _down = true) : null,
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: on
          ? () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: _down && on ? 0.90 : 1,
        duration: motionDuration,
        curve: AvMotion.microCurve,
        child: SizedBox(
          width: AvSize.touch,
          height: AvSize.touch,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(widget.icon, size: widget.size, color: color),
              if (widget.badge != null)
                Positioned(
                  right: 3,
                  top: 5,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      widget.badge!,
                      textAlign: TextAlign.center,
                      style: AvText.overline.copyWith(color: c.onPrimary),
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

class AvPill extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color? tint;
  const AvPill({super.key, required this.text, this.icon, this.tint});
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return AvFx.pillGlass(
      c,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: tint ?? c.textSecondary),
            const SizedBox(width: 4),
          ],
          Text(text, style: AvText.overline.copyWith(color: tint ?? c.textSecondary)),
        ]),
      ),
    );
  }
}

class AvTag extends StatelessWidget {
  final String text;
  final bool shared;
  const AvTag({super.key, required this.text, this.shared = false});
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: shared ? c.brandViolet.withOpacity(0.15) : c.surface,
        borderRadius: BorderRadius.circular(AvRadius.pill),
        border: Border.all(color: shared ? c.brandViolet : AvColors.hairline(c)),
      ),
      child: Text(text,
          style: AvText.caption.copyWith(color: shared ? c.brandViolet : c.textSecondary)),
    );
  }
}

class AvChipPick extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const AvChipPick({super.key, required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final motionDuration = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : AvMotion.micro;
    return GestureDetector(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      child: AnimatedContainer(
        duration: motionDuration,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? c.brandViolet : c.surface,
          borderRadius: BorderRadius.circular(AvRadius.pill),
          border: Border.all(color: selected ? c.brandViolet : AvColors.hairline(c)),
        ),
        child: Text(label,
            style: AvText.caption.copyWith(color: selected ? c.onBrandViolet : c.textSecondary)),
      ),
    );
  }
}

Future<T?> avSheet<T>(BuildContext context,
    {required String title, String? subtitle, required Widget child, double heightFactor = 0.72}) {
  final c = AvColors.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.55),
    transitionAnimationController:
        AnimationController(vsync: Navigator.of(context), duration: AvMotion.emphasized),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(ctx).size.height * heightFactor,
        child: DecoratedBox(
          decoration: BoxDecoration(
              boxShadow: AvFx.elevation2(c),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
          child: AvFx.sheetGlass(
            c,
            Column(children: [
              const SizedBox(height: AvSpace.s12),
              Container(
                  width: AvSize.handleW, height: AvSize.handleH,
                  decoration: BoxDecoration(
                      color: c.divider.withOpacity(0.40),
                      borderRadius: BorderRadius.circular(999))),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: AvText.titleLarge.copyWith(color: c.textPrimary)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle, style: AvText.caption.copyWith(color: c.textSecondary)),
                      ],
                    ]),
                  ),
                  AvIconBtn(icon: Icons.close, size: AvSize.iconSmall,
                      onTap: () => Navigator.pop(ctx)),
                ]),
              ),
              Expanded(child: child),
            ]),
          ),
        ),
      ),
    ),
  );
}

class AvSection extends StatelessWidget {
  final String header;
  final List<Widget> rows;
  const AvSection({super.key, required this.header, required this.rows});
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
        child: Text(header.toUpperCase(),
            style: AvText.caption.copyWith(color: c.textSecondary, letterSpacing: 13 * 0.06)),
      ),
      ColoredBox(color: c.surface, child: Column(children: rows)),
      const SizedBox(height: AvSpace.airy),
    ]);
  }
}

class AvRow extends StatefulWidget {
  final IconData icon;
  final String label;
  final String? value;
  final bool destructive, pinned;
  final Widget? trailing;
  final VoidCallback? onTap;
  const AvRow({super.key, required this.icon, required this.label, this.value,
      this.destructive = false, this.pinned = false, this.trailing, this.onTap});
  @override
  State<AvRow> createState() => _AvRowState();
}

class _AvRowState extends State<AvRow> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final fg = widget.destructive ? c.error : c.textPrimary;
    final ic = widget.destructive ? c.error : c.textSecondary;
    final base = widget.pinned ? c.surfaceVariant : c.surface;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: Container(
        height: AvSize.rowSettings,
        color: _down ? AvColors.tone(base, 0.03, dark: c.dark) : base,
        child: Stack(children: [
          if (_down) Positioned.fill(child: ColoredBox(color: AvColors.pressed(fg))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Icon(widget.icon, size: AvSize.iconRow, color: ic),
              const SizedBox(width: AvSpace.s12),
              Expanded(child: Text(widget.label, style: AvText.bodyLarge.copyWith(color: fg))),
              if (widget.value != null)
                Flexible(
                  child: Text(widget.value!,
                      overflow: TextOverflow.ellipsis,
                      style: AvText.caption.copyWith(color: c.textSecondary)),
                ),
              if (widget.trailing != null) widget.trailing!
              else if (widget.onTap != null)
                Icon(Icons.chevron_right, size: AvSize.iconSmall, color: c.textSecondary),
            ]),
          ),
        ]),
      ),
    );
  }
}

class AvEmpty extends StatelessWidget {
  final String title;
  final String? body, actionLabel;
  final VoidCallback? onAction;
  const AvEmpty({super.key, required this.title, this.body, this.actionLabel, this.onAction});
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AvSpace.s32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(title, textAlign: TextAlign.center,
              style: AvText.titleMedium.copyWith(color: c.textPrimary)),
          if (body != null) ...[
            const SizedBox(height: AvSpace.s8),
            Text(body!, textAlign: TextAlign.center,
                style: AvText.bodyMedium.copyWith(color: c.textSecondary)),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AvSpace.s16),
            AvButton(label: actionLabel!, onTap: onAction),
          ],
        ]),
      ),
    );
  }
}

class AvErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const AvErrorBanner({super.key, required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return ColoredBox(
      color: c.surface,
      child: Row(children: [
        Container(width: 3, height: 48, color: c.error),
        const SizedBox(width: AvSpace.s12),
        Expanded(child: Text(message, style: AvText.bodyMedium.copyWith(color: c.textPrimary))),
        TextButton(onPressed: onRetry,
            child: Text('إعادة المحاولة', style: AvText.button.copyWith(color: c.primary))),
      ]),
    );
  }
}

class AvSkeleton extends StatefulWidget {
  final double width, height, radius;
  const AvSkeleton({super.key, this.width = double.infinity, required this.height,
      this.radius = AvRadius.card});
  @override
  State<AvSkeleton> createState() => _AvSkeletonState();
}

class _AvSkeletonState extends State<AvSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: AvMotion.skeletonLoop);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncShimmer();
  }

  void _syncShimmer() {
    if (MediaQuery.of(context).disableAnimations) {
      if (_c.isAnimating) _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        width: widget.width, height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment(-1 + 2 * _c.value, -1),
            end: Alignment(1 + 2 * _c.value, 1),
            colors: [
              c.surfaceVariant,
              Color.alphaBlend(Colors.white.withOpacity(0.15), c.surfaceVariant),
              c.surfaceVariant,
            ],
          ),
        ),
      ),
    );
  }
}

/// Media tile: network image (with §5 extraction + §17 failure) or generated art.
class AvMedia extends StatefulWidget {
  final String seed, glyph;
  final double glyphSize;
  const AvMedia({super.key, required this.seed, required this.glyph, this.glyphSize = 96});
  @override
  State<AvMedia> createState() => _AvMediaState();
}

class _AvMediaState extends State<AvMedia> {
  @override
  void initState() {
    super.initState();
    if (widget.seed.startsWith('http')) {
      AvContentColor.extract(widget.seed, NetworkImage(widget.seed));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    if (widget.seed.startsWith('http')) {
      return Image.network(
        widget.seed,
        fit: BoxFit.cover,
        frameBuilder: (_, child, frame, __) => AnimatedOpacity(
            opacity: frame == null ? 0 : 1, duration: AvMotion.crossfade, child: child),
        errorBuilder: (_, __, ___) => ColoredBox(
          color: c.surfaceVariant,
          child: Center(child: Icon(Icons.broken_image_outlined, size: 32, color: c.textSecondary)),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(gradient: AvFx.mediaArt(widget.seed)),
      child: Center(child: Text(widget.glyph, style: TextStyle(fontSize: widget.glyphSize))),
    );
  }
}

class AvScrollbar extends StatelessWidget {
  final Widget child;
  final ScrollController? controller;
  const AvScrollbar({super.key, required this.child, this.controller});
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return RawScrollbar(
      controller: controller, thickness: 4, radius: const Radius.circular(4),
      thumbColor: c.primary.withOpacity(0.45), child: child,
    );
  }
}

class AvTypingDots extends StatefulWidget {
  const AvTypingDots({super.key});
  @override
  State<AvTypingDots> createState() => _AvTypingDotsState();
}

class _AvTypingDotsState extends State<AvTypingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Row(mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final t = (_c.value - i * (150 / 900)) % 1.0;
          final s = 1 + 0.4 * (t < 0.5 ? t * 2 : (1 - t) * 2);
          return Padding(
            padding: const EdgeInsets.only(right: 5),
            child: Transform.scale(scale: s,
              child: Container(width: 6, height: 6,
                  decoration: BoxDecoration(color: c.textSecondary, shape: BoxShape.circle))),
          );
        }),
      ),
    );
  }
}
