/// Media upload is unavailable until an authenticated storage endpoint is configured.
/// Never return a fabricated URL: callers must treat this as an explicit failure.
class MediaService {
  bool get isConfigured => false;

  Future<String> uploadMedia(String path) async {
    if (path.trim().isEmpty) {
      throw ArgumentError.value(path, 'path', 'مسار الملف مطلوب.');
    }
    throw UnsupportedError(
      'رفع ملفات المحادثة غير متصل بخدمة تخزين؛ لم يتم رفع الملف.',
    );
  }
}
