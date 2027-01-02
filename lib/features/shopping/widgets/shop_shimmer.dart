import 'package:flutter/material.dart';

import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';

/// سكيلتون بلغة المتجر: مسح ضوئي منخفض التباين (قاعدة Feed Motion)،
/// يتوقف تحت تقليل الحركة، ويخمد تلقائيًا خارج الشاشة عبر TickerMode.
class ShopShimmer extends StatefulWidget {
  const ShopShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<ShopShimmer> createState() => _ShopShimmerState();
}

class _ShopShimmerState extends State<ShopShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = ShopMotion.reduced(context);
    if (reduced != _reduced) {
      _reduced = reduced;
      if (reduced) {
        _controller.stop();
      } else if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (!reduced && !_controller.isAnimating) {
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
    final p = context.shop;
    if (_reduced) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(-2 + 4 * t, -0.3),
            end: Alignment(4 * t, 0.3),
            colors: [p.shimmerBase, p.shimmerHighlight, p.shimmerBase],
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}

/// صندوق سكيلتون的基本 وحدة — أبعاد ثابتة تمنع قفز التخطيط.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = 8,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.shop.shimmerBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
