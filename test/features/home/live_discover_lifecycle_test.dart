import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/live/screens/live_discover_screen.dart';

void main() {
  testWidgets('disposing discovery before recommendations return is safe',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LiveDiscoverScreen()));
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
  });
}
