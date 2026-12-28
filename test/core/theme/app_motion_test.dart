import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/core/theme/app_motion.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_page_route.dart';

void main() {
  group('AppMotion token', () {
    test('durasi persis DESIGN.md section Motion', () {
      expect(AppMotion.pressDown, const Duration(milliseconds: 80));
      expect(AppMotion.pressUp, const Duration(milliseconds: 180));
      expect(AppMotion.quick, const Duration(milliseconds: 200));
      expect(AppMotion.base, const Duration(milliseconds: 300));
      expect(AppMotion.closing, const Duration(milliseconds: 220));
      expect(AppMotion.fill, const Duration(milliseconds: 600));
      expect(AppMotion.celebration, const Duration(milliseconds: 1800));
    });

    test('kurva persis DESIGN.md section Motion', () {
      expect(AppMotion.easeStandard, const Cubic(0.4, 0.1, 0.1, 1.0));
      expect(AppMotion.easeGentle, const Cubic(0.4, 0.0, 0.2, 1.0));
    });
  });

  group('AppMotionContext', () {
    testWidgets('reduceMotion false saat animasi normal', (tester) async {
      bool? value;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              value = context.reduceMotion;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(value, isFalse);
    });

    testWidgets('reduceMotion true saat disableAnimations aktif', (
      tester,
    ) async {
      bool? value;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                value = context.reduceMotion;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(value, isTrue);
    });

    testWidgets('motion() menjaga durasi normal', (tester) async {
      late Duration value;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              value = context.motion(AppMotion.base);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(value, AppMotion.base);
    });

    testWidgets('motion() jadi Duration.zero saat reduced-motion', (
      tester,
    ) async {
      late Duration value;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                value = context.motion(AppMotion.celebration);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(value, Duration.zero);
    });
  });

  group('AppPageRoute', () {
    testWidgets('push menampilkan halaman tujuan', (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  AppPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('Tujuan')),
                  ),
                ),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      expect(find.text('Tujuan'), findsOneWidget);
      expect(find.byKey(pageGrowthKey), findsOneWidget);
    });

    testWidgets('reduced-motion: tujuan muncul instan, tanpa gerak', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(theme: AppTheme.light,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    AppPageRoute<void>(
                      builder: (_) => const Scaffold(body: Text('Tujuan')),
                    ),
                  ),
                  child: const Text('Buka'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      expect(find.text('Tujuan'), findsOneWidget);
      expect(find.byKey(pageGrowthKey), findsNothing);
    });

    testWidgets('durasi transisi memakai token base', (tester) async {
      final route = AppPageRoute<void>(
        builder: (_) => const SizedBox.shrink(),
      );

      expect(route.transitionDuration, AppMotion.base);
      expect(route.reverseTransitionDuration, AppMotion.closing);
    });
  });
}