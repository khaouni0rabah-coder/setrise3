import '../models/qna_model.dart';
import '../data/mock_qna.dart';

/// Read-only preview data until seller Q&A is backed by a server.
class QnaService {
  bool get isPreviewData => true;

  Future<List<QnaModel>> fetchQna(String productId) async =>
      mockQna.where((q) => q.productId == productId || q.productId == 'general').toList();

  Future<List<QnaModel>> fetchGeneralQna() async =>
      mockQna.where((q) => q.productId == 'general').toList();

  Future<void> submitQuestion({
    required String productId,
    required String question,
    String? askerName,
  }) async {
    if (productId.trim().isEmpty || question.trim().isEmpty) {
      throw ArgumentError('يجب تحديد المنتج وكتابة السؤال.');
    }
    throw UnsupportedError(
      'إرسال الأسئلة غير متصل بالخادم. لم يتم نشر السؤال أو إنشاء إجابة تجريبية.',
    );
  }
}
