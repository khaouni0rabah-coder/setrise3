import 'package:flutter/material.dart';

/// Shows an explicit message for controls whose required service is not wired.
/// This avoids silent no-op buttons and, more importantly, false success claims.
class FeatureNotice {
  const FeatureNotice._();

  static void unavailable(BuildContext context, String feature) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('$feature غير متاح حالياً؛ لم يتم تنفيذ أي عملية.'),
        ),
      );
  }
}
