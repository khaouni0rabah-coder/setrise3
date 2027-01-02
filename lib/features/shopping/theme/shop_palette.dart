import 'package:flutter/material.dart';

/// هوية متجر SetRise — نظام ألوان تجاري جريء مشتق من طاقة السوق:
/// برتقالي لهبي مهيمن، قرمزي للعروض، نيلي للثقة، أخضر للتوفير،
/// ذهبي للتقييم، ماجنتا للكوبونات — فوق محايدات دافئة.
/// كل لون هنا semantic token؛ ممنوع hex عشوائي داخل الودجتس.
@immutable
class ShopPalette extends ThemeExtension<ShopPalette> {
  const ShopPalette({
    required this.isDark,
    required this.canvas,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceSunken,
    required this.ink,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.inkDisabled,
    required this.outline,
    required this.outlineStrong,
    required this.scrim,
    required this.brand,
    required this.brandDeep,
    required this.brandSoft,
    required this.onBrand,
    required this.deal,
    required this.dealSoft,
    required this.trust,
    required this.trustSoft,
    required this.success,
    required this.successDeep,
    required this.successSoft,
    required this.star,
    required this.coupon,
    required this.couponSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  final bool isDark;

  // المحايدات الدافئة
  final Color canvas;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceSunken;
  final Color ink;
  final Color inkSecondary;
  final Color inkTertiary;
  final Color inkDisabled;
  final Color outline;
  final Color outlineStrong;
  final Color scrim;

  // العائلة المهيمنة — البرتقالي اللهبي
  final Color brand;
  final Color brandDeep;
  final Color brandSoft;
  final Color onBrand;

  // الأكسنتات full-chroma
  final Color deal; // قرمزي العروض الخاطفة
  final Color dealSoft;
  final Color trust; // نيلي كهربائي — موثّق/آمن
  final Color trustSoft;
  final Color success; // أخضر التوفير والشحن المجاني
  final Color successDeep;
  final Color successSoft;
  final Color star; // ذهبي التقييم
  final Color coupon; // ماجنتا الكوبونات
  final Color couponSoft;

  // دلالية
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color info;
  final Color infoSoft;

  // سكيلتون
  final Color shimmerBase;
  final Color shimmerHighlight;

  /// لون السعر: يحقق تباين قراءة على الوضعين (AA للنص).
  Color get priceColor => isDark ? brand : brandDeep;

  // تدرجات وظيفية عبر ألوان مختلفة فعليًا — ليست زخرفة عشوائية
  LinearGradient get ctaGradient => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [brand, const Color(0xFFFF8A00)],
      );

  LinearGradient get dealGradient => const LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [Color(0xFFE11D48), Color(0xFFFF4E11)],
      );

