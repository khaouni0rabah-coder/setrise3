/// Fail-closed placeholder. Returning the original text from a method named
/// encrypt() is unsafe because callers may believe the data is protected.
/// Replace this class with audited authenticated encryption before use.
class EncryptionService {
  String encrypt(String text) {
    throw UnsupportedError(
      'التشفير الحقيقي غير مهيأ. تم إيقاف العملية بدلاً من حفظ النص مكشوفاً.',
    );
  }

  String decrypt(String text) {
    throw UnsupportedError(
      'فك التشفير غير متاح قبل إعداد نظام تشفير موثق ومفاتيح آمنة.',
    );
  }
}
