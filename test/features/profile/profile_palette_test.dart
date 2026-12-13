import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/core/theme/app_colors.dart';
import 'package:setrise/features/profile/theme/app_colors.dart';
import 'package:setrise/features/settings/theme/app_colors.dart';

void main() {
  testWidgets('Profile and Settings palettes follow Aurora Dark', (tester) async {
    AuroraColorTokens? profile;
    AuroraColorTokens? settings;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Builder(
          builder: (context) {
            profile = ProfileColors.of(context);
            settings = SettingsColors.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(profile?.background, AuroraColors.dark.background);
    expect(settings?.surface, AuroraColors.dark.surface);
  });

  testWidgets('Profile and Settings palettes follow Aurora Light', (tester) async {
    AuroraColorTokens? profile;
    AuroraColorTokens? settings;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        home: Builder(
          builder: (context) {
            profile = ProfileColors.of(context);
            settings = SettingsColors.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(profile?.background, AuroraColors.light.background);
    expect(settings?.surface, AuroraColors.light.surface);
  });
}
