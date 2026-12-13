/// Profile palette adapter — Aurora UI v4.0.
///
/// Do not keep screen-specific hex values here. Resolve the semantic palette
/// from the active Theme so Profile follows both Aurora Dark and Light.
library;

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ProfileColors {
  ProfileColors._();

  static AuroraColorTokens of(BuildContext context) =>
      AuroraColors.ofContext(context);
}
