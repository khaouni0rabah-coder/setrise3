import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

/// مصدر التوقيت الوحيد للمتجر — مبني على مهارة Motion Engineering:
/// الحركة سلوك منتج وليس زخرفة. لا أرقام مدة عشوائية داخل الودجتس.
abstract final class ShopMotion {
  // ── المدد (Aurora micro = 150ms easeOut كنقطة ارتكاز) ──
  static const Duration micro = Duration(milliseconds: 150); // أزرار/أيقونات
  static const Duration fast = Duration(milliseconds: 200); // تبديل حالات
  static const Duration standard = Duration(milliseconds: 300); // انتقالات
  static const Duration slow = Duration(milliseconds: 450); // شيتس/كشف
  static const Duration emphasis = Duration(milliseconds: 650); // لحظة نجاح
  static const Duration staggerStep = Duration(milliseconds: 45);

  // ── المنحنيات ──
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeIn;
  static const Curve standardCurve = Curves.easeOut;
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve pop = Curves.easeOutBack; // شارة السلة فقط — لحظة معنى

  // ── النوابض (للإيماءات المباشرة والارتداد القابل للمقاطعة) ──
  static const SpringDescription sheetSpring =
      SpringDescription(mass: 1, stiffness: 380, damping: 30);
  static const SpringDescription snapSpring =
      SpringDescription(mass: 1, stiffness: 300, damping: 20);
  static const SpringDescription gentleSpring =
      SpringDescription(mass: 1, stiffness: 180, damping: 22);

  /// احترام تقليل الحركة على مستوى النظام — مسار بديل ثابت دائمًا.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// مدة آمنة: صفر عند تقليل الحركة (الودجت يظل يعرض الحالة النهائية).
  static Duration d(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// تأخير تتابعي محدود السقف — لا سلسلة لا نهائية لقوائم طويلة.
  static Duration stagger(int index, {int maxItems = 8}) =>
      staggerStep * (index.clamp(0, maxItems));

  /// مسار صفحة موحّد: fade + انزلاق خفيف 12px — هادئ ومتكرر بلا إرهاق.
  static Route<T> route<T>(Widget page, {bool fullscreenDialog = false}) {
    return PageRouteBuilder<T>(
      opaque: true,
      fullscreenDialog: fullscreenDialog,
      transitionDuration: standard,
      reverseTransitionDuration: fast,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (context, animation, secondary, child) {
        if (reduced(context)) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: enter,
          reverseCurve: exit,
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
      },
    );
  }
}

/// خريطة اللمس — مرة واحدة عند حدّ حالة حقيقي، وليس كل rebuild.
/// تفشل بصمت إن كان الجهاز لا يدعمها؛ ليست قناة التغذية الوحيدة أبدًا.
abstract final class ShopHaptics {
  static bool enabled = true;

  /// اختيار تبويب/فلتر/تحديد عنصر.
  static void select() {
    if (enabled) HapticFeedback.selectionClick();
  }

  /// عبور عتبة (سحب/كمية) — مرة واحدة عند العبور.
  static void threshold() {
    if (enabled) HapticFeedback.lightImpact();
  }

  /// تأكيد فعل مقبول: إضافة للسلة/إرسال تقييم.
  static void confirm() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  /// إنجاز حقيقي مؤكد: طلب مكتمل فقط.
  static void milestone() {
    if (enabled) HapticFeedback.heavyImpact();
  }
}
