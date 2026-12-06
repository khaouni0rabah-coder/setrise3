// نقطة الدخول كما هي في main_screen.dart:51 — الآن تفتح نظام Date الكامل.
import 'package:flutter/material.dart';

import '../v2/date_shell.dart';

class DateHomeScreen extends StatelessWidget {
  const DateHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const DateShellScreen();
}
