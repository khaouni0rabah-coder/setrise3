import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/news/screens/explore_screen.dart';

void main() {
  testWidgets('Explore filters categories when a category card is selected',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExploreScreen()),
    );

    expect(find.text('تقنية'), findsOneWidget);
    expect(find.text('رياضة'), findsOneWidget);

    await tester.tap(find.text('تقنية'));
    await tester.pumpAndSettle();

    expect(find.text('Selected · tap to clear'), findsOneWidget);
    expect(find.text('رياضة'), findsNothing);
  });

  testWidgets('Explore search filters the local category catalogue',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExploreScreen()),
    );

    await tester.enterText(find.byType(TextField), 'Music');
    await tester.pumpAndSettle();

    expect(find.text('موسيقى'), findsOneWidget);
    expect(find.text('رياضة'), findsNothing);
  });
}
