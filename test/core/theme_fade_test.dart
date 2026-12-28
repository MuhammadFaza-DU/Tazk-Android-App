import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/motion/theme_fade.dart';
import 'package:tazk/core/theme/app_motion.dart';
import 'package:tazk/core/theme/app_theme.dart';

int _builds = 0;

Widget _app(ThemeMode mode, {bool still = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: still),
  child: MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: mode,
    themeAnimationStyle: AnimationStyle.noAnimation,
    builder: (_, child) => ThemeFade(child: child!),
    home: Builder(
      builder: (context) {
        Theme.of(context);
        _builds++;
        return const Scaffold(body: Text('Isi'));
      },
    ),
  ),
);

void main() {
  testWidgets('fades with a picture instead of rebuilding every frame', (
    tester,
  ) async {
    await tester.pumpWidget(_app(ThemeMode.light));
    await tester.pumpAndSettle();
    expect(find.byType(RawImage), findsNothing);

    _builds = 0;
    await tester.pumpWidget(_app(ThemeMode.dark));
    for (var i = 0; i < 5; i++) {
      await tester.pump(AppMotion.base ~/ 10);
    }
    expect(find.byType(RawImage), findsOneWidget);
    expect(_builds, 1);

    await tester.pumpAndSettle();
    expect(find.byType(RawImage), findsNothing);
  });

  testWidgets('switches at once with reduced motion', (tester) async {
    await tester.pumpWidget(_app(ThemeMode.light, still: true));
    await tester.pumpWidget(_app(ThemeMode.dark, still: true));
    expect(find.byType(RawImage), findsNothing);
  });

  testWidgets('keeps the status bar clear on a screen without an app bar', (
    tester,
  ) async {
    for (final (mode, icons) in [
      (ThemeMode.light, Brightness.dark),
      (ThemeMode.dark, Brightness.light),
    ]) {
      await tester.pumpWidget(_app(mode));
      await tester.pumpAndSettle();
      final style = SystemChrome.latestStyle!;
      expect(style.statusBarColor, Colors.transparent);
      expect(style.statusBarIconBrightness, icons);
    }
  });
}
