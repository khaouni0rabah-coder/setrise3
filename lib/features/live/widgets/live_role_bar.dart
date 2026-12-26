import 'package:flutter/material.dart';

enum LiveRole {
  viewer('مشاهد'),
  guest('ضيف'),
  admin('أدمن'),
  host('صاحب البث');

  const LiveRole(this.label);
  final String label;
  bool get canModerate => this == admin || this == host;
}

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

  Widget _btn(IconData icon, String label, VoidCallback onTap,
          {bool active = false}) =>
      IconButton(
        tooltip: label,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: active ? Colors.white : Colors.black54,
          foregroundColor: active ? Colors.black : Colors.white,
        ),
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: Icon(icon, key: ValueKey(icon)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final isHost = role == LiveRole.host;
    final onStage = isHost || role == LiveRole.guest;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      AnimatedSize(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        child: !onStage
            ? const SizedBox(width: double.infinity)
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _btn(micOn ? Icons.mic : Icons.mic_off, 'المايك', onMic,
                      active: !micOn),
                  _btn(camOn ? Icons.videocam : Icons.videocam_off,
                      'الكاميرا', onCam,
                      active: !camOn),
                  if (isHost) ...[
                    _btn(Icons.flip_camera_ios_outlined, 'قلب الكاميرا', onFlip),
                    _btn(Icons.tune, 'لوحة المضيف', onDashboard),
                    _btn(Icons.push_pin_outlined, 'المنتج المثبت', onPin,
                        active: pinned),
                  ] else
                    _btn(Icons.logout, 'النزول من المقعد', onLeaveSeat),
                ]),
              ),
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
              hintStyle: const TextStyle(color: Colors.white60),
              filled: true,
              fillColor: Colors.black54,
              isDense: true,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        if (!isHost) ...[
          _btn(Icons.card_giftcard, 'هدية', onGift),
          _btn(Icons.favorite_border, 'إعجاب', onLike),
        ],
        _btn(Icons.share_outlined, 'مشاركة', onShare),
        _btn(Icons.more_horiz, 'المزيد', onMore),
      ]),
    ]);
  }
}
