/// Chat colors — Aurora UI v4.0 alias.
///
/// Aurora is the single source of truth (lib/core/theme/app_colors.dart).
/// Field names are kept so existing call sites keep compiling.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ChatColors {
  ChatColors._();

  static const Color bg = AuroraColors.dark.background;
  static const Color surface = AuroraColors.dark.surface;
  static const Color text = AuroraColors.dark.textPrimary;
  static const Color text2 = AuroraColors.dark.textSecondary;
  static const Color border = AuroraColors.dark.divider;

  /// Aurora secondary #4CC9F0 (was iOS blue #007AFF).
  static const Color accent = AuroraColors.dark.secondary;

  static const Color online = AuroraColors.dark.success;

  /// Own-message bubble: surfaceVariant + 10% primary overlay
  /// (spec section 12). Computed from Aurora tokens instead of the
  /// precomputed literal #2E3643. Was solid blue #007AFF with white text.
  static Color get outgoing => Color.alphaBlend(
      AuroraColors.dark.primary.withOpacity(0.10),
      AuroraColors.dark.surfaceVariant);

  /// Other person's messages have no bubble in Aurora (plain text on
  /// background); kept for legacy call sites.
  static const Color incoming = AuroraColors.dark.surfaceVariant;
}
