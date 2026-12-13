import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/live/controllers/giveaway_controller.dart';
import 'package:setrise/features/live/services/replay_service.dart';

void main() {
  test('giveaway controller refuses to select a winner from fixture data', () {
    final controller = GiveawayController();
    expect(controller.isPreviewData, isTrue);
    expect(
      () => controller.pickWinner('preview-giveaway'),
      throwsUnsupportedError,
    );
    controller.dispose();
  });

  test('replay service never reports an empty no-op replay as saved', () async {
    final service = ReplayService();
    expect(service.isConfigured, isFalse);
    await expectLater(
      service.saveReplay('preview-room'),
      throwsA(isA<UnsupportedError>()),
    );
    await expectLater(
      service.getReplayWithChat('preview-room'),
      throwsA(isA<UnsupportedError>()),
    );
  });
}
