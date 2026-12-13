/// Profile text styles mapped to the shared Aurora typography system.
///
/// These styles intentionally avoid hard-coded foreground colors. The active
/// screen resolves textPrimary/textSecondary from Aurora for Dark or Light.
library;

import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';

class ProfileTextStyles {
  ProfileTextStyles._();

  static final TextStyle h4 = AuroraTextStyles.displayLarge.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w900,
  );

  static final TextStyle h5 = AuroraTextStyles.titleLarge.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );

  static final TextStyle labelLarge = AuroraTextStyles.bodyLarge.copyWith(
    fontWeight: FontWeight.w700,
  );

  static final TextStyle body2 = AuroraTextStyles.bodyMedium.copyWith(
    height: 1.4,
  );

  static final TextStyle labelSmall = AuroraTextStyles.caption.copyWith(
    fontSize: 11,
  );

  static final TextStyle labelMedium = AuroraTextStyles.caption.copyWith(
    fontWeight: FontWeight.w600,
  );

  static final TextStyle body1 = AuroraTextStyles.bodyLarge;
}