  LinearGradient get couponGradient => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [coupon, const Color(0xFF7C3AED)],
      );

  LinearGradient get trustGradient => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [trust, info],
      );

  LinearGradient get successGradient => const LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [Color(0xFF00A870), Color(0xFF7BC618)],
      );

  LinearGradient get heroGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [surfaceAlt, canvas],
      );

  // ── الوضع الفاتح: كريمي دافئ ──
  static const ShopPalette light = ShopPalette(
    isDark: false,
    canvas: Color(0xFFFAF6F0),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF5EFE7),
    surfaceSunken: Color(0xFFEFE8DE),
    ink: Color(0xFF241B15),
    inkSecondary: Color(0xFF6E6156),
    inkTertiary: Color(0xFF9C8F83),
    inkDisabled: Color(0xFFC8BCB0),
    outline: Color(0xFFEDE3D8),
    outlineStrong: Color(0xFFDACDBE),
    scrim: Color(0xCC241B15),
    brand: Color(0xFFFF4E11),
    brandDeep: Color(0xFFC93A00),
    brandSoft: Color(0xFFFFE7DC),
    onBrand: Color(0xFFFFFFFF),
    deal: Color(0xFFE11D48),
    dealSoft: Color(0xFFFFE3EA),
    trust: Color(0xFF3D5AFE),
    trustSoft: Color(0xFFE5EAFF),
    success: Color(0xFF00A870),
    successDeep: Color(0xFF00754F),
    successSoft: Color(0xFFDDF5EA),
    star: Color(0xFFFFB300),
    coupon: Color(0xFFE01A83),
    couponSoft: Color(0xFFFBE0F0),
    warning: Color(0xFFF59E0B),
    warningSoft: Color(0xFFFCF0D8),
    danger: Color(0xFFDC2626),
    dangerSoft: Color(0xFFFDE3E3),
    info: Color(0xFF0EA5E9),
    infoSoft: Color(0xFFDFF2FC),
    shimmerBase: Color(0xFFEFE7DD),
    shimmerHighlight: Color(0xFFF8F2EA),
  );

  // ── الوضع الداكن: فحمي دافئ — ليس عكس أعمى للفاتح ──
  static const ShopPalette dark = ShopPalette(
    isDark: true,
    canvas: Color(0xFF14100D),
    surface: Color(0xFF1E1813),
    surfaceAlt: Color(0xFF26201A),
    surfaceSunken: Color(0xFF191410),
    ink: Color(0xFFF7F2EC),
    inkSecondary: Color(0xFFB5A99D),
    inkTertiary: Color(0xFF877C71),
    inkDisabled: Color(0xFF554C43),
    outline: Color(0xFF372E26),
    outlineStrong: Color(0xFF4A3F35),
    scrim: Color(0xE60D0A08),
    brand: Color(0xFFFF6A33),
    brandDeep: Color(0xFFFF8A5C),
    brandSoft: Color(0xFF3A1D0F),
    onBrand: Color(0xFF1A0D05),
    deal: Color(0xFFFF4D6D),
    dealSoft: Color(0xFF3B1220),
    trust: Color(0xFF7C8CFF),
    trustSoft: Color(0xFF171E3D),
    success: Color(0xFF2ED598),
    successDeep: Color(0xFF2ED598),
    successSoft: Color(0xFF0E2B21),
    star: Color(0xFFFFC53D),
    coupon: Color(0xFFFF5CA8),
    couponSoft: Color(0xFF35122A),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0xFF33230A),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF341414),
    info: Color(0xFF38BDF8),
    infoSoft: Color(0xFF0E2733),
    shimmerBase: Color(0xFF26201A),
    shimmerHighlight: Color(0xFF332B23),
  );

  @override
  ShopPalette copyWith({
    bool? isDark,
    Color? canvas,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceSunken,
    Color? ink,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? inkDisabled,
    Color? outline,
    Color? outlineStrong,
    Color? scrim,
    Color? brand,
    Color? brandDeep,
    Color? brandSoft,
    Color? onBrand,
    Color? deal,
    Color? dealSoft,
    Color? trust,
    Color? trustSoft,
    Color? success,
    Color? successDeep,
    Color? successSoft,
    Color? star,
    Color? coupon,
    Color? couponSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
    Color? info,
    Color? infoSoft,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return ShopPalette(
      isDark: isDark ?? this.isDark,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkTertiary: inkTertiary ?? this.inkTertiary,
      inkDisabled: inkDisabled ?? this.inkDisabled,
      outline: outline ?? this.outline,
      outlineStrong: outlineStrong ?? this.outlineStrong,
      scrim: scrim ?? this.scrim,
      brand: brand ?? this.brand,
      brandDeep: brandDeep ?? this.brandDeep,
      brandSoft: brandSoft ?? this.brandSoft,
      onBrand: onBrand ?? this.onBrand,
      deal: deal ?? this.deal,
      dealSoft: dealSoft ?? this.dealSoft,
      trust: trust ?? this.trust,
      trustSoft: trustSoft ?? this.trustSoft,
      success: success ?? this.success,
      successDeep: successDeep ?? this.successDeep,
      successSoft: successSoft ?? this.successSoft,
      star: star ?? this.star,
      coupon: coupon ?? this.coupon,
      couponSoft: couponSoft ?? this.couponSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  ShopPalette lerp(ThemeExtension<ShopPalette>? other, double t) {
    if (other is! ShopPalette) return this;
    return ShopPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkTertiary: Color.lerp(inkTertiary, other.inkTertiary, t)!,
      inkDisabled: Color.lerp(inkDisabled, other.inkDisabled, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineStrong: Color.lerp(outlineStrong, other.outlineStrong, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandDeep: Color.lerp(brandDeep, other.brandDeep, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      deal: Color.lerp(deal, other.deal, t)!,
      dealSoft: Color.lerp(dealSoft, other.dealSoft, t)!,
      trust: Color.lerp(trust, other.trust, t)!,
      trustSoft: Color.lerp(trustSoft, other.trustSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successDeep: Color.lerp(successDeep, other.successDeep, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      star: Color.lerp(star, other.star, t)!,
      coupon: Color.lerp(coupon, other.coupon, t)!,
      couponSoft: Color.lerp(couponSoft, other.couponSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
    );
  }
}

/// وصول سريع من أي BuildContext: `context.shop.brand`
extension ShopPaletteContext on BuildContext {
  ShopPalette get shop => Theme.of(this).extension<ShopPalette>()!;
}
