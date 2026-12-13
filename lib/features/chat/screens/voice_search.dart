import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/colors.dart';

class VoiceSearchScreen extends StatelessWidget {
  const VoiceSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatColors.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.mic_off_outlined, color: ChatColors.text2, size: 64),
                const SizedBox(height: 18),
                const Text(
                  'البحث الصوتي غير متصل',
                  style: TextStyle(color: ChatColors.text, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'لم يتم طلب إذن الميكروفون أو تشغيل التعرف على الكلام. ستتوفر الميزة بعد ربط محرك Speech Recognition.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ChatColors.text2, height: 1.5),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () => FeatureNotice.unavailable(context, 'البحث الصوتي'),
                  icon: const Icon(Icons.mic_off_outlined),
                  label: const Text('غير متاح حالياً'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
