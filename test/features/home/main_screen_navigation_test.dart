import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/home/screens/main_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
  });

  testWidgets('Chat and Profile bottom tabs navigate to their screens',
      (tester) async {
    final semantics = tester.ensureSemantics();
    addTearDown(semantics.dispose);
    await tester.binding.setSurfaceSize(const Size(390, 844));

    await tester.pumpWidget(const MaterialApp(home: MainScreen()));
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.bySemanticsLabel('Chat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Chats'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Profile'), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });
}
