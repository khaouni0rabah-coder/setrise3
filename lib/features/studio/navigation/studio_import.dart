/// بيانات وسائط تُمرَّر إلى محرر الاستوديو الاحترافي عند فتحه
/// (من شاشة التحرير البسيطة أو المعرض) لتُضاف كطبقة فيديو/صورة.
class StudioImport {
  final String path;
  final bool isVideo;
  final int durationUs; // بالميكروثانية
  final int width;
  final int height;

  const StudioImport({
    required this.path,
    required this.isVideo,
    this.durationUs = 5000000,
    this.width = 1080,
    this.height = 1920,
  });
}
