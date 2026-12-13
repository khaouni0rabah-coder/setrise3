/// Legacy Music palette.
///
/// IMPORTANT: this is still a dark-only compatibility palette. Music screens
/// that use these static fields do not fully follow Aurora Light mode yet.
/// Keep these names until the Music feature is migrated screen-by-screen to
/// `AuroraColors.ofContext(context)`; do not claim full Light-mode support.
library;

import 'package:flutter/material.dart';

class MusicColors {
  MusicColors._();
  static const Color bg = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color text = Color(0xFFFFFFFF);
  static const Color text2 = Color(0xFFAAB2C5);
  static const Color accent = Color(0xFF4CC9F0);
  static const Color like = Color(0xFFFF4D6D);
  static const Color border = Color(0xFF2A3443);
}
