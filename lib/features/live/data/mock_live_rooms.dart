import '../models/live_room_model.dart';

/// بيانات تجريبية لغرف البث المباشر (تستخدمها خدمات التوصية والخريطة وصفحة البث).
final List<LiveRoomModel> mockLiveRooms = [
  LiveRoomModel(id: 'lr1', hostId: 'u1', hostName: 'Ahmed K.', hostAvatar: '🎧',
    title: 'سهرة موسيقية مباشرة 🎵', category: 'موسيقى', viewerCount: 1240,
    tags: ['موسيقى', 'غناء'], isLive: true, thumbnailEmoji: '🎵',
    lat: 36.7538, lng: 3.0588),
  LiveRoomModel(id: 'lr2', hostId: 'u2', hostName: 'Sara M.', hostAvatar: '🎮',
    title: 'لعب مباشر مع الجمهور 🎮', category: 'ألعاب', viewerCount: 890,
    tags: ['ألعاب', 'تفاعل'], isLive: true, thumbnailEmoji: '🎮',
    lat: 36.7700, lng: 3.0600),
  LiveRoomModel(id: 'lr3', hostId: 'u3', hostName: 'Omar T.', hostAvatar: '🎨',
    title: 'رسم مباشر وتحديات فنية 🎨', category: 'فن', viewerCount: 430,
    tags: ['فن', 'رسم'], isLive: true, thumbnailEmoji: '🎨',
    lat: 36.7600, lng: 3.0400),
  LiveRoomModel(id: 'lr4', hostId: 'u4', hostName: 'Lina R.', hostAvatar: '💬',
    title: 'حوار مفتوح مع المتابعين', category: 'حوار', viewerCount: 210,
    tags: ['حوار'], isLive: false, thumbnailEmoji: '💬'),
  LiveRoomModel(id: 'lr5', hostId: 'u5', hostName: 'نور', hostAvatar: '🍳',
    title: 'طبخ مباشر: وصفات سريعة 🍳', category: 'طبخ', viewerCount: 660,
    tags: ['طبخ'], isLive: true, thumbnailEmoji: '🍳',
    lat: 36.7800, lng: 3.0700),
];
