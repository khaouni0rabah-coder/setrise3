import 'package:flutter/material.dart';
import 'creator_style.dart';

enum CreatorTier {
  normal('عادي', Colors.white54, 0, 'إطار بسيط'),
  subscriber('مشترك', Color(0xFF4CC9F0), 0, 'شارة ولون بالدردشة'),
  rising('صانع صاعد', Color(0xFFB388FF), 10000, 'بث خاص وتذاكر'),
  star('نجم', Color(0xFFFFC857), 100000, 'إطار ذهبي ودخول مميز');

  const CreatorTier(this.label, this.color, this.minViews, this.perk);
  final String label, perk;
  final Color color;
  final int minViews;

  static CreatorTier of({required int views, bool subscribed = false}) {
    if (views >= star.minViews) return star;
    if (views >= rising.minViews) return rising;
    return subscribed ? subscriber : normal;
  }
}

class CreatorStats {
  final int views, likes, shares;
  final bool subscribed;
  const CreatorStats(
      {this.views = 0,
      this.likes = 0,
      this.shares = 0,
      this.subscribed = false});

  CreatorTier get tier =>
      CreatorTier.of(views: views, subscribed: subscribed);

  /// أرقام تجريبية، تجي من السيرفر لاحقاً.
  static const _demo = {
    'u1': CreatorStats(views: 250000, likes: 41000, shares: 3200),
    'u2': CreatorStats(views: 18000, likes: 2400, shares: 150),
    'u3': CreatorStats(views: 900, likes: 80, shares: 5, subscribed: true),
  };
  static CreatorStats of(String id) => _demo[id] ?? const CreatorStats();
}

class TierAvatar extends StatelessWidget {
  final String userId, avatar;
  const TierAvatar({super.key, required this.userId, required this.avatar});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: CreatorStyle.saved,
        builder: (_, __, ___) {
          final s = CreatorStyle.of(userId);
          return Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: s.color, width: s.width),
              boxShadow: [
                if (s.glow) BoxShadow(color: s.color, blurRadius: 12),
              ],
            ),
            child: CircleAvatar(radius: 18, child: Text(avatar)),
          );
        },
      );
}

class CreatorCard extends StatelessWidget {
  final String userId, name;
  const CreatorCard({super.key, required this.userId, required this.name});

  Widget _stat(String label, int n) => Column(children: [
        Text(n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}K' : '$n',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900)),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ]);

  @override
  Widget build(BuildContext context) {
    final s = CreatorStats.of(userId);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(name,
            style: const TextStyle(color: Colors.white, fontSize: 18)),
        Chip(
          avatar: Icon(Icons.verified, color: s.tier.color, size: 18),
          label: Text(s.tier.label),
        ),
        Text(s.tier.perk, style: TextStyle(color: s.tier.color)),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _stat('مشاهدة', s.views),
          _stat('إعجاب', s.likes),
          _stat('مشاركة', s.shares),
        ]),
      ]),
    );
  }
}
