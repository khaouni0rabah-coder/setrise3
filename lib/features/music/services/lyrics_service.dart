/// Lyrics integration is intentionally fail-closed until a licensed lyrics
/// provider and its credentials are configured. Never return placeholder lyrics
/// that look like real song content.
class LyricsService {
  Future<String> fetchLyrics(String trackId) async {
    if (trackId.trim().isEmpty) {
      throw ArgumentError.value(trackId, 'trackId', 'يجب تحديد المسار.');
    }
    throw UnsupportedError(
      'خدمة كلمات الأغاني غير متصلة حالياً. يلزم ربط مزود كلمات مرخّص.',
    );
  }
}
