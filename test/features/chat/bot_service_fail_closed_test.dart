import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/chat/services/bot_service.dart';

void main() {
  test('bot chat never returns a fabricated assistant response', () async {
    final service = BotService();
    expect(service.isConfigured, isFalse);
    expect(service.isPreviewData, isTrue);
    await expectLater(
      service.getReply('/help'),
      throwsA(isA<UnsupportedError>()),
    );
  });
}
