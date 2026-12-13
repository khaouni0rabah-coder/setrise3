import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/date/live/live_date_screen.dart';
import 'package:setrise/core/theme/aurora/av_theme.dart';

void main() {
  testWidgets('live dating labels the local preview and unavailable media honestly',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AvTheme.dark(),
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: const LiveDateScreen(),
      ),
    ));

    expect(find.text('معاينة محلية'), findsOneWidget);
    expect(find.textContaining('لا يوجد اتصال فيديو أو صوت'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('cancelling an embedded search never opens a stale preview result',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AvTheme.dark(),
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: const LiveDateScreen(embedded: true),
      ),
    ));

    await tester.tap(find.text('ابدأ المعاينة'));
    await tester.pump();
    expect(find.textContaining('نبحث ضمن ملفات تجريبية'), findsOneWidget);

    await tester.tap(find.text('إلغاء'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('معاينة محلية'), findsOneWidget);
    expect(find.text('تحميل ملف تجريبي…'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
