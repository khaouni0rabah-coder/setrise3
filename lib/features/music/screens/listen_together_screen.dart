import 'package:flutter/material.dart';

import 'music_feature_status_screen.dart';

class ListenTogetherScreen extends StatelessWidget {
  const ListenTogetherScreen({super.key});

  @override
  Widget build(BuildContext context) => const MusicFeatureStatusScreen(
        title: 'Listen Together',
        description: 'المزامنة مع الأصدقاء غير متاحة بعد. لن ننشئ جلسة وهمية أو نعرض أن أصدقاءك انضموا دون اتصال حقيقي.',
        icon: Icons.headphones,
        requirement: 'يتطلب مزامنة وقت التشغيل وخدمة جلسات وحضور مباشر.',
      );
}
