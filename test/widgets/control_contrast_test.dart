import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_text_field.dart';
import 'package:tazk/core/widgets/animated_xp_progress.dart';
import 'package:tazk/features/home/home_screen.dart';
import 'package:tazk/features/profile/profile_screen.dart';

import '../support/app_harness.dart';

double contrast(Color a, Color b) {
  final levels = [a.computeLuminance(), b.computeLuminance()]..sort();
  return (levels.last + .05) / (levels.first + .05);
}

void main() {
  for (final theme in [AppTheme.light, AppTheme.dark]) {
    for (final screen in [const HomeScreen(), const ProfileScreen()]) {
      testWidgets('XP contrast on ${screen.runtimeType} ${theme.brightness}', (
        tester,
      ) async {
        final h = await AppHarness.pump(
          tester,
          screen,
          dark: theme.brightness == Brightness.dark,
        );
        final bar = tester.widget<LinearProgressIndicator>(
          find.descendant(
            of: find.byType(AnimatedXpProgress),
            matching: find.byType(LinearProgressIndicator),
          ),
        );
        final ratio = contrast(bar.valueColor!.value!, bar.backgroundColor!);
        await h.close();
        expect(ratio, greaterThanOrEqualTo(3));
      });
    }
    testWidgets('input boundary stays visible on ${theme.brightness}', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: AppTextField(labelText: 'Title')),
        ),
      );
      final field = tester
          .widget<TextField>(find.byType(TextField))
          .decoration!;
      for (final border in [field.enabledBorder!, field.focusedBorder!]) {
        expect(
          contrast(border.borderSide.color, field.fillColor!),
          greaterThanOrEqualTo(3),
        );
      }
    });
  }
}
