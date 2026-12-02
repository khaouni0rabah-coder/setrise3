import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// لوحة تحكم المضيف الأساسية (إنهاء، إعدادات، دعوة، كاميرا، فلاش، تجميل، موسيقى).
class HostControlPanel extends StatelessWidget {
  final VoidCallback onEnd, onSettings, onInvite, onFlipCamera,
      onToggleFlash, onToggleBeauty, onMusic;

  const HostControlPanel({
    super.key, required this.onEnd, required this.onSettings,
    required this.onInvite, required this.onFlipCamera,
    required this.onToggleFlash, required this.onToggleBeauty,
    required this.onMusic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LiveColors.surface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LiveColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 10, runSpacing: 10, alignment: WrapAlignment.center,
            children: [
              _ctrl(Icons.settings, 'إعدادات', LiveColors.text, onSettings),
              _ctrl(Icons.person_add, 'دعوة', LiveColors.accent, onInvite),
              _ctrl(Icons.cameraswitch, 'قلب الكاميرا', LiveColors.text, onFlipCamera),
              _ctrl(Icons.flash_on, 'الفلاش', LiveColors.gold, onToggleFlash),
              _ctrl(Icons.face_retouching_natural, 'تجميل', LiveColors.accent, onToggleBeauty),
              _ctrl(Icons.music_note, 'موسيقى', LiveColors.text, onMusic),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: LiveColors.accent, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: onEnd,
              icon: const Icon(Icons.call_end, size: 18),
              label: const Text('إنهاء البث'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ctrl(IconData icon, String label, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 64, padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 10),
                textAlign: TextAlign.center),
          ]),
        ),
      );
}
