/// Chat colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ChatColors {
  ChatColors._();

  static const Color bg = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color text = Color(0xFFFFFFFF);
  static const Color text2 = Color(0xFFAAB2C5);
  static const Color border = Color(0xFF2A3443);

  /// Aurora secondary #4CC9F0 (was iOS blue #007AFF).
  static const Color accent = Color(0xFF4CC9F0);

  static const Color online = Color(0xFF2ECC71);

  /// Own-message bubble: surfaceVariant + 10% primary overlay
  /// (spec section 12). Computed from Aurora tokens instead of the
  /// precomputed literal #2E3643. Was solid blue #007AFF with white text.
  static Color get outgoing => Color.alphaBlend(
      AuroraColors.dark.primary.withOpacity(0.10), Color(0xFF1A2230));

  /// Other person's messages have no bubble in Aurora (plain text on
  /// background); kept for legacy call sites.
  static const Color incoming = Color(0xFF1A2230);
}
