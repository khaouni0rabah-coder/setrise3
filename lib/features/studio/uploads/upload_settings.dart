library;

/// إعدادات رفع المشروع بعد التصدير.
///
/// أسماء الحقول تطابق ما يقرأه upload_pipeline.dart
/// (endpoint / headers / fields / fileFieldName / method /
/// maxRetries / allowCellular).
class UploadSettings {
  final String endpoint;
  final String method;
  final Map<String, String> headers;
  final Map<String, String>? fields;
  final String? fileFieldName;
  final int maxRetries;
  final bool allowCellular;

  const UploadSettings({
    this.endpoint = 'https://setrise.app/api/upload',
    this.method = 'POST',
    this.headers = const {},
    this.fields,
    this.fileFieldName,
    this.maxRetries = 3,
    this.allowCellular = true,
  });

  /// Aliases بأسماء بديلة.
  String get endpointUrl => endpoint;
  String get httpMethod => method;
  int get retries => maxRetries;
}
