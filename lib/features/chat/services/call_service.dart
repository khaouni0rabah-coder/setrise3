/// Call transport is intentionally unavailable until an RTC provider is
/// configured. Never simulate a connected call or return false success.
class CallService {
  Future<void> startCall(String userId, bool isVideo) async {
    throw UnsupportedError(
      'المكالمات الصوتية والمرئية غير متصلة حالياً. يلزم إعداد مزود RTC وخادم الإشارات.',
    );
  }
}
