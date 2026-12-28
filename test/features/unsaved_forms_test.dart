import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_button.dart';
import 'package:tazk/core/widgets/leave_guard.dart';
import 'package:tazk/features/money/money_entry_screen.dart';
import 'package:tazk/features/onboarding/onboarding_screen.dart';
import 'package:tazk/features/profile/profile_screen.dart';
import 'package:tazk/features/settings/categories_screen.dart';

import '../support/app_harness.dart';

/// What happens to something typed but not saved yet.
void main() {
  Future<void> back(AppHarness app) async {
    await app.tester.binding.handlePopRoute();
    await app.settle();
  }

  testWidgets('a money entry asks before its note is thrown away', (
    tester,
  ) async {
    final app = await AppHarness.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const MoneyEntryScreen()),
          ),
          child: const Text('buka'),
        ),
      ),
    );
    await app.tap(find.text('buka'));
    await tester.enterText(find.byKey(moneyNoteFieldKey), 'bakso');
    await tester.pump();
    await back(app);
    expect(find.byKey(leaveGuardKeepKey), findsOneWidget);
    await app.tap(find.byKey(leaveGuardKeepKey));
    expect(find.text('bakso'), findsOneWidget);
    await back(app);
    await app.tap(find.byKey(leaveGuardDiscardKey));
    expect(find.byType(MoneyEntryScreen), findsNothing);
    await app.close();
  });

  testWidgets('an untouched money entry closes without asking', (tester) async {
    final app = await AppHarness.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const MoneyEntryScreen()),
          ),
          child: const Text('buka'),
        ),
      ),
    );
    await app.tap(find.text('buka'));
    await back(app);
    expect(find.byKey(leaveGuardKeepKey), findsNothing);
    expect(find.byType(MoneyEntryScreen), findsNothing);
    await app.close();
  });

  testWidgets('a category being named asks before it closes', (tester) async {
    final app = await AppHarness.pump(tester, const CategoriesScreen());
    await app.tap(find.byKey(categoriesAddButtonKey));
    await tester.enterText(find.byKey(categoryNameFieldKey), 'Kuliah');
    await tester.pump();
    await back(app);
    expect(find.byKey(leaveGuardDiscardKey), findsOneWidget);
    await app.tap(find.byKey(leaveGuardDiscardKey));
    expect(find.byKey(categoryEditorSheetKey), findsNothing);
    await app.close();
  });

  testWidgets('back in the introduction returns one step', (tester) async {
    final app = await AppHarness.pump(tester, const OnboardingScreen());
    await tester.enterText(find.byType(TextFormField), 'Faza');
    await tester.pump();
    await app.tap(find.byType(AppButton));
    expect(find.text('Faza'), findsNothing);
    await back(app);
    expect(find.text('Faza'), findsOneWidget);
    await app.close();
  });

  testWidgets('a name of only spaces cannot be saved', (tester) async {
    final app = await AppHarness.pump(tester, const ProfileScreen());
    await app.tap(find.byIcon(Icons.edit_rounded));
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await app.settle();
    expect(find.text('Simpan'), findsOneWidget, reason: 'the dialog stays');
    await app.close();
  });
}
