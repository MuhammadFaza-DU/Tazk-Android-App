import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/completion_checkbox.dart';

void main() {
  testWidgets('calls onComplete immediately without the 380ms delay', (
    tester,
  ) async {
    var called = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CompletionCheckbox(
            value: false,
            onComplete: () async {
              called++;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byType(CompletionCheckbox));
    // One frame + microtask flush. With the old 380ms delay, `called` is
    // still 0 here; with the fix it is 1.
    await tester.pump();

    expect(called, 1);

    // Flush the fire-and-forget animation timers so the test ends cleanly.
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('uncheck calls onUncomplete', (tester) async {
    var called = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CompletionCheckbox(
            value: true,
            onUncomplete: () async {
              called++;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byType(CompletionCheckbox));
    await tester.pump();

    expect(called, 1);
  });

  testWidgets('reduced motion completes instantly without a sprout', (
    tester,
  ) async {
    var called = 0;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: CompletionCheckbox(
              value: false,
              onComplete: () async {
                called++;
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(CompletionCheckbox));
    await tester.pump();

    expect(called, 1);
    expect(find.byKey(const Key('completion_sprout')), findsNothing);
  });

  testWidgets('a sprout grows once on complete', (
    tester,
  ) async {
    var called = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CompletionCheckbox(
            value: false,
            onComplete: () async {
              called++;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.byType(CompletionCheckbox));
    await tester.pump();

    expect(called, 1);
    expect(find.byKey(const Key('completion_sprout')), findsOneWidget);

    // It fades out by itself.
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('completion_sprout')), findsNothing);
  });
}