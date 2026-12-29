import 'package:flutter/material.dart';

enum LiveRoomType { video, audio, pk }

class LiveRoom {
  final String id, title, hostId, hostName, category;
  final LiveRoomType type;
  final int viewers;
  final String? badge;
  const LiveRoom({
    required this.id, required this.title, required this.hostId,
    required this.hostName, required this.category, required this.type,
    required this.viewers, this.badge,
  });
}

const kLiveCategories = <String>[
  'المميزات', 'استكشف', 'الألعاب', 'البث الافتراضي', 'قريب منك',
];

IconData roomTypeIcon(LiveRoomType t) => switch (t) {
  LiveRoomType.video => Icons.videocam,
  LiveRoomType.audio => Icons.graphic_eq,
  LiveRoomType.pk => Icons.bolt,
};
String roomTypeLabel(LiveRoomType t) => switch (t) {
  LiveRoomType.video => 'غرفة الفيديو',
  LiveRoomType.audio => 'الغرفة الصوتية',
  LiveRoomType.pk => 'غرفة PK',
};
