import 'package:flutter/material.dart';
import 'live_theme.dart';

enum LiveRole {
  viewer('مشاهد'), guest('ضيف'), admin('أدمن'), host('صاحب البث');

  const LiveRole(this.label);
  final String label;
  bool get canModerate => this == admin || this == host;
}

Widget liveButton(IconData icon, String label, VoidCallback onTap,
        {bool active = false}) =>
    LiveIcon(icon: icon, label: label, onTap: onTap, active: active);

class LiveRoleBar extends StatelessWidget {
  final LiveRole role;
  final TextEditingController input;
  final ValueChanged<String> onSend;
  final bool micOn, camOn, pinned;
  final VoidCallback onMic, onCam, onFlip, onDashboard, onPin;
  final VoidCallback onLeaveSeat, onGift, onLike, onShare, onMore;

  const LiveRoleBar({
    super.key,
    required this.role,
    required this.input,
    required this.onSend,
    required this.micOn,
    required this.camOn,
    required this.pinned,
    required this.onMic,
    required this.onCam,
    required this.onFlip,
    required this.onDashboard,
    required this.onPin,
    required this.onLeaveSeat,
    required this.onGift,
    required this.onLike,
    required this.onShare,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final isHost = role == LiveRole.host;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (isHost || role == LiveRole.guest)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            liveButton(micOn ? Icons.mic_none : Icons.mic_off, 'المايك', onMic,
                active: !micOn),
            liveButton(camOn ? Icons.videocam_outlined : Icons.videocam_off, 'الكاميرا',
                onCam,
                active: !camOn),
            if (isHost) ...[
              liveButton(Icons.flip_camera_ios_outlined, 'قلب الكاميرا', onFlip),
              liveButton(Icons.tune, 'لوحة المضيف', onDashboard),
              liveButton(Icons.push_pin_outlined, 'المنتج المثبت', onPin,
                  active: pinned),
            ] else
              liveButton(Icons.logout, 'النزول من المقعد', onLeaveSeat),
          ]),
        ),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(
          child: TextField(
            controller: input,
            onSubmitted: onSend,
            textInputAction: TextInputAction.send,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'اكتب تعليقاً',
              hintStyle: const TextStyle(color: Colors.white70),
              isDense: true,
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Colors.white54)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Colors.white)),
            ),
          ),
        ),
        if (!isHost) ...[
          liveButton(Icons.card_giftcard, 'هدية', onGift),
          liveButton(Icons.favorite_border, 'إعجاب', onLike),
        ],
        liveButton(Icons.send_outlined, 'مشاركة', onShare),
        liveButton(Icons.more_horiz, 'المزيد', onMore),
      ]),
    ]);
  }
}
