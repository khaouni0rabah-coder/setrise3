import 'package:flutter/material.dart';

import 'music_feature_status_screen.dart';

class AiDjScreen extends StatelessWidget {
  const AiDjScreen({super.key});

  @override
  Widget build(BuildContext context) => const MusicFeatureStatusScreen(
        title: 'AI DJ',
        description: 'تجربة منسّق موسيقى شخصي تحتاج إلى خدمة توصية ذكية متصلة. الكتالوج المحلي الحالي لا يشغّل جلسات DJ تلقائية.',
        icon: Icons.auto_awesome,
        requirement: 'يتطلب خدمة AI وتوصيات ومصادر صوت مرخّصة.',
      );
}
