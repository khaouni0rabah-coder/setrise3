import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/voice_room_model.dart';

/// بلاطة مشارك في غرفة الصوت (مضيف/متحدث/مستمع).
class VoiceParticipantTile extends StatelessWidget {
  final VoiceRoomParticipant participant;
  final VoidCallback onTap;
  final VoidCallback? onToggleMute;

  const VoiceParticipantTile({
    super.key, required this.participant,
    required this.onTap, this.onToggleMute,
  });

  @override
  Widget build(BuildContext context) {
    final p = participant;
    return ListTile(
      onTap: onTap,
      leading: Stack(children: [
        CircleAvatar(
          backgroundColor: LiveColors.accent.withOpacity(0.1),
          child: Text(p.avatar, style: const TextStyle(fontSize: 22)),
        ),
        if (p.isMuted)
          Positioned(bottom: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: LiveColors.accent, shape: BoxShape.circle),
              child: const Icon(Icons.mic_off, color: Colors.white, size: 10),
            )),
      ]),
      title: Text(p.userName, style: const TextStyle(color: LiveColors.text, fontSize: 14)),
      subtitle: Text(
        p.role == VoiceRoomRole.host ? 'مضيف'
            : p.role == VoiceRoomRole.moderator ? 'مشرف'
            : p.role == VoiceRoomRole.speaker ? 'متحدث' : 'مستمع',
        style: const TextStyle(color: LiveColors.text2, fontSize: 11),
      ),
      trailing: p.hasRaisedHand
          ? const Icon(Icons.back_hand, color: LiveColors.gold, size: 16)
          : (onToggleMute != null
              ? IconButton(
                  icon: Icon(p.isMuted ? Icons.mic : Icons.mic_off,
                      color: p.isMuted ? LiveColors.accent : LiveColors.text2, size: 18),
                  onPressed: onToggleMute)
              : null),
    );
  }
}
