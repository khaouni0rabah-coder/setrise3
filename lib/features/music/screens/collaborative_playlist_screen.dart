import 'package:flutter/material.dart';

import 'music_feature_status_screen.dart';

class CollaborativePlaylistScreen extends StatelessWidget {
  const CollaborativePlaylistScreen({super.key});

  @override
  Widget build(BuildContext context) => const MusicFeatureStatusScreen(
        title: 'Collaborative Playlist',
        description: 'إنشاء القوائم المحلية متاح، أما التحرير المشترك بين عدة مستخدمين فيحتاج مزامنة وصلاحيات على الخادم.',
        icon: Icons.group_add,
        requirement: 'يتطلب حسابات مستخدمين وتخزيناً ومزامنة لحظية.',
      );
}
