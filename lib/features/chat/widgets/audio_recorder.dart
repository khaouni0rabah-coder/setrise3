import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';
import '../theme/colors.dart';

/// Legacy chat recorder placeholder. Sending a real voice note requires a
/// recorded file path and an authenticated media upload endpoint; this widget
/// must not simulate a recording timer or invoke onSend with fake duration.
class AudioRecorder extends StatelessWidget {
  final Function(Duration) onSend;

  const AudioRecorder({super.key, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'التسجيل الصوتي غير متصل',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => FeatureNotice.unavailable(context, 'تسجيل وإرسال رسالة صوتية'),
        child: Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: ChatColors.surface,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.mic_off_outlined, color: ChatColors.text2, size: 22),
        ),
      ),
    );
  }
}
