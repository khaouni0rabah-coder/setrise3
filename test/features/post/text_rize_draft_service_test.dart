import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:setrise/features/post/models/draft_model.dart';
import 'package:setrise/features/post/services/draft_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('text-only Rize draft is saved and loaded locally', () async {
    final service = DraftService.instance;
    final draft = DraftModel(
      id: 'text-rize-1',
      caption: 'A local draft',
      hashtags: '#setrise',
      savedAt: DateTime(2026, 12, 13),
      filterSettings: const <String, dynamic>{'privacy': 'Private'},
    );

    await service.saveDraft(draft);
    final loaded = await service.loadDrafts();

    expect(loaded, hasLength(1));
    expect(loaded.single.id, 'text-rize-1');
    expect(loaded.single.caption, 'A local draft');
    expect(loaded.single.hashtags, '#setrise');
    expect(loaded.single.filterSettings?['privacy'], 'Private');
  });
}
