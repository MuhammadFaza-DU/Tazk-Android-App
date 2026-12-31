import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/repositories/stats_repository.dart';
import 'package:tazk/features/stats/stats_screen.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/stats_providers.dart';

import '../../support/app_harness.dart';

void main() {
  testWidgets('late empty summary, content and empty again without motion', (
    tester,
  ) async {
    final stream = StreamController<StatsSummary>();
    addTearDown(stream.close);
    final app = await AppHarness.pump(
      tester,
      const StatsScreen(),
      reduceMotion: true,
      language: 'en',
      dark: true,
      overrides: [statsSummaryProvider.overrideWith((ref) => stream.stream)],
    );
    for (final count in [0, 1, 0]) {
      stream.add(
        StatsSummary(
          completion: CompletionRate(
            completed: count,
            total: count,
            previousRate: null,
          ),
          focus: const FocusSummary(minutes: 0, previousMinutes: 0),
        ),
      );
      await app.settle();
      expect(
        find.byKey(count == 0 ? statsEmptyKey : statsCompletionCardKey),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
    await app.close();
  });
  testWidgets('actual dates, points, XP values and heatmap details at 200%', (
    tester,
  ) async {
    final habit = 'Laporan praktikum ' * 15;
    final app = await AppHarness.pump(
      tester,
      const StatsScreen(),
      size: const Size(320, 640),
      textScale: 2,
      reduceMotion: true,
      overrides: [
        statsSummaryProvider.overrideWith(
          (ref) => Stream.value(
            const StatsSummary(
              completion: CompletionRate(
                completed: 3,
                total: 4,
                previousRate: .5,
              ),
              focus: FocusSummary(minutes: 999, previousMinutes: 30),
            ),
          ),
        ),
        xpPerDayProvider.overrideWith(
          (ref) => Stream.value([
            XpBucket(
              start: testToday,
              labelPattern: 'E',
              value: 12345,
              isToday: true,
            ),
          ]),
        ),
        habitHeatmapProvider.overrideWith(
          (ref) => Stream.value(
            List.generate(
              13,
              (w) => List.generate(7, (d) => w == 12 && d == 0 ? 3 : 0),
            ),
          ),
        ),
        insightProvider.overrideWith(
          (ref) async =>
              StatsInsight(productiveWeekday: 1, consistentHabitName: habit),
        ),
      ],
    );
    expect(find.textContaining('+25 poin'), findsOneWidget);
    expect(find.textContaining('21 Des 2026'), findsOneWidget);
    await tester.ensureVisible(find.byKey(statsFocusCardKey));
    await app.settle();
    expect(find.bySemanticsLabel(RegExp('16 jam 39 menit')), findsWidgets);
    await tester.scrollUntilVisible(find.text('30 Hari'), -200);
    await app.tap(find.text('30 Hari'));
    expect(find.textContaining('29 Nov 2026'), findsOneWidget);
    expect(find.textContaining('30 Okt 2026'), findsOneWidget);
    expect(find.textContaining('91 Hari'), findsOneWidget);
    expect(find.textContaining('3 Jan 2027'), findsOneWidget);
    await tester.ensureVisible(find.byKey(statsBarChartKey));
    await app.settle();
    expect(
      find.bySemanticsLabel(RegExp('Senin, 28 Desember 2026: 12.345 XP')),
      findsOneWidget,
    );
    await app.tap(find.text('Rincian Harian'));
    expect(
      find.textContaining('Senin, 28 Desember 2026: Semua selesai'),
      findsOneWidget,
    );
    await app.tap(find.text('Rincian Harian'));
    await tester.scrollUntilVisible(find.byKey(statsInsightCardKey), 200);
    expect(find.text(habit), findsOneWidget);
    expect(find.text('Habit Paling Konsisten'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await app.close();
  });
  test('statistics formats large numbers using the active locale', () {
    expect(
      formatStatsNumber(1234567, lookupAppLocalizations(const Locale('id'))),
      '1.234.567',
    );
    expect(
      formatStatsNumber(1234567, lookupAppLocalizations(const Locale('en'))),
      '1,234,567',
    );
  });

  test('profile and freeze messages use singular forms', () {
    final id = lookupAppLocalizations(const Locale('id'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(id.profileJoinedMonths(1), 'Bergabung 1 bulan lalu');
    expect(en.profileJoinedMonths(1), 'Joined 1 month ago');
    expect(id.freezeAvailableLabel(1), '1 freeze tersedia');
    expect(en.freezeProgressLabel(1), '1 day until the next freeze');
    expect(en.statsDaysCount(1), '1 day');
    expect(en.freezeAvailableLabel(1), '1 freeze available');
    expect(en.profileBadgeProgress(0, 1), 'Current streak: 0 of 1 day.');
  });
}
