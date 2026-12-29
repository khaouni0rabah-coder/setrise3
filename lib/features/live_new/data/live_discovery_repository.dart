import '../models/live_discovery_models.dart';

/// طبقة محلية صادقة. استبدلها بـ Backend حقيقي دون تغيير الشاشات.
class LiveDiscoveryRepository {
  static const _titles = [
    'hold me close don\'t let me…', 'خصني راجل ماشي رويجل',
    'انزّزع 🔥 ادخل 🔥 يلا', 'تبالل زمن مصالح', 'سهرة الليلة',
    'دردشة صافية', 'تحدي الأقوى', 'ألعاب مباشرة', 'صوتيات هادئة',
    'قريب منك الآن', 'افتراضي ممتع', 'استكشف المواهب',
  ];
  static const _hosts = ['Rabah', 'Amine', 'Sara', 'Youssef', 'Lina', 'Katalia'];

  List<LiveRoom> page(String category, int cursor, {int size = 8}) {
    final total = 24; // catalogue local borné
    final start = cursor.clamp(0, total);
    final end = (start + size).clamp(0, total);
    return [
      for (var i = start; i < end; i++)
        LiveRoom(
          id: '$category-$i',
          title: _titles[i % _titles.length],
          hostId: 'h${i % _hosts.length}',
          hostName: _hosts[i % _hosts.length],
          category: category,
          type: LiveRoomType.values[i % 3],
          viewers: 27 + ((i * 137) % 640),
          badge: i % 5 == 0 ? 'Hour Top3' : (i % 7 == 0 ? 'WEEK TOP 10' : null),
        ),
    ];
  }
  bool hasMore(String category, int cursor) => cursor < 24;
}
