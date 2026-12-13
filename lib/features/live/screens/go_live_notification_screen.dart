import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GoLiveNotificationScreen extends StatelessWidget {
  const GoLiveNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LiveColors.bg,
      body: SafeArea(
        child: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.notifications_active, size: 64, color: LiveColors.accent),
            const SizedBox(height: 20),
            const Text('إشعارات البث', style: TextStyle(color: LiveColors.text, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            const Text('إعداد إشعارات المتابعين يحتاج خدمة Push متصلة.', style: TextStyle(color: LiveColors.text2)),
            const SizedBox(height: 20),
            SwitchListTile(
              title: const Text('تفعيل الإشعارات', style: TextStyle(color: LiveColors.text)),
              value: false,
              onChanged: null,
              activeColor: LiveColors.accent,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 28),
              child: Text(
                'المفتاح معطّل حتى لا يوحي بتفعيل إشعارات غير موجودة.',
                textAlign: TextAlign.center,
                style: TextStyle(color: LiveColors.text2, fontSize: 11),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
