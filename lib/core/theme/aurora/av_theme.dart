// Backwards-compatible theme entry point for the Date v2 shell.
// The app uses one theme implementation: AuroraTheme.
import 'package:flutter/material.dart';

import '../app_theme.dart';

class AvTheme {
  AvTheme._();

  static ThemeData dark() => AuroraTheme.dark();
  static ThemeData light() => AuroraTheme.light();
}
