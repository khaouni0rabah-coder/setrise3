// lib/features/setrize/models/story_model.dart
//
// نموذج قصة setrize لشريط القصص (SetrizeStoriesBar في
// screens/widgets/stories_bar.dart).

import 'package:flutter/material.dart';
import 'package:creator_studio/core/theme/aurora.dart';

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
    this.borderColor = AuroraColors.dark.secondary,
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
      borderColor: AuroraColors.dark.like),
  StoryModel(id: 's2', username: '@أمين', borderColor: AuroraColors.dark.info),
  StoryModel(id: 's3', username: '@لينا', status: StoryStatus.seen),
  StoryModel(
      id: 's4', username: '@كريم', borderColor: AuroraColors.dark.success),
  StoryModel(
      id: 's5', username: '@نور', borderColor: AuroraColors.dark.warning),
];
