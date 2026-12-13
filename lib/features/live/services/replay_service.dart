/// Replay operations require persisted stream media and chat storage.
/// They fail closed until a real replay backend is configured.
class ReplayService {
  bool get isConfigured => false;

  Future<void> saveReplay(String roomId) async {
    throw UnsupportedError('حفظ إعادة البث غير متاح؛ خدمة التسجيل السحابي غير متصلة.');
  }

  Future<Map<String, dynamic>> getReplayWithChat(String roomId) async {
    throw UnsupportedError('إعادة البث غير متاحة؛ لا يوجد ملف فيديو أو سجل محادثة محفوظ.');
  }
}
