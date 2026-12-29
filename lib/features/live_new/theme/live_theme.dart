import 'package:flutter/material.dart';

/// ثيم البث — معزول بالكامل هنا. لتبديله إلى Monochrome SetRise
/// غيّر القيم فقط؛ لا يوجد hex داخل الشاشات/الودجات.
class LiveTheme {
  // CTA كما في الصور (سماوي/فيروزي)
  static const Color ctaA = Color(0xFF22E6C9);
  static const Color ctaB = Color(0xFF33C6FF);
  static const LinearGradient cta = LinearGradient(colors: [ctaA, ctaB]);

  // خلفيات الأوضاع الصوتية/المتعددة (بنفسجي كما في الصور)
  static const LinearGradient purple = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF8A63FF), Color(0xFF5A48D8), Color(0xFF2E2A72)],
  );
  static const LinearGradient teal = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF123A44), Color(0xFF0B222B)],
  );
  static const LinearGradient red = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF7A1020), Color(0xFFE03A4E)],
  );

  static const Color ink = Color(0xFF101215);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color scrim = Color(0x99000000);
  static const Color sheet = Color(0xFFFFFFFF);
  static const Color sheetInk = Color(0xFF14161A);
  static const Color sheetSub = Color(0xFF6A7078);
  static const Color hair = Color(0xFFE7E9EC);
  static const Color chip = Color(0xFFF2F3F5);
  static const Color onMedia = Color(0xFFFFFFFF);
  static const Color danger = Color(0xFFE03A4E);
  static const Color ok = Color(0xFF18B26B);
  static const Color gold = Color(0xFFF5B841);

  static const double rSheet = 24, rCard = 20, rChip = 14, rPill = 999;

  // حركة متوافقة مع Aurora: micro 150ms easeOut
  static const Duration micro = Duration(milliseconds: 150);
  static const Duration sheetDur = Duration(milliseconds: 260);
  static const Curve curve = Curves.easeOut;

  static TextStyle t(BuildContext c, double s, FontWeight w, Color col) =>
      Theme.of(c).textTheme.bodyMedium!.copyWith(fontSize: s, fontWeight: w, color: col);
}
