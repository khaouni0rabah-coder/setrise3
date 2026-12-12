import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/core/theme/aurora.dart';
import 'package:setrise/features/news/theme/app_colors.dart';

void main() {
  testWidgets('Rize palette follows Aurora dark brightness', (tester) async {
    late NewsAuroraPalette palette;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Builder(
          builder: (context) {
            palette = NewsAuroraPalette.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(palette.background, AuroraColors.dark.background);
    expect(palette.textPrimary, AuroraColors.dark.textPrimary);
    expect(palette.accent, AuroraColors.dark.secondary);
  });

  testWidgets('Rize palette follows Aurora light brightness', (tester) async {
    late NewsAuroraPalette palette;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        home: Builder(
          builder: (context) {
            palette = NewsAuroraPalette.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(palette.background, AuroraColors.light.background);
    expect(palette.textPrimary, AuroraColors.light.textPrimary);
    expect(palette.accent, AuroraColors.light.secondary);
  });
}
