import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/chat/controllers/sync_controller.dart';
import 'package:setrise/features/chat/services/media_service.dart';
import 'package:setrise/features/chat/services/sync_service.dart';
import 'package:setrise/features/chat/services/voice_to_text_service.dart';

void main() {
  test('media upload never returns a fabricated URL', () async {
    final service = MediaService();
    expect(service.isConfigured, isFalse);
    await expectLater(
      service.uploadMedia('/tmp/voice-note.m4a'),
      throwsA(isA<UnsupportedError>()),
    );
  });

  test('speech transcription never returns a fabricated transcript', () async {
    final service = VoiceToTextService();
    expect(service.isConfigured, isFalse);
    await expectLater(service.transcribe(), throwsA(isA<UnsupportedError>()));
  });

  test('sync controller reports unavailable and always clears loading state', () async {
    final controller = SyncController();
    expect(controller.isConfigured, isFalse);
    expect(await controller.sync(), isFalse);
    expect(controller.syncing, isFalse);
    expect(controller.error, isNotNull);
    controller.dispose();
  });

  test('sync service refuses a no-op success', () async {
    await expectLater(SyncService().syncNow(), throwsA(isA<UnsupportedError>()));
  });
}
