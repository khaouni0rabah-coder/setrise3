import '../models/draft_model.dart';

/// Scheduled publishing is not configured yet.
/// This service deliberately refuses to report a schedule that cannot be
/// persisted, triggered in the background, and published by a connected API.
class ScheduleService {
  bool get isConfigured => false;

  Future<void> schedulePost(DraftModel draft, DateTime scheduledTime) async {
    if (draft.id.trim().isEmpty) {
      throw ArgumentError('معرّف المسودة مطلوب.');
    }
    if (!scheduledTime.isAfter(DateTime.now())) {
      throw ArgumentError.value(scheduledTime, 'scheduledTime', 'موعد النشر يجب أن يكون مستقبلياً.');
    }
    throw UnsupportedError(
      'جدولة النشر غير متصلة بخدمة خلفية أو مجدول محلي. لم يتم إنشاء موعد نشر.',
    );
  }

  List<Map<String, dynamic>> get pendingScheduledPosts => const [];

  Future<void> cancelScheduled(String draftId) async {
    if (draftId.trim().isEmpty) {
      throw ArgumentError.value(draftId, 'draftId', 'معرّف المسودة مطلوب.');
    }
    throw UnsupportedError('لا توجد خدمة جدولة متصلة لإلغاء الموعد.');
  }
}
