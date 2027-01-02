import 'dart:async';

import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../services/cart_service.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';

/// عائلة تحكم السلة: زر الإضافة + أيقونة السلة بالعداد + عدّاد الكمية.
/// عقد microinteraction الكامل: هندسة ثابتة، حالات صادقة (لا spinner
/// مُختلق — الإضافة محلية متزامنة)، نقرات متكررة آمنة (دمج في السلة)،
/// haptics عند حدود الحالة فقط، وتقليل الحركة محترم.

enum _CartPhase { idle, added, capped }

class AddToCartButton extends StatefulWidget {
  const AddToCartButton({
    super.key,
    required this.product,
    required this.cart,
    this.options,
    this.quantity = 1,
    this.onNeedVariant,
    this.onResult,
    this.compact = false,
    this.expanded = false,
    this.label = 'أضف للسلة',
  });

  final Product product;
  final CartService cart;
  final Map<String, String>? options;
  final int quantity;

  /// عند وجود خيارات ولم تُحدد: يُستدعى بدل الإضافة (شيت الخيارات).
  final void Function(Product product)? onNeedVariant;

  /// نتيجة كل نقرة فعلية — للتوست الخارجي الاختياري.
  final void Function(AddResult result)? onResult;

  final bool compact;
  final bool expanded;
  final String label;

  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton> {
  _CartPhase _phase = _CartPhase.idle;
  bool _pressed = false;
  Timer? _settle;

  // نصوص ثابتة على تدرجات فاتحة في الوضعين لضمان التباين.
  static const Color _onSuccess = Color(0xFF052E1F);
  static const Color _onWarning = Color(0xFF2A1A05);

  @override
  void dispose() {
    _settle?.cancel();
    super.dispose();
  }

  bool get _disabled => widget.product.outOfStock;

  bool get _needsVariant =>
      widget.product.variantGroups.isNotEmpty &&
      widget.options == null &&
      widget.onNeedVariant != null;

  Map<String, String> _defaultOptions() => {
        for (final g in widget.product.variantGroups)
          g.id: g.options.first.id,
      };

  void _handleTap() {
    if (_disabled) return;
    if (_needsVariant) {
      ShopHaptics.select();
      widget.onNeedVariant!(widget.product);
      return;
    }
    final options = widget.options ??
        (widget.product.variantGroups.isNotEmpty
            ? _defaultOptions()
            : const <String, String>{});
    final result =
        widget.cart.add(widget.product, options: options, quantity: widget.quantity);

    switch (result) {
      case AddResult.added:
      case AddResult.merged:
        ShopHaptics.confirm();
        setState(() => _phase = _CartPhase.added);
      case AddResult.cappedAtStock:
      case AddResult.outOfStock:
        ShopHaptics.threshold();
        setState(() => _phase = _CartPhase.capped);
    }
    widget.onResult?.call(result);

    // النقر أثناء حالة النجاح مسموح: يدمج كمية ويعيد ضبط المؤقت
    // (retarget من الحالة الحالية، بلا قفل انتظار).
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _phase = _CartPhase.idle);
    });
  }

  String get _semanticLabel => switch (_phase) {
        _CartPhase.idle => _disabled ? 'غير متاح — نفدت الكمية' : widget.label,
        _CartPhase.added => 'تمت الإضافة إلى السلة',
        _CartPhase.capped => 'وصلت إلى الحد المتاح من المخزون',
      };

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final micro = ShopMotion.d(context, ShopMotion.micro);
    final fast = ShopMotion.d(context, ShopMotion.fast);

    final Widget content =
        widget.compact ? _buildCompact(p, micro, fast) : _buildFull(p, micro, fast);

    return Semantics(
      button: true,
      enabled: !_disabled,
      label: _semanticLabel,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor:
              _disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
            onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
            onTapCancel:
                _disabled ? null : () => setState(() => _pressed = false),
            onTap: _disabled ? null : _handleTap,
            child: content,
          ),
        ),
      ),
    );
  }

  // ──Compact: صندوق خارجي ثابت 44×44، التغذية كلها بالداخل ──
  Widget _buildCompact(ShopPalette p, Duration micro, Duration fast) {
    final Color bg;
    final Color fg;
    final IconData icon;
    if (_disabled) {
      bg = p.surfaceAlt;
      fg = p.inkDisabled;
      icon = Icons.remove_shopping_cart_outlined;
    } else {
      switch (_phase) {
        case _CartPhase.idle:
          bg = p.brand;
          fg = p.onBrand;
          icon = Icons.add_shopping_cart_rounded;
        case _CartPhase.added:
          bg = p.success;
          fg = _onSuccess;
          icon = Icons.check_rounded;
        case _CartPhase.capped:
          bg = p.warning;
          fg = _onWarning;
          icon = Icons.priority_high_rounded;
      }
    }

    return SizedBox(
      width: 44,
      height: 44,
      child: Center(
        child: AnimatedScale(
          scale: _pressed ? 0.90 : 1,
          duration: micro,
          curve: ShopMotion.standardCurve,
          child: AnimatedContainer(
            duration: fast,
            curve: ShopMotion.standardCurve,
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: micro,
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Icon(icon, key: ValueKey(icon), size: 20, color: fg),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ──Full: ارتفاع 48 ثابت، عرض ثابت عبر بقاء صف الحالة الجاهزة في التخطيط ──
  Widget _buildFull(ShopPalette p, Duration micro, Duration fast) {
    final Gradient? gradient;
    final Color foreground;
    if (_disabled) {
      gradient = null;
      foreground = p.inkDisabled;
    } else {
      switch (_phase) {
        case _CartPhase.idle:
          gradient = p.ctaGradient;
          foreground = p.onBrand;
        case _CartPhase.added:
          gradient = p.successGradient;
          foreground = _onSuccess;
        case _CartPhase.capped:
          gradient = LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [p.warning, p.brand],
          );
          foreground = _onWarning;
      }
    }

    Widget row(IconData icon, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: foreground),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge!
                    .copyWith(color: foreground),
              ),
            ),
          ],
        );

    final idleRow = row(
      _needsVariant ? Icons.tune_rounded : Icons.add_shopping_cart_rounded,
      _disabled ? 'نفدت الكمية' : (_needsVariant ? 'اختر الخيارات' : widget.label),
    );

    return SizedBox(
      height: 48,
      width: widget.expanded ? double.infinity : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: micro,
        curve: ShopMotion.standardCurve,
        child: AnimatedContainer(
          duration: fast,
          curve: ShopMotion.standardCurve,
          constraints: const BoxConstraints(minWidth: 150),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: gradient,
            color: _disabled ? p.inkDisabled.withOpacity(0.18) : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // صف الحالة الجاهزة يحجز العرض دائمًا — لا قفز هندسي.
              AnimatedOpacity(
                opacity: _phase == _CartPhase.idle ? 1 : 0,
                duration: micro,
                child: idleRow,
              ),
              if (_phase != _CartPhase.idle)
                AnimatedSwitcher(
                  duration: micro,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  ),
                  child: _phase == _CartPhase.added
                      ? row(Icons.check_circle_rounded, 'أضيفت للسلة',
                          )
                      : row(Icons.inventory_2_outlined, 'الحد المتاح للمخزون'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// أيقونة السلة بشارة حية مشتقة من نفس CartService الذي يغذي شاشة السلة —
/// لا عداد زخرفي مستقل. البadge تنبض عند تغيّر العدد فقط.
class CartActionButton extends StatelessWidget {
  const CartActionButton({
    super.key,
    required this.cart,
    required this.onTap,
  });

  final CartService cart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final count = cart.badgeCount;
        return IconButton(
          onPressed: onTap,
          tooltip: count == 0 ? 'سلة التسوق' : 'سلة التسوق ($count قطعة)',
          icon: SizedBox(
            width: 26,
            height: 24,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.shopping_cart_outlined, size: 24, color: p.ink),
                PositionedDirectional(
                  top: -4,
                  end: -6,
                  child: AnimatedSwitcher(
                    duration: ShopMotion.d(context, ShopMotion.fast),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: count == 0
                        ? const SizedBox.shrink(key: ValueKey('empty'))
                        : TweenAnimationBuilder<double>(
                            key: ValueKey(count),
                            tween: Tween(begin: 0.6, end: 1),
                            duration:
                                ShopMotion.d(context, ShopMotion.standard),
                            curve: ShopMotion.pop,
                            builder: (context, scale, child) =>
                                Transform.scale(scale: scale, child: child),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 1),
                              constraints: const BoxConstraints(minWidth: 17),
                              decoration: BoxDecoration(
                                color: p.deal,
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(color: p.canvas, width: 1.5),
                              ),
                              child: Text(
                                count > 99 ? '99+' : '$count',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  height: 1.3,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// عدّاد كمية بهندسة ثابتة، تبديل رقم اتجاهي، ضغط مطوّل للتكرار،
/// وحدود دنيا/قصوى صادقة مع حالات تعطيل واضحة.
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.compact = false,
    this.semanticLabel = 'الكمية',
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool compact;
  final String semanticLabel;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  int _dir = 1;

  void _step(int delta) {
    final next = (widget.value + delta).clamp(widget.min, widget.max);
    if (next == widget.value) return;
    _dir = delta;
    ShopHaptics.select();
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final h = widget.compact ? 36.0 : 44.0;
    final btn = widget.compact ? 34.0 : 42.0;
    final micro = ShopMotion.d(context, ShopMotion.micro);

    return Semantics(
      label: '${widget.semanticLabel}: ${widget.value}',
      excludeSemantics: true,
      child: Container(
        height: h,
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HoldButton(
              icon: Icons.remove_rounded,
              size: btn,
              enabled: widget.value > widget.min,
              label: 'إنقاص الكمية',
              onTrigger: () => _step(-1),
            ),
            SizedBox(
              width: widget.compact ? 34 : 42,
              child: AnimatedSwitcher(
                duration: micro,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: Offset(0, 0.5 * _dir),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: Text(
                  '${widget.value}',
                  key: ValueKey(widget.value),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                ),
              ),
            ),
            _HoldButton(
              icon: Icons.add_rounded,
              size: btn,
              enabled: widget.value < widget.max,
              label: 'زيادة الكمية',
              onTrigger: () => _step(1),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoldButton extends StatefulWidget {
  const _HoldButton({
    required this.icon,
    required this.size,
    required this.enabled,
    required this.label,
    required this.onTrigger,
  });

  final IconData icon;
  final double size;
  final bool enabled;
  final String label;
  final VoidCallback onTrigger;

  @override
  State<_HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<_HoldButton> {
  Timer? _delay;
  Timer? _repeat;
  bool _pressed = false;

  void _startHold() {
    if (!widget.enabled) return;
    _delay = Timer(const Duration(milliseconds: 400), () {
      _repeat = Timer.periodic(const Duration(milliseconds: 110), (_) {
        if (mounted && widget.enabled) widget.onTrigger();
      });
    });
  }

  void _stopHold() {
    _delay?.cancel();
    _repeat?.cancel();
    _delay = null;
    _repeat = null;
  }

  @override
  void dispose() {
    _stopHold();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.label,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? widget.onTrigger : null,
          onTapDown: widget.enabled
              ? (_) => setState(() => _pressed = true)
              : null,
          onTapUp: widget.enabled
              ? (_) => setState(() => _pressed = false)
              : null,
          onTapCancel:
              widget.enabled ? () => setState(() => _pressed = false) : null,
          onLongPressStart: widget.enabled ? (_) => _startHold() : null,
          onLongPressEnd: widget.enabled ? (_) => _stopHold() : null,
          onLongPressCancel: widget.enabled ? _stopHold : null,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Center(
              child: AnimatedScale(
                scale: _pressed ? 0.85 : 1,
                duration: ShopMotion.d(context, ShopMotion.micro),
                child: Icon(
                  widget.icon,
                  size: 18,
                  color: widget.enabled ? p.ink : p.inkDisabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
