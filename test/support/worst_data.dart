import 'package:drift/drift.dart' show Value;
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/models/money.dart';

const longTitle =
    'Kumpulkan laporan praktikum Elektromagnetika bab 4 sampai 7 beserta '
    'lampiran data mentah dan tanda tangan asisten';
const unbreakable =
    'https://example.com/kelas/2026/elektromagnetika/tugas?tab=lampiran&urut=baru';

/// Believable data at its worst: very long, very short, missing, and a lot.
Future<void> seedWorstData(AppDatabase db) async {
  await db
      .into(db.userProfile)
      .insertOnConflictUpdate(
        UserProfileCompanion.insert(
          id: const Value(1),
          name: const Value('Aleksandra Wi\u015bniewska-Kowalczyk Oberhauser'),
          level: const Value(128),
          xp: const Value(12799),
          createdAt: Value(DateTime(2019, 2, 3)),
        ),
      );
  await db
      .into(db.streakState)
      .insertOnConflictUpdate(
        StreakStateCompanion.insert(
          id: const Value(1),
          currentStreak: const Value(1284),
          longestStreak: const Value(1284),
          freezeCount: const Value(3),
          lastActiveDate: Value(DateTime(2026, 12, 28)),
        ),
      );
  final categories = [
    for (final (i, name) in [
      'Kegiatan Organisasi Kemahasiswaan Fakultas',
      'A',
      '\u{1F469}\u{1F3FD}\u200D\u{1F4BB} Kerja',
    ].indexed)
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              name: name,
              color: CategoryColor.values[i],
            ),
          ),
  ];
  final titles = [longTitle, 'x', unbreakable, '\u0110\u1eb7ng Th\u1ecb Ng\u1ecdc H\u00e2n & <b>tebal</b>'];
  for (final day in [1, 27, 28, 29, 31]) {
    for (final (i, title) in titles.indexed) {
      final id = await db
          .into(db.tasks)
          .insert(
            TasksCompanion.insert(
              title: title,
              date: DateTime(2026, 12, day),
              time: Value(i.isEven ? DateTime(2026, 12, day, 23, 59) : null),
              priority: TaskPriority.values[i % 3],
              location: Value(i.isEven ? unbreakable : null),
              categoryId: Value(i == 3 ? null : categories[i]),
              isCompleted: Value(day == 28 && i == 1),
            ),
          );
      if (i != 0) continue;
      for (var n = 0; n < 12; n++) {
        await db
            .into(db.subtasks)
            .insert(
              SubtasksCompanion.insert(
                taskId: id,
                title: n.isEven ? longTitle : 'y',
                isCompleted: Value(n < 5),
                position: Value(n),
              ),
            );
      }
    }
  }
  for (final (i, name) in titles.indexed) {
    final id = await db
        .into(db.habits)
        .insert(
          HabitsCompanion.insert(
            name: name,
            frequency: i == 0 ? HabitFrequency.custom : HabitFrequency.daily,
            customFrequencyType: Value(i == 0 ? 0 : null),
            customDaysOfWeek: Value(i == 0 ? 63 : null),
            scheduledTime: Value(i.isEven ? DateTime(2026, 1, 1, 23, 59) : null),
            hasProgress: Value(i == 0),
            targetMinutes: Value(i == 0 ? 999 : null),
            categoryId: Value(i == 0 ? categories.first : null),
            createdAt: Value(DateTime(2019, 2, 3)),
          ),
        );
    for (var back = 0; back < 400; back++) {
      await db
          .into(db.habitLogs)
          .insert(
            HabitLogsCompanion.insert(
              habitId: id,
              date: DateTime(2026, 12, 28 - back),
              isCompleted: const Value(true),
              progressMinutes: Value(i == 0 ? 999 : 0),
            ),
          );
    }
  }
  await db
      .into(db.moneyEntries)
      .insert(
        MoneyEntriesCompanion.insert(
          category: 'lain',
          isIncome: false,
          amount: 987654321,
          occurredAt: DateTime(2020, 1, 1),
        ),
      );
  await db
      .into(db.moneyCategories)
      .insert(
        MoneyCategoriesCompanion.insert(
          kind: MoneyKind.expense,
          name: 'Langganan aplikasi dan penyimpanan awan',
          icon: 'lain',
          color: CategoryColor.values.first,
        ),
      );
  for (final (i, category) in [
    'makan',
    'transport',
    'kos',
    'kuliah',
    'gaji',
  ].indexed) {
    for (final day in [1, 27, 28]) {
      final at = DateTime(2026, 12, day, 7 + i);
      await db
          .into(db.moneyEntries)
          .insert(
            MoneyEntriesCompanion.insert(
              category: category,
              isIncome: category == 'gaji',
              amount: i == 1 ? 1 : 999999999,
              occurredAt: at,
              note: Value(i.isEven ? longTitle : null),
              createdAt: Value(at),
            ),
          );
    }
  }
  for (var back = 0; back < 60; back++) {
    final at = DateTime(2026, 12, 28 - back, 6);
    await db
        .into(db.focusSessions)
        .insert(FocusSessionsCompanion.insert(startedAt: at, minutes: 999));
    await db
        .into(db.xpEvents)
        .insert(
          XpEventsCompanion(
            createdAt: Value(at),
            amount: const Value(12345),
            source: const Value(XpSource.task),
          ),
        );
  }
}
