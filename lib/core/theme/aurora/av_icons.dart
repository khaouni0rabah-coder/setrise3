// Aurora v4 §4 — one outline family, filled on active, no size shift.
import 'package:flutter/material.dart';

class AvIcons {
  AvIcons._();
  static const double size = 24, nav = 26, small = 18, row = 22, chevron = 12;

  static const Map<String, List<IconData>> pairs = {
    'discover': [Icons.style_outlined, Icons.style],
    'likes': [Icons.favorite_border, Icons.favorite],
    'live': [Icons.videocam_outlined, Icons.videocam],
    'chat': [Icons.chat_bubble_outline, Icons.chat_bubble],
    'profile': [Icons.person_outline, Icons.person],
    'save': [Icons.bookmark_border, Icons.bookmark],
    'share': [Icons.ios_share, Icons.ios_share],
  };

  static IconData of(String key, bool active) =>
      pairs[key]![active ? 1 : 0];
}
