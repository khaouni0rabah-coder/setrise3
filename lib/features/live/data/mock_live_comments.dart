import '../models/live_comment_model.dart';

/// تعليقات تجريبية لغرفة البث.
final List<LiveCommentModel> mockLiveComments = [
  LiveCommentModel(id: 'c1', userId: 'v1', userName: 'ياسمين', text: 'بث رائع! 👏', sentAt: DateTime(2026, 12, 2, 20, 1)),
  LiveCommentModel(id: 'c2', userId: 'v2', userName: 'رامي', text: 'أول واحد 🎉', sentAt: DateTime(2026, 12, 2, 20, 2)),
  LiveCommentModel(id: 'c3', userId: 'v3', userName: 'هدى', text: 'من الجزائر 🇩🇿', sentAt: DateTime(2026, 12, 2, 20, 3)),
  LiveCommentModel(id: 'c4', userId: 'v4', userName: 'طارق', text: 'صوت واضح ما شاء الله', sentAt: DateTime(2026, 12, 2, 20, 4)),
];
