import 'package:flutter/material.dart';

import 'shop_motion.dart';
import 'shop_palette.dart';

/// ThemeData كامل مبني على ShopPalette — أرقام جدولية للأسعار،
/// أهداف لمس 44×44، سكرول بار بلغة المتجر، وانتقالات صفحات موحّدة.
/// ملاحظة خطوط: يمكن تسجيل Cairo/Tajawal لاحقًا في pubspec؛
/// لا نفترض أصل خط غير موجود — الافتراضي يعرض العربية بشكل صحيح.
abstract final class ShopTheme {
  static ThemeData light() => _build(ShopPalette.light, Brightness.light);
  static ThemeData dark() => _build(ShopPalette.dark, Brightness.dark);

  static ThemeData _build(ShopPalette p, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.brand,
      onPrimary: p.onBrand,
      primaryContainer: p.brandSoft,
      onPrimaryContainer: p.brandDeep,
      secondary: p.trust,
      onSecondary: Colors.white,
      secondaryContainer: p.trustSoft,
      onSecondaryContainer: p.trust,
      tertiary: p.coupon,
      onTertiary: Colors.white,
      error: p.danger,
      onError: Colors.white,
      errorContainer: p.dangerSoft,
      onErrorContainer: p.danger,
      surface: p.surface,
      onSurface: p.ink,
      onSurfaceVariant: p.inkSecondary,
      outline: p.outlineStrong,
      outlineVariant: p.outline,
      surfaceContainerHighest: p.surfaceAlt,
      scrim: p.scrim,
    );

    const tabular = [FontFeature.tabularFigures()];

    final text = TextTheme(
      displaySmall: TextStyle(
          fontSize: 34, fontWeight: FontWeight.w800, color: p.ink, height: 1.2),
      headlineMedium: TextStyle(
          fontSize: 28, fontWeight: FontWeight.w800, color: p.ink, height: 1.25),
      headlineSmall: TextStyle(
          fontSize: 24, fontWeight: FontWeight.w700, color: p.ink, height: 1.3),
      titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: p.ink,
          height: 1.35,
          fontFeatures: tabular),
      titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: p.ink,
          height: 1.4,
          fontFeatures: tabular),
      titleSmall: TextStyle(
          fontSize: 15, fontWeight: FontWeight.w600, color: p.ink, height: 1.4),
      bodyLarge: TextStyle(fontSize: 16, color: p.ink, height: 1.5),
      bodyMedium: TextStyle(
          fontSize: 14, color: p.ink, height: 1.5, fontFeatures: tabular),
      bodySmall: TextStyle(
          fontSize: 13, color: p.inkSecondary, height: 1.45, fontFeatures: tabular),
      labelLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: p.ink,
          height: 1.2,
          fontFeatures: tabular),
      labelMedium: TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600, color: p.inkSecondary),
      labelSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: p.inkTertiary,
          letterSpacing: 0.2,
          fontFeatures: tabular),
    );

    final shape14 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: [p],
      scaffoldBackgroundColor: p.canvas,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: text,
      iconTheme: IconThemeData(color: p.inkSecondary, size: 24),
      dividerTheme: DividerThemeData(color: p.outline, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle:
            TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: p.ink),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.brand,
          foregroundColor: p.onBrand,
          disabledBackgroundColor: p.inkDisabled.withOpacity(0.3),
          disabledForegroundColor: p.inkDisabled,
          elevation: 0,
          minimumSize: const Size(64, 48), // هندسة ثابتة — لا قفز تخطيط
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: shape14,
          textStyle: text.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.brand,
          foregroundColor: p.onBrand,
          minimumSize: const Size(64, 48),
          shape: shape14,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(64, 48),
          side: BorderSide(color: p.outlineStrong, width: 1.4),
          shape: shape14,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.priceColor,
          textStyle: text.labelLarge,
          minimumSize: const Size(44, 44),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          foregroundColor: WidgetStatePropertyAll(p.inkSecondary),
          overlayColor: WidgetStatePropertyAll(p.brand.withOpacity(0.08)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.brand,
        foregroundColor: p.onBrand,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        hintStyle: TextStyle(color: p.inkTertiary, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        prefixIconColor: p.inkTertiary,
        suffixIconColor: p.inkTertiary,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.outline)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.outline)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.brand, width: 1.6)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.danger)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: p.danger, width: 1.6)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceAlt,
        selectedColor: p.brandSoft,
        checkmarkColor: p.brandDeep,
        labelStyle: TextStyle(
            color: p.ink, fontSize: 13, fontWeight: FontWeight.w600),
        side: BorderSide(color: p.outline),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.ink,
        unselectedLabelColor: p.inkTertiary,
        labelStyle:
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        indicatorSize: TabBarIndicatorSize.label,
        indicator: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.brand, width: 2.5)),
        ),
        dividerColor: Colors.transparent,
      ),
      // سكرول بار بلغة المتجر — ليس افتراضي المتصفح/النظام
      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(4),
        thickness: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.dragged)
                ? 7.0
                : 5.0),
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.dragged)
                ? p.brand
                : p.brand.withOpacity(0.45)),
        trackColor: WidgetStatePropertyAll(p.outline.withOpacity(0.25)),
        trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
        crossAxisMargin: 2,
        mainAxisMargin: 4,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        modalBackgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.outlineStrong,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: TextStyle(color: p.canvas, fontSize: 14),
        actionTextColor: p.brand,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.brand,
        linearTrackColor: p.brandSoft,
        circularTrackColor: p.brandSoft,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? p.brand : Colors.transparent),
        checkColor: WidgetStatePropertyAll(p.onBrand),
        side: BorderSide(color: p.outlineStrong, width: 1.5),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? p.onBrand : p.surface),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? p.brand : p.surfaceAlt),
        trackOutlineColor: WidgetStatePropertyAll(p.outlineStrong),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.brand,
        inactiveTrackColor: p.brandSoft,
        thumbColor: p.brand,
        overlayColor: p.brand.withOpacity(0.12),
        trackHeight: 4,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: p.deal,
        textColor: Colors.white,
        textStyle:
            const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
            color: p.ink, borderRadius: BorderRadius.circular(10)),
        textStyle: TextStyle(color: p.canvas, fontSize: 12),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.inkSecondary,
        textColor: p.ink,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: _ShopTransitions(),
        TargetPlatform.iOS: _ShopTransitions(),
        TargetPlatform.macOS: _ShopTransitions(),
        TargetPlatform.windows: _ShopTransitions(),
        TargetPlatform.linux: _ShopTransitions(),
      }),
    );
  }
}

class _ShopTransitions extends PageTransitionsBuilder {
  const _ShopTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (ShopMotion.reduced(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: ShopMotion.enter,
      reverseCurve: ShopMotion.exit,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
