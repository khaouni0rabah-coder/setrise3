import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/date/core/date_models.dart';
import 'package:setrise/features/date/core/date_store.dart';
import 'package:setrise/features/date/v2/sheets.dart';

void main() {
  testWidgets('filter changes preserve previously selected preferences', (tester) async {
    final store = DateStore.I;
    final originalPrefs = store.prefs;
    store.setPrefs(const DatePrefs());

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: DateFiltersSheet(store: store)),
    ));

    await tester.tap(find.text('نساء'));
    await tester.pumpAndSettle();
    expect(store.prefs.seek, DateSeek.women);

    final verifiedOnly = find.text('الموثّقون فقط');
    await tester.ensureVisible(verifiedOnly);
    await tester.tap(verifiedOnly);
    await tester.pumpAndSettle();

    expect(store.prefs.seek, DateSeek.women);
    expect(store.prefs.verifiedOnly, isTrue);

    store.setPrefs(originalPrefs);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
