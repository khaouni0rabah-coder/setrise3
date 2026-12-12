/// Legacy static shop palette retained for source compatibility only.
///
/// New and migrated shop widgets must use `context.shopColors` so colors
/// follow the selected Aurora Dark / Light theme.
library;

import 'package:flutter/material.dart';
import 'package:setrise/core/theme/app_colors.dart' as aurora;

@Deprecated('Use context.shopColors for Aurora Dark/Light adaptive colors.')
class ShopColors {
  ShopColors._();
  static const Color bg = Color(0xFF0B0F14);
  static const Color surface = Color(0xFF131922);
  static const Color text = Color(0xFFFFFFFF);
  static const Color text2 = Color(0xFFAAB2C5);

  /// Aurora warning #F4B400 (was orange #FF9500).
  static const Color accent = Color(0xFFF4B400);

  static const Color red = Color(0xFFEB4D4B);
  static const Color green = Color(0xFF2ECC71);
  static const Color border = Color(0xFF2A3443);

  /// Aurora warning #F4B400 (was gold #FFD60A).
  static const Color gold = Color(0xFFF4B400);
}


/// Resolves the shop's legacy color roles from the active Aurora theme.
///
/// All shop screens should read colors through `context.shopColors` so the
/// same widget tree follows the selected Dark / Light theme automatically.
extension ShopContextColors on BuildContext {
  aurora.AuroraColorTokens get shopColors =>
      aurora.AuroraColors.ofContext(this);
}
