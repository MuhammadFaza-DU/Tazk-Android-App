import 'package:drift/drift.dart';
import 'package:intl/intl.dart';

import '../../core/utils/habit_due.dart';
import '../database/database.dart';

/// Periode agregasi layar Statistik.
enum StatsPeriod { week, month, year }

class CompletionRate {
  const CompletionRate({
    required this.completed,
    required this.total,
    required this.previousRate,
  });

  final int completed;
  final int total;
  final double? previousRate;

  bool get hasData => total > 0;
  double get rate => total == 0 ? 0 : completed / total;

  /// Selisih poin persentase dibulatkan, null kalau tidak ada pembanding.
  int? get deltaPoints => (previousRate == null || !hasData)
      ? null
      : ((rate - previousRate!) * 100).round();
}

class FocusSummary {
  const FocusSummary({required this.minutes, required this.previousMinutes});

  final int minutes;
  final int previousMinutes;

  bool get hasData => minutes > 0 || previousMinutes > 0;
  int get deltaMinutes => minutes - previousMinutes;
}

class XpBucket {
  const XpBucket({
    required this.start,
    required this.labelPattern,
    required this.value,
    required this.isToday,
  });

  final DateTime start;
  final String labelPattern;
  final int value;
  final bool isToday;

  String label(String locale) => DateFormat(labelPattern, locale).format(start);
}

class StatsSummary {
  const StatsSummary({required this.completion, required this.focus});

  final CompletionRate completion;
  final FocusSummary focus;
}

class StatsInsight {
  const StatsInsight({required this.productiveWeekday, this.consistentHabitName});

  /// 1 = Senin .. 7 = Minggu (DateTime.weekday). null kalau tidak ada data.
  final int? productiveWeekday;
  final String? consistentHabitName;

  bool get isEmpty => productiveWeekday == null && consistentHabitName == null;
}

class StatsRange {
  const StatsRange({
    required this.start,
    required this.end,
    required this.previousStart,
    required this.previousEnd,
  });

  /// Inklusif, 00:00 lokal.
  final DateTime start;

  /// Eksklusif: awal hari besok, jadi yang belum terjadi tidak ikut dihitung.
  final DateTime end;

  final DateTime previousStart;

  /// Eksklusif. Rentang pembandingnya sama jauh berjalannya dengan yang ini,
  /// supaya hari Selasa tidak diadu dengan satu minggu penuh.
  final DateTime previousEnd;

  static StatsRange of(StatsPeriod period, DateTime now) {
    final DateTime(:year, :month, :day) = now;
    final tomorrow = DateTime(year, month, day + 1);
    switch (period) {
      case StatsPeriod.week:
        final monday = day - now.weekday + 1;
        return StatsRange(
          start: DateTime(year, month, monday),
          end: tomorrow,
          previousStart: DateTime(year, month, monday - 7),
          previousEnd: DateTime(year, month, day - 6),
        );
      case StatsPeriod.month:
        final start = DateTime(year, month, day - 29);
        return StatsRange(
          start: start,
          end: tomorrow,
          previousStart: DateTime(year, month, day - 59),
          previousEnd: start,
        );
      case StatsPeriod.year:
        final sameDay = DateTime(year - 1, month, day + 1);
        final nextMonth = DateTime(year - 1, month + 1);
        return StatsRange(
          start: DateTime(year),
          end: tomorrow,
          previousStart: DateTime(year - 1),
          // 29 Februari tidak ada di tahun sebelumnya.
          previousEnd: sameDay.isAfter(nextMonth) ? nextMonth : sameDay,
        );
    }
  }
}

class StatsRepository {
  StatsRepository(this._db);
  final AppDatabase _db;

  Stream<CompletionRate> watchCompletionRate(StatsPeriod period, {DateTime? now}) {
    final range = StatsRange.of(period, now ?? DateTime.now());
    final query = _db.select(_db.tasks)
      ..where(
        (t) =>
            t.date.isBiggerOrEqualValue(range.previousStart) &
            t.date.isSmallerThanValue(range.end),
      );
    return query.watch().map((rows) {
      var completed = 0;
      var total = 0;
      var prevCompleted = 0;
      var prevTotal = 0;
      for (final row in rows) {
        if (row.date.isBefore(range.previousEnd)) {
          prevTotal++;
          if (row.isCompleted) prevCompleted++;
        } else if (!row.date.isBefore(range.start)) {
          total++;
          if (row.isCompleted) completed++;
        }
      }
      return CompletionRate(
        completed: completed,
        total: total,
        previousRate: prevTotal == 0 ? null : prevCompleted / prevTotal,
      );
    });
  }

