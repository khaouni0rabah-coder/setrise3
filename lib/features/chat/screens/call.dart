import 'package:flutter/material.dart';

import '../models/models.dart';
import '../theme/colors.dart';

/// Honest unavailable state until a real RTC provider is configured.
/// This screen must never simulate ringing or display a connected call.
class CallScreen extends StatelessWidget {
  final User user;
  final bool isVideo;
  const CallScreen({super.key, required this.user, required this.isVideo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatColors.bg,
      appBar: AppBar(
        backgroundColor: ChatColors.bg,
        foregroundColor: ChatColors.text,
        elevation: 0,
        title: Text(isVideo ? 'مكالمة فيديو' : 'مكالمة صوتية'),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 52,
                  backgroundColor: ChatColors.surface,
                  child: Text(user.avatar, style: const TextStyle(fontSize: 48)),
                ),
                const SizedBox(height: 18),
                Text(user.name,
                    style: const TextStyle(color: ChatColors.text, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                const Icon(Icons.videocam_off_outlined, color: ChatColors.text2, size: 36),
                const SizedBox(height: 12),
                const Text(
                  'المكالمات غير متاحة حالياً',
                  style: TextStyle(color: ChatColors.text, fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  'لم يتم ربط خادم اتصال صوتي أو مرئي (RTC). لم تبدأ مكالمة ولم يتم الاتصال بالطرف الآخر.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ChatColors.text2, height: 1.5),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('العودة إلى المحادثة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
