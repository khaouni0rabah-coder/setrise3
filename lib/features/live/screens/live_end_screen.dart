import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LiveEndScreen extends StatelessWidget {
  final int viewers, gifts, durationMinutes;
  const LiveEndScreen(
      {super.key,
      required this.viewers,
      required this.gifts,
      required this.durationMinutes});

  Widget _stat(IconData icon, String label, String value) => Expanded(
        child: Column(children: [
          Icon(icon, color: LiveColors.text2),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: LiveColors.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: LiveColors.text2)),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: LiveColors.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Spacer(),
              const Text('انتهى البث',
                  style: TextStyle(
                      color: LiveColors.text,
                      fontSize: 26,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 32),
              Row(children: [
                _stat(Icons.people_outline, 'المشاهدون', '$viewers'),
                _stat(Icons.card_giftcard, 'الهدايا', '$gifts'),
                _stat(Icons.timer_outlined, 'الدقائق', '$durationMinutes'),
              ]),
              const SizedBox(height: 16),
              const Text('معاينة محلية، لا توجد إحصائيات حقيقية',
                  style: TextStyle(color: LiveColors.text2, fontSize: 11)),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(48)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('عودة'),
                ),
              ),
            ]),
          ),
        ),
      );
}
