import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/core/theme/app_colors.dart';
import 'package:tazk/core/theme/app_motion.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_button.dart';
import 'package:tazk/core/widgets/app_icon_button.dart';

/// How far [finder] is pressed in right now. 1 is not at all.
double _scaleOf(WidgetTester tester, Finder finder) => tester
    .widget<Transform>(
      find.descendant(of: finder, matching: find.byType(Transform)).first,
    )
    .transform
    .storage[0];

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool reduceMotion = false,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: Center(child: child)),
      ),
    ),
  );

  Future<TestGesture> hold(WidgetTester tester, Finder finder) async {
    final gesture = await tester.startGesture(tester.getCenter(finder));
    await tester.pump();
    await tester.pump(AppMotion.pressDown * 1.1);
    return gesture;
  }

  Future<void> release(WidgetTester tester, TestGesture gesture) async {
    await gesture.up();
    await tester.pump();
    await tester.pump(AppMotion.pressUp * 1.1);
  }

  testWidgets('a button and an icon button both give way', (tester) async {
    var taps = 0;
    await pump(
      tester,
      Column(
        children: [
          AppButton.primary(label: 'OK', onPressed: () => taps++),
          AppIconButton(icon: const Icon(Icons.add), onPressed: () => taps++),
        ],
      ),
    );
    for (final finder in [find.byType(AppButton), find.byType(AppIconButton)]) {
      expect(_scaleOf(tester, finder), 1);
      final gesture = await hold(tester, finder);
      expect(_scaleOf(tester, finder), inInclusiveRange(.92, .97));
      await release(tester, gesture);
      expect(_scaleOf(tester, finder), 1);
    }
    expect(taps, 2);
  });

  testWidgets('a quick tap still goes all the way down first', (tester) async {
    await pump(tester, AppButton.primary(label: 'OK', onPressed: () {}));
    final button = find.byType(AppButton);
    await tester.tap(button);
    await tester.pump();
    var deepest = 1.0;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      final scale = _scaleOf(tester, button);
      if (scale < deepest) deepest = scale;
    }
    expect(deepest, lessThan(.975));
    expect(_scaleOf(tester, button), 1);
  });

  testWidgets('a scroll that starts on it lets go again', (tester) async {
    await pump(tester, AppButton.primary(label: 'OK', onPressed: () {}));
    final button = find.byType(AppButton);
    final gesture = await hold(tester, button);
    await gesture.moveBy(const Offset(0, 30));
    await tester.pump();
    await tester.pump(AppMotion.pressUp * 1.1);
    expect(_scaleOf(tester, button), 1);
    await gesture.up();
  });

  testWidgets('nothing moves with reduced motion or while disabled', (
    tester,
  ) async {
    final button = find.byType(AppButton);
    for (final (onPressed, reduce) in [(() {}, true), (null, false)]) {
      await pump(
        tester,
        AppButton.primary(label: 'OK', onPressed: onPressed),
        reduceMotion: reduce,
      );
      final gesture = await hold(tester, button);
      expect(_scaleOf(tester, button), 1);
      await release(tester, gesture);
    }
  });

  testWidgets('primary tanpa height memakai minHeight 48 (perilaku lama)',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(child: AppButton.primary(label: 'x')),
        ),
      ),
    );

    expect(tester.getSize(find.byType(AppButton)).height, 48);
  });

  testWidgets('primary dengan height 59 menghasilkan tinggi 59', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(child: AppButton.primary(label: 'x', height: 59)),
        ),
      ),
    );

    expect(tester.getSize(find.byType(AppButton)).height, 59);
  });

  testWidgets('labelStyle dipakai namun warna foreground tetap onPrimary',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: AppButton.primary(
              label: 'x',
              labelStyle: TextStyle(fontSize: 15),
            ),
          ),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('x'));
    expect(text.style?.fontSize, 15);
    expect(text.style?.color, AppColors.light.onPrimary);
  });
}