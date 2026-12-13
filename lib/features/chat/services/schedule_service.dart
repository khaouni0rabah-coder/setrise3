/// Scheduled chat messages require a persistent queue, app background worker,
/// and a connected chat delivery API. None is configured in this project yet.
class ScheduleService {
  bool get isConfigured => false;

  void schedule(String conversationId, DateTime at, String text) {
    if (conversationId.trim().isEmpty || text.trim().isEmpty) {
      throw ArgumentError('المحادثة ونص الرسالة مطلوبان.');
    }
    if (!at.isAfter(DateTime.now())) {
      throw ArgumentError.value(at, 'at', 'موعد الإرسال يجب أن يكون مستقبلياً.');
    }
    throw UnsupportedError(
      'جدولة الرسائل غير متصلة بخدمة تسليم ومجدول خلفي. لم يتم حفظ أو إرسال الرسالة.',
    );
  }

  List<Map<String, dynamic>> get pending => const [];
}
