/// Push notifications require a configured push provider and device tokens.
class NotificationService {
  Future<void> sendPush(String userId, String title, String body) async {
    throw UnsupportedError(
      'الإشعارات الفورية غير مهيأة. يلزم ربط Firebase/APNs وتسجيل رمز الجهاز.',
    );
  }
}
