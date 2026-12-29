import '../models/live_models.dart';
import 'package:flutter/material.dart';

/// عقد الخدمة الحقيقي. طبقة محلية صادقة أدناه؛ استبدلها بمزود RTC/Backend
/// دون تغيير الشاشات. لا أدّعي أن هذه بث شبكي حقيقي.
abstract class LiveRepository {
  List<Gift> gifts();
  List<LiveUser> suggestedOpponents();
  List<LiveUser> seedViewers();
  int initialWallet();
}

class LocalLiveRepository implements LiveRepository {
  @override
  List<Gift> gifts() => const [
        Gift('rose', 'وردة', Icons.local_florist, 10, 1),
        Gift('heart', 'قلب', Icons.favorite, 50, 1),
        Gift('star', 'نجمة', Icons.star, 120, 2),
        Gift('crown', 'تاج', Icons.workspace_premium, 500, 3),
        Gift('rocket', 'صاروخ', Icons.rocket_launch, 1000, 4),
        Gift('castle', 'قلعة', Icons.castle, 3000, 5),
      ];
  @override
  List<LiveUser> suggestedOpponents() => const [
        LiveUser('o1', 'فوفو دلوعة', 20), LiveUser('o2', 'Katalia', 200),
        LiveUser('o3', 'Abdo Abso', 120), LiveUser('o4', 'laila rose', 320),
      ];
  @override
  List<LiveUser> seedViewers() => const [
        LiveUser('v1', 'أحمد', 30), LiveUser('v2', 'سارة', 280),
        LiveUser('v3', 'يوسف', 150), LiveUser('v4', 'ليلى', 90),
      ];
  @override
  int initialWallet() => 5000; // رصيد محلي للعرض، ليس مالاً حقيقياً
}
