/// Upload is unavailable until an authenticated media-storage endpoint is
/// configured. This service never fabricates a public URL or progress value.
class UploadService {
  Stream<double> get uploadProgress => const Stream<double>.empty();

  Future<String?> uploadMedia(String filePath) async {
    if (filePath.trim().isEmpty) {
      throw ArgumentError.value(filePath, 'filePath', 'مسار الوسائط مطلوب.');
    }
    throw UnsupportedError(
      'رفع الوسائط غير متصل بخادم تخزين. لم يتم رفع الملف أو إنشاء رابط وهمي.',
    );
  }
}
