/// Settings palette adapter — Aurora UI v4.0.
///
/// Settings must follow the active system brightness; no fixed dark-mode
/// colors are declared in this feature.
library;

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class SettingsColors {
  SettingsColors._();

  static AuroraColorTokens of(BuildContext context) =>
      AuroraColors.ofContext(context);
}
