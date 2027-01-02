import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../theme/shop_palette.dart';

/// الفن التجاري للمنتج: هوية بصرية حتمية مولّدة من (artSeed + index).
/// هذا نظام رسوم متجهية مقصود لهذا المتجر التجريبي — ليس بديلًا عن صور
/// منتجات حقيقية في إنتاج حقيقي. نفس البذرة ⇒ نفس اللوحة دائمًا،
/// وفهرس المعرض يغيّر التكوين لا الهوية اللونية.
class ProductArt extends StatelessWidget {
  const ProductArt({
    super.key,
    required this.product,
    this.index = 0,
    this.radius = 0,
  }) : _icon = null,
       _seed = null;

  const ProductArt.raw({
    super.key,
    required IconData icon,
    required int seed,
    this.index = 0,
    this.radius = 0,
  }) : product = null,
       _icon = icon,
       _seed = seed;

  final Product? product;
  final IconData? _icon;
  final int? _seed;
  final int index;
  final double radius;

  static const List<double> _hues = [
    16, 205, 158, 262, 340, 45, 190, 22, 285, 130,
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final icon = _icon ?? product!.artIcon;
    final seed = _seed ?? product!.artSeed;
    final hue = _hues[seed % _hues.length];
    final variant = index % 5;

    final Color tintA;
    final Color tintB;
    final Color ink;
    final Color glow;
    if (p.isDark) {
      tintA = HSLColor.fromAHSL(1, hue, 0.32, 0.17).toColor();
      tintB = HSLColor.fromAHSL(1, (hue + 14) % 360, 0.30, 0.12).toColor();
      ink = HSLColor.fromAHSL(1, hue, 0.70, 0.72).toColor();
      glow = HSLColor.fromAHSL(1, hue, 0.80, 0.60).toColor();
    } else {
      tintA = HSLColor.fromAHSL(1, hue, 0.50, 0.94).toColor();
      tintB = HSLColor.fromAHSL(1, (hue + 14) % 360, 0.45, 0.88).toColor();
      ink = HSLColor.fromAHSL(1, hue, 0.72, 0.36).toColor();
      glow = HSLColor.fromAHSL(1, hue, 0.80, 0.60).toColor();
    }

    final alignment = switch (variant) {
      1 => const Alignment(0.22, -0.18),
      2 => const Alignment(-0.20, 0.12),
      3 => const Alignment(0, -0.06),
      4 => const Alignment(0.15, 0.20),
      _ => Alignment.center,
    };

    Widget art = LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final s = size.shortestSide;
        return CustomPaint(
          size: size,
          painter: _ArtPainter(
            seed: seed,
            variant: variant,
            icon: icon,
            tintA: tintA,
            tintB: tintB,
            ink: ink,
            glow: glow,
            isDark: p.isDark,
            iconAlignment: alignment,
          ),
          child: Align(
            alignment: alignment,
            child: Icon(
              icon,
              size: s * (variant == 1 ? 0.46 : 0.40),
              color: ink,
            ),
          ),
        );
      },
    );

    if (radius > 0) {
      art = ClipRRect(borderRadius: BorderRadius.circular(radius), child: art);
    }
    return art;
  }
}

/// مصغّرة مربعة جاهزة لصفوف السلة والطلبات لاحقًا.
class ProductArtThumb extends StatelessWidget {
  const ProductArtThumb({
    super.key,
    required this.icon,
    required this.seed,
    this.size = 56,
    this.radius = 12,
  });

  final IconData icon;
  final int seed;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ProductArt.raw(icon: icon, seed: seed, radius: radius),
    );
  }
}

class _ArtPainter extends CustomPainter {
  const _ArtPainter({
    required this.seed,
    required this.variant,
    required this.icon,
    required this.tintA,
    required this.tintB,
    required this.ink,
    required this.glow,
    required this.isDark,
    required this.iconAlignment,
  });

  final int seed;
  final int variant;
  final IconData icon;
  final Color tintA;
  final Color tintB;
  final Color ink;
  final Color glow;
  final bool isDark;
  final Alignment iconAlignment;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed * 97 + variant * 13);
    final s = size.shortestSide;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tintA, tintB],
        ).createShader(rect),
    );

    // توهج ناعم بمركز مشتق من البذرة
    final glowCenter = Offset(
      size.width * (0.5 + (rnd.nextDouble() - 0.5) * 0.6),
      size.height * (0.5 + (rnd.nextDouble() - 0.5) * 0.6),
    );
    canvas.drawCircle(
      glowCenter,
      s * 0.85,
      Paint()
        ..shader = RadialGradient(
          colors: [glow.withOpacity(isDark ? 0.30 : 0.35), glow.withOpacity(0)],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: s * 0.85)),
    );

    // حلقة قاعدة حول الأيقونة في التكوينين 0 و2
    if (variant == 0 || variant == 2) {
      final iconCenter = Offset(
        size.width / 2 + iconAlignment.x * size.width / 2,
        size.height / 2 + iconAlignment.y * size.height / 2,
      );
      canvas.drawCircle(
        iconCenter,
        s * 0.34,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.015
          ..color = ink.withOpacity(0.16),
      );
    }

    // نقاط انتشار خفيفة
    final dotPaint = Paint()..color = ink.withOpacity(0.10);
    for (var i = 0; i < 7; i++) {
      canvas.drawCircle(
        Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height),
        s * (0.008 + 0.02 * rnd.nextDouble()),
        dotPaint,
      );
    }

    // علامة مائية ضخمة للأيقونة بزاوية حتمية
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: s * 0.95,
          fontFamily: icon.fontFamily ?? 'MaterialIcons',
          color: ink.withOpacity(0.06),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(size.width * 0.74, size.height * 0.80);
    canvas.rotate((rnd.nextDouble() - 0.5) * 0.6 + variant * 0.15);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.seed != seed ||
      old.variant != variant ||
      old.icon != icon ||
      old.isDark != isDark ||
      old.tintA != tintA;
}
