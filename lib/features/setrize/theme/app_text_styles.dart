/// SetRize text styles — Aurora UI v4.0 alias.
///
/// All roles now come from [AuroraTextStyles] (Inter, spec section 2).
/// Field names are kept so existing call sites keep compiling.
/// NOTE: these are `static final`, not `static const` — google_fonts
/// resolves Inter at runtime, so the styles cannot be compile-time
/// constants.
library;

import 'package:flutter/material.dart';

import '../../../core/theme/app_text_styles.dart';

class SetTextStyles {
  SetTextStyles._();

  static final TextStyle labelLarge = AuroraTextStyles.bodyLarge.copyWith(
    fontWeight: FontWeight.w700,
    color: Color(0xFFFFFFFF),
  );
  static final TextStyle labelSmall = AuroraTextStyles.caption.copyWith(
    fontSize: 11,
    color: Color(0xFFAAB2C5),
  );
  static final TextStyle body2 = AuroraTextStyles.bodyMedium.copyWith(
    color: Color(0xFFFFFFFF).withOpacity(0.70),
  );
  static final TextStyle postTitle = AuroraTextStyles.bodyMedium.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: Color(0xFFFFFFFF),
  );
  static final TextStyle h5 = AuroraTextStyles.titleLarge.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: Color(0xFFFFFFFF),
  );
}
