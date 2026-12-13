/// Speech recognition is unavailable until a device speech engine or remote
/// transcription provider is integrated.
class VoiceToTextService {
  bool get isConfigured => false;

  Future<String> transcribe() async {
    throw UnsupportedError(
      'تحويل الصوت إلى نص غير متاح حالياً؛ لم يتم إنشاء نص تجريبي.',
    );
  }
}
