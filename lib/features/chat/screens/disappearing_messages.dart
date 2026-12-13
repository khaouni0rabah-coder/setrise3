import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/colors.dart';

class DisappearingScreen extends StatefulWidget {
  const DisappearingScreen({super.key});

  @override
  State<DisappearingScreen> createState() => _DisappearingScreenState();
}

class _DisappearingScreenState extends State<DisappearingScreen> {
  String _selected = 'إيقاف';

  @override
  Widget build(BuildContext context) {
    final options = ['إيقاف', '24 ساعة', '7 أيام', '90 يومًا'];
    return Scaffold(
      backgroundColor: ChatColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back, color: ChatColors.text)),
                  const SizedBox(width: 12),
                  const Text('الرسائل المؤقتة', style: TextStyle(color: ChatColors.text, fontSize: 20, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'معاينة فقط: إعدادات اختفاء الرسائل غير محفوظة ولا تُطبّق على المحادثات حالياً.',
                style: TextStyle(color: ChatColors.text2, height: 1.4),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: options.map((o) => ListTile(
                  title: Text(o, style: const TextStyle(color: ChatColors.text)),
                  trailing: _selected == o ? const Icon(Icons.check, color: ChatColors.accent) : null,
                  onTap: () => FeatureNotice.unavailable(context, 'تطبيق إعداد اختفاء الرسائل على المحادثة'),
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