  Stream<FocusSummary> watchFocusMinutes(StatsPeriod period, {DateTime? now}) {
    final range = StatsRange.of(period, now ?? DateTime.now());
    final query = _db.select(_db.focusSessions)
      ..where(
        (s) =>
            s.startedAt.isBiggerOrEqualValue(range.previousStart) &
            s.startedAt.isSmallerThanValue(range.end),
      );
    return query.watch().map((rows) {
      var minutes = 0;
      var previousMinutes = 0;
      for (final row in rows) {
        if (row.startedAt.isBefore(range.previousEnd)) {
          previousMinutes += row.minutes;
        } else if (!row.startedAt.isBefore(range.start)) {
          minutes += row.minutes;
        }
      }
      return FocusSummary(minutes: minutes, previousMinutes: previousMinutes);
    });
  }

  Stream<List<XpBucket>> watchXpPerDay(StatsPeriod period, {DateTime? now}) {
    final res = now ?? DateTime.now();
    final today = DateTime(res.year, res.month, res.day);

    final buckets = _xpBuckets(period, today);
    final query = _db.select(_db.xpEvents)
      ..where(
        (e) =>
            e.createdAt.isBiggerOrEqualValue(buckets.windowStart) &
            e.createdAt.isSmallerThanValue(buckets.windowEnd),
      );
    return query.watch().map((rows) {
      final values = List<int>.filled(buckets.starts.length, 0);
      for (final event in rows) {
        final idx = _bucketIndex(event.createdAt, buckets.starts, buckets.nexts);
        if (idx >= 0) values[idx] += event.amount;
      }
      return [
        for (var i = 0; i < buckets.starts.length; i++)
          XpBucket(
            start: buckets.starts[i],
            labelPattern: buckets.labelPattern,
            value: values[i],
            isToday: buckets.isToday[i],
          ),
      ];
    });
  }

  _XpBucketPlan _xpBuckets(StatsPeriod period, DateTime today) {
    switch (period) {
      case StatsPeriod.week:
        final monday = today.subtract(Duration(days: today.weekday - 1));
        final starts = [
          for (var i = 0; i < 7; i++) monday.add(Duration(days: i)),
        ];
        return _XpBucketPlan(
          starts: starts,
          nexts: [for (final s in starts) s.add(const Duration(days: 1))],
          labelPattern: 'EEEEE',
          isToday: [for (final s in starts) s == today],
          windowStart: starts.first,
          windowEnd: starts.last.add(const Duration(days: 1)),
        );
      case StatsPeriod.month:
        final starts = [
          for (var i = 0; i < 30; i++) today.subtract(Duration(days: 29 - i)),
        ];
        return _XpBucketPlan(
          starts: starts,
          nexts: [for (final s in starts) s.add(const Duration(days: 1))],
          labelPattern: 'd',
          isToday: [for (final s in starts) s == today],
          windowStart: starts.first,
          windowEnd: starts.last.add(const Duration(days: 1)),
        );
      case StatsPeriod.year:
        final starts = [for (var m = 1; m <= 12; m++) DateTime(today.year, m, 1)];
        final nexts = [
          for (var m = 1; m <= 12; m++) DateTime(today.year, m + 1, 1),
        ];
        return _XpBucketPlan(
          starts: starts,
          nexts: nexts,
          labelPattern: 'MMMMM',
          isToday: [
            for (final s in starts) s.year == today.year && s.month == today.month,
          ],
          windowStart: starts.first,
          windowEnd: nexts.last,
        );
    }
  }

  int _bucketIndex(DateTime at, List<DateTime> starts, List<DateTime> nexts) {
    for (var i = 0; i < starts.length; i++) {
      if (!at.isBefore(starts[i]) && at.isBefore(nexts[i])) return i;
    }
    return -1;
  }

