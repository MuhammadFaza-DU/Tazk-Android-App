import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_shell.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/onboarding/onboarding_screen.dart';

import '../../support/app_harness.dart';

void main() {
  testWidgets('blank name stays visible and labelled above the keyboard', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      const OnboardingScreen(),
      size: const Size(320, 640),
      textScale: 2,
      reduceMotion: true,
    );
    final field = find.byType(TextFormField);
    expect(field.hitTestable(), findsOneWidget);
    await app.tap(find.text('Mulai'));
    expect(find.text('Nama tidak boleh kosong').hitTestable(), findsOneWidget);
    await tester.enterText(field, '   ');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await app.settle();
    await app.tap(find.text('Mulai'));
    final error = find.text('Nama tidak boleh kosong');
    expect(error.hitTestable(), findsOneWidget);
    expect(
      tester.getBottomLeft(error).dy,
      lessThan(tester.getTopLeft(find.text('Mulai')).dy),
    );
    expect(tester.getSemantics(field).label, contains('Nama Kamu'));
    await tester.enterText(field, 'Rani');
    await app.settle();
    expect(error, findsNothing);
    tester.view.resetViewInsets();
    await app.settle();
    expect(field.hitTestable(), findsOneWidget);
    await app.close();
  });

  testWidgets(
    'early language, theme preview and all three steps without motion',
    (tester) async {
      final app = await AppHarness.pump(
        tester,
        const OnboardingScreen(),
        size: const Size(320, 640),
        textScale: 2,
        reduceMotion: true,
      );
      expect(find.text('1 dari 3'), findsOneWidget);
      await app.tap(find.text('English'));
      expect(
        (await app.db.select(app.db.appSettings).getSingle()).language,
        AppLanguage.english,
      );
      await tester.enterText(find.byType(TextFormField), 'Rani');
      await app.tap(find.text('Mulai'));
      expect(find.text('2 dari 3'), findsOneWidget);
      expect(find.byKey(const Key('theme_preview_light')), findsOneWidget);
      await app.tap(find.byKey(const Key('theme_preview_dark')));
      expect(
        (await app.db.select(app.db.appSettings).getSingle()).themeMode,
        AppThemeMode.dark,
      );
      await app.tap(find.text('Lanjut'));
      expect(find.text('3 dari 3'), findsOneWidget);
      await app.tap(find.text('English'));
      await app.tap(find.text('Selesai'));
      expect(find.byType(AppShell), findsOneWidget);
      await app.close();
    },
  );
}
