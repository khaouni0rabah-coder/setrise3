/// Chat sync requires an authenticated backend and conflict-resolution policy.
class SyncService {
  bool get isConfigured => false;

  Future<void> syncNow() async {
    throw UnsupportedError(
      'مزامنة المحادثات غير متصلة بخادم؛ لم تتم مزامنة أي بيانات.',
    );
  }
}
