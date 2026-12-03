// lib/features/setrize/models/story_model.dart
//
// نموذج قصة setrize لشريط القصص (SetrizeStoriesBar في
// screens/widgets/stories_bar.dart).

import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';

/// حالة القصة في الشريط.
enum StoryStatus { own, unseen, seen }

/// قصة مستخدم: صورة/رأس حية تظهر في شريط القصص الأفقي.
class StoryModel {
  final String id;
  final String username;
  final String? avatar; // رابط الصورة (أو حرف أول عند فشل التحميل)
  final Color borderColor; // لون حلقة القصة
  final bool isLive; // شارة LIVE
  final StoryStatus status;

  const StoryModel({
    required this.id,
    required this.username,
    this.avatar,
    this.borderColor = const Color(0xFF4CC9F0),
    this.isLive = false,
    this.status = StoryStatus.unseen,
  });
}

/// بيانات تجريبية لشريط القصص.
const List<StoryModel> mockStories = [
  StoryModel(id: 's0', username: '@أنا', status: StoryStatus.own),
  StoryModel(
      id: 's1',
      username: '@سارة',
      isLive: true,
      borderColor: Color(0xFFFF4D6D)),
  StoryModel(id: 's2', username: '@أمين', borderColor: Color(0xFF4CC9F0)),
  StoryModel(id: 's3', username: '@لينا', status: StoryStatus.seen),
  StoryModel(id: 's4', username: '@كريم', borderColor: Color(0xFF2ECC71)),
  StoryModel(id: 's5', username: '@نور', borderColor: Color(0xFFF4B400)),
];
