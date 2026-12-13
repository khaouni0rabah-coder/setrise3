/// Cloud backup is unavailable until an authenticated storage provider is
/// configured. Local chat persistence is handled by ChatService separately.
class CloudService {
  Future<void> backup() async {
    throw UnsupportedError(
      'النسخ السحابي غير مفعّل. لا توجد خدمة تخزين سحابي مرتبطة بالحساب.',
    );
  }

  Future<void> restore() async {
    throw UnsupportedError(
      'الاستعادة السحابية غير مفعّلة لعدم وجود نسخة مرتبطة بخدمة تخزين.',
    );
  }
}