  /// Seberapa penuh habit dijalani per hari: 0 tidak sama sekali, 1 sebagian,
  /// 2 separuh atau lebih, 3 semua yang dijadwalkan. Kolom = pekan, baris 0 =
  /// Senin, dan kolom terakhir pekan berjalan.
  Stream<List<List<int>>> watchHabitHeatmap({DateTime? now, int weeks = 13}) {
    final DateTime(:year, :month, :day, :weekday) = now ?? DateTime.now();
    DateTime dayAt(int index) =>
        DateTime(year, month, day - weekday + 1 - (weeks - 1) * 7 + index);
    final today = DateTime(year, month, day);

    return _doneSince(dayAt(0), today).watch().map((rows) {
      final habits = _byHabit(rows);
      int level(DateTime date) {
        if (date.isAfter(today)) return 0;
        var done = 0;
        var due = 0;
        for (final (habit, days) in habits) {
          if (days.contains(date)) {
            done++;
            due++;
          } else if (habit.isActive && isHabitDueOnDate(habit, date)) {
            due++;
          }
        }
        if (done == 0) return 0;
        return done == due ? 3 : (done * 2 >= due ? 2 : 1);
      }

      return [
        for (var week = 0; week < weeks; week++)
          [for (var row = 0; row < 7; row++) level(dayAt(week * 7 + row))],
      ];
    });
  }

  /// Setiap habit dengan yang selesai dari [from] sampai [to].
  JoinedSelectStatement<HasResultSet, dynamic> _doneSince(
    DateTime from,
    DateTime to,
  ) {
    final logs = _db.habitLogs;
    return _db.select(_db.habits).join([
      leftOuterJoin(
        logs,
        logs.habitId.equalsExp(_db.habits.id) &
            logs.isCompleted.equals(true) &
            logs.date.isBiggerOrEqualValue(from) &
            logs.date.isSmallerThanValue(
              DateTime(to.year, to.month, to.day + 1),
            ),
      ),
    ]);
  }

  Iterable<(Habit, Set<DateTime>)> _byHabit(List<TypedResult> rows) {
    final byId = <int, (Habit, Set<DateTime>)>{};
    for (final row in rows) {
      final habit = row.readTable(_db.habits);
      final days = (byId[habit.id] ??= (habit, <DateTime>{})).$2;
      if (row.readTableOrNull(_db.habitLogs)?.date case final date?) {
        days.add(DateTime(date.year, date.month, date.day));
      }
    }
    return byId.values;
  }

  /// "Kebiasaanmu akhir-akhir ini", jadi selalu 90 hari terakhir.
  Future<StatsInsight?> insight({DateTime? now}) async {
    final DateTime(:year, :month, :day) = now ?? DateTime.now();
    final today = DateTime(year, month, day);
    final from = DateTime(year, month, day - 90);

    final tasks =
        await (_db.select(_db.tasks)..where(
              (t) =>
                  t.isCompleted.equals(true) &
                  t.date.isBiggerOrEqualValue(from) &
                  t.date.isSmallerThanValue(DateTime(year, month, day + 1)),
            ))
            .get();
    final perWeekday = List.filled(8, 0);
    for (final task in tasks) {
      perWeekday[task.date.weekday]++;
    }
    var weekday = 1;
    for (var i = 2; i <= 7; i++) {
      if (perWeekday[i] > perWeekday[weekday]) weekday = i;
    }

    // Yang paling jarang terlewat, bukan yang paling sering: habit mingguan
    // yang tidak pernah bolong lebih konsisten daripada habit harian yang
    // sering bolong. Kurang dari tiga kali baru dipakai kalau tidak ada lagi.
    String? steadiest;
    var best = (enough: false, share: 0.0, done: 0);
    final rows = await _doneSince(from, today).get();
    for (final (habit, days) in _byHabit(rows)) {
      final end = habit.endDate;
      if (days.isEmpty || (end != null && !end.isAfter(today))) continue;
      var due = days.length;
      for (var i = 1; i <= 90; i++) {
        final date = DateTime(year, month, day - i);
        if (!days.contains(date) && isHabitDueOnDate(habit, date)) due++;
      }
      final score = (
        enough: days.length >= 3,
        share: days.length / due,
        done: days.length,
      );
      final better = score.enough != best.enough
          ? score.enough
          : score.share != best.share
          ? score.share > best.share
          : score.done > best.done;
      if (better) {
        best = score;
        steadiest = habit.name;
      }
    }

    if (tasks.isEmpty && steadiest == null) return null;
    return StatsInsight(
      productiveWeekday: tasks.isEmpty ? null : weekday,
      consistentHabitName: steadiest,
    );
  }
}

class _XpBucketPlan {
  const _XpBucketPlan({
    required this.starts,
    required this.nexts,
    required this.labelPattern,
    required this.isToday,
    required this.windowStart,
    required this.windowEnd,
  });

  final List<DateTime> starts;
  final List<DateTime> nexts;
  final String labelPattern;
  final List<bool> isToday;
  final DateTime windowStart;
  final DateTime windowEnd;
}