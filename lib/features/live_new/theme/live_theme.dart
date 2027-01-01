import 'package:flutter/material.dart';

/// مصدر الحقيقة الوحيد لألوان وحركة وحدة البث.
/// أحادي SetRise: أسود/أبيض/Graphite ورماديات محايدة.
/// الوسائط تحتفظ بألوانها الطبيعية؛ لا Neon ولا تدرجات CTA ملونة.
/// اللوحة الفاتحة معرّفة منفصلة — ليست عكساً أعمى للداكنة.
class LiveTheme {
  // ————— اللوحة الداكنة (سياق الوسائط/الغرفة) —————
  static const Color canvas = Color(0xFF08090B);
  static const Color surface = Color(0xFF101215);
  static const Color surfaceSubtle = Color(0xFF171A1E);
  static const Color surfaceRaised = Color(0xFF1F2227);
  static const Color outline = Color(0xFF2B2F35);
  static const Color textPrimary = Color(0xFFF7F7F8);
  static const Color textSecondary = Color(0xFFA6A9B0);
  static const Color textTertiary = Color(0xFF777C85);
  static const Color textDisabled = Color(0xFF555B64);
  static const Color actionPrimary = Color(0xFFF7F7F8);
  static const Color onActionPrimary = Color(0xFF08090B);

  // ————— اللوحة الفاتحة (اللوحات السفلية والإعدادات) —————
  static const Color lightCanvas = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFAFAFB);
  static const Color lightSubtle = Color(0xFFF3F4F5);
  static const Color lightOutline = Color(0xFFE4E6E9);
  static const Color lightText = Color(0xFF111316);
  static const Color lightTextSecondary = Color(0xFF60646C);
  static const Color lightTextTertiary = Color(0xFF858A93);

  // ————— دلالي مقيد: مساحة صغيرة + أيقونة/نص، لا زخرفة —————
  static const Color danger = Color(0xFFD93A46);
  static const Color ok = Color(0xFF1E9E63);

  // —————aliases للحفاظ على كل مواضع الاستدعاء الحالية —————
  static const Color ink = canvas;
  static const Color paper = textPrimary;
  static const Color onMedia = textPrimary;
  static const Color onMediaSub = textSecondary;
  static const Color scrim = Color(0x99000000);
  static const Color sheet = lightCanvas;
  static const Color sheetInk = lightText;
  static const Color sheetSub = lightTextSecondary;
  static const Color hair = lightOutline;
  static const Color chip = lightSubtle;

  /// لون تمييزي على الأسطح الفاتحة (مفاتيح/حدود تحديد).
  static const Color ctaA = lightText;

  /// أيقونة هدية فوق الوسائط الداكنة. على اللوحة الفاتحة استخدم [sheetInk].
  static const Color gold = textPrimary;

  // ————— تدرجات وظيفية رمادية فقط (حماية قراءة النص فوق المسرح) —————
  static const LinearGradient stageVideo = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surfaceRaised, surface, canvas],
  );
  static const LinearGradient stageAudio = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surfaceSubtle, surface, canvas],
  );
  static const LinearGradient stageGame = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surface, surfaceSubtle, canvas],
  );
  static const LinearGradient mediaScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x8A000000), Color(0x00000000), Color(0xCC000000)],
  );

  // ————— الشكل —————
  static const double rSheet = 24, rCard = 20, rChip = 14, rPill = 999;

  // ————— الحركة: micro ‏150ms ‏easeOut (لا نظام توقيت موازٍ) —————
  static const Duration micro = Duration(milliseconds: 150);
  static const Duration sheetMotion = Duration(milliseconds: 260);
  static const Curve curve = Curves.easeOut;

  static TextStyle t(BuildContext c, double s, FontWeight w, Color col) =>
      Theme.of(c).textTheme.bodyMedium!.copyWith(fontSize: s, fontWeight: w, color: col);
}
