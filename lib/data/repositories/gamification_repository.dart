import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../notifications/notification_service.dart';
import '../../widgets/home_widget_service.dart';
import '../database/database.dart';
import '../models/enums.dart';
import 'settings_repository.dart';

/// Hari berturut-turut untuk mendapat satu freeze.
const int freezeEveryDays = 3;

class GamificationRepository {
  GamificationRepository(
    this._db,
    this._notifications,
    this._settings,
    this._widget, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final NotificationService _notifications;
  final SettingsRepository _settings;
  // Widget refreshes are now owned by the calling repositories/services, but
  // the service is retained on the public constructor for call-site stability.
  // ignore: unused_field
  final HomeWidgetService _widget;
  final DateTime Function() _now;

  Future<AppLocalizations> _l10n() async {
    final settings = await _settings.ensureSettings();
    return lookupAppLocalizations(
      Locale(settings.language == AppLanguage.english ? 'en' : 'id'),
    );
  }

  static const habitXp = 15;

  static int taskXpFor(TaskPriority priority) => switch (priority) {
    TaskPriority.high => 15,
    TaskPriority.medium => 10,
    TaskPriority.low => 5,
  };

  Future<UserProfileData> ensureProfile() async {
    final existing = await _db.select(_db.userProfile).getSingleOrNull();
    if (existing != null) return existing;
    final id = await _db
        .into(_db.userProfile)
        .insert(const UserProfileCompanion());
    return (_db.select(
      _db.userProfile,
    )..where((u) => u.id.equals(id))).getSingle();
  }

  Stream<UserProfileData> watchProfile() {
    return _db
        .select(_db.userProfile)
        .watchSingleOrNull()
        .map(
          (profile) =>
              profile ??
              UserProfileData(
                id: 0,
                name: '',
                avatarId: 'default',
                xp: 0,
                level: 1,
                createdAt: DateTime.now(),
              ),
        );
  }

  Future<StreakStateData> ensureStreakState() async {
    final existing = await _db.select(_db.streakState).getSingleOrNull();
    if (existing != null) return existing;
    final id = await _db
        .into(_db.streakState)
        .insert(const StreakStateCompanion());
    return (_db.select(
      _db.streakState,
    )..where((s) => s.id.equals(id))).getSingle();
  }

  Stream<StreakStateData> watchStreakState() {
    return _db
        .select(_db.streakState)
        .watchSingleOrNull()
        .map(
          (state) =>
              state ??
              const StreakStateData(
                id: 0,
                currentStreak: 0,
                longestStreak: 0,
                freezeCount: 0,
                freezeProgressDays: 0,
              ),
        );
  }

  Future<void> updateName(String name) async {
    final profile = await ensureProfile();
    await (_db.update(_db.userProfile)..where((u) => u.id.equals(profile.id)))
        .write(UserProfileCompanion(name: Value(name)));
  }

  Future<void> updateAvatar(String avatarId) async {
    final profile = await ensureProfile();
    await (_db.update(_db.userProfile)..where((u) => u.id.equals(profile.id)))
        .write(UserProfileCompanion(avatarId: Value(avatarId)));
  }

  Stream<List<BadgeUnlock>> watchBadges() =>
      _db.select(_db.badgeUnlocks).watch();

  Stream<List<CosmeticUnlock>> watchCosmetics() =>
      _db.select(_db.cosmeticUnlocks).watch();

  // The task, its XP event and the streak must agree even across midnight.
  DateTime get activityTime => _now();

  Future<void> onTaskCompleted(TaskPriority priority, {DateTime? at}) async {
    final time = at ?? _now();
    await _awardXp(taskXpFor(priority), XpSource.task, at: time, delta: 1);
    await _registerActiveDay(_dateOnly(time));
  }

  Future<void> onTaskUncompleted(
    TaskPriority priority, {
    required DateTime? completedAt,
  }) async {
    final time = _now();
    final today = _dateOnly(time);
    final sameDay = completedAt != null && _dateOnly(completedAt) == today;
    await _deductXp(
      taskXpFor(priority),
      XpSource.task,
      at: time,
      delta: sameDay ? -1 : 0,
    );
    if (sameDay) await _undoIfLastCompletion(today);
  }

  Future<void> onTaskRestored(Task task) async {
    final time = _now();
    if (task.completedAt != null &&
        _dateOnly(task.completedAt!) == _dateOnly(time)) {
      return onTaskCompleted(task.priority, at: time);
    }
    await _awardXp(taskXpFor(task.priority), XpSource.task, at: time);
  }

  /// Re-settles XP when a completed task's priority is edited, so a later
  /// uncheck refunds exactly what the task is already holding.
  ///
  /// Tagged [XpSource.adjustment], not [XpSource.task]: the task was completed
  /// on an earlier day, so this award must never make today look like a day with
  /// a completion.
  Future<void> onTaskPriorityChanged(TaskPriority from, TaskPriority to) async {
    final delta = taskXpFor(to) - taskXpFor(from);
    if (delta > 0) {
      await _awardXp(delta, XpSource.adjustment);
    } else if (delta < 0) {
      await _deductXp(-delta, XpSource.adjustment);
    }
  }

  Future<void> onHabitCompleted({DateTime? at}) async {
    final time = at ?? _now();
    await _awardXp(habitXp, XpSource.habit, at: time, delta: 1);
    await _registerActiveDay(_dateOnly(time));
  }

  Future<void> onHabitUncompleted({DateTime? at}) async {
    final time = at ?? _now();
    await _deductXp(habitXp, XpSource.habit, at: time, delta: -1);
    await _undoIfLastCompletion(_dateOnly(time));
  }

  Future<void> _awardXp(
    int amount,
    XpSource source, {
    DateTime? at,
    int delta = 0,
  }) async {
    final profile = await ensureProfile();
    var xp = profile.xp + amount;
    var level = profile.level;
    var needed = 100 * level;
    while (xp >= needed) {
      xp -= needed;
      level += 1;
      needed = 100 * level;
      if (level % 10 == 0) {
        await _db
            .into(_db.cosmeticUnlocks)
            .insertOnConflictUpdate(
              CosmeticUnlocksCompanion.insert(levelMilestone: level),
            );
      }
    }
    await (_db.update(_db.userProfile)..where((u) => u.id.equals(profile.id)))
        .write(UserProfileCompanion(xp: Value(xp), level: Value(level)));
    await _recordXp(amount, source, at ?? _now(), delta);
  }

  Future<void> _deductXp(
    int amount,
    XpSource source, {
    DateTime? at,
    int delta = 0,
  }) async {
    final profile = await ensureProfile();
    var xp = profile.xp - amount;
    var level = profile.level;
    while (xp < 0 && level > 1) {
      level -= 1;
      final needed = 100 * level;
      xp += needed;
    }
    if (xp < 0) xp = 0;
    await (_db.update(_db.userProfile)..where((u) => u.id.equals(profile.id)))
        .write(UserProfileCompanion(xp: Value(xp), level: Value(level)));
    await _recordXp(-amount, source, at ?? _now(), delta);
  }

  Future<void> _recordXp(
    int amount,
    XpSource source,
    DateTime at,
    int delta,
  ) async {
    await _db
        .into(_db.xpEvents)
        .insert(
          XpEventsCompanion.insert(
            amount: amount,
            source: source,
            createdAt: Value(at),
            completionDelta: Value(delta),
          ),
        );
  }

  Future<void> _undoIfLastCompletion(DateTime today) async {
    final state = await ensureStreakState();
    if (state.currentStreak == 0 ||
        state.lastActiveDate == null ||
        _dateOnly(state.lastActiveDate!) != today) {
      return;
    }
    final events =
        await (_db.select(_db.xpEvents)..where(
              (e) =>
                  e.createdAt.isBiggerOrEqualValue(today) &
                  e.createdAt.isSmallerThanValue(_addDays(today, 1)),
            ))
            .get();
    if (_netActiveDays(events).isNotEmpty) return;

    // Reverse only today's increment. Earlier days may be protected by freezes
    // and therefore cannot be reconstructed by counting consecutive XP events.
    final prior = state.currentStreak - 1;
    final earnedFreeze =
        prior > 0 && state.freezeProgressDays == 0 && state.freezeCount > 0;
    final progress = earnedFreeze
        ? freezeEveryDays - 1
        : state.freezeProgressDays > 0
        ? state.freezeProgressDays - 1
        : 0;
    await (_db.update(
      _db.streakState,
    )..where((s) => s.id.equals(state.id))).write(
      StreakStateCompanion(
        currentStreak: Value(prior),
        lastActiveDate: Value(prior == 0 ? null : _addDays(today, -1)),
        freezeCount: Value(state.freezeCount - (earnedFreeze ? 1 : 0)),
        freezeProgressDays: Value(progress),
      ),
    );
  }

  // This runs inside the caller's transaction. TaskRepository and
  // HabitRepository refresh the streak alarm only after the commit succeeds.
  Future<void> _registerActiveDay(DateTime today) async {
    final state = await ensureStreakState();
    if (state.lastActiveDate != null &&
        _dateOnly(state.lastActiveDate!) == today) {
      return;
    }

    final yesterday = _addDays(today, -1);
    final continuesStreak =
        state.lastActiveDate != null &&
        _dateOnly(state.lastActiveDate!) == yesterday;

    final newStreak = continuesStreak ? state.currentStreak + 1 : 1;
    var freezeProgressDays = continuesStreak ? state.freezeProgressDays + 1 : 0;
    var freezeCount = state.freezeCount;
    if (freezeProgressDays >= freezeEveryDays) {
      freezeCount += 1;
      freezeProgressDays = 0;
    }

    await (_db.update(
      _db.streakState,
    )..where((s) => s.id.equals(state.id))).write(
      StreakStateCompanion(
        currentStreak: Value(newStreak),
        longestStreak: Value(
          newStreak > state.longestStreak ? newStreak : state.longestStreak,
        ),
        freezeCount: Value(freezeCount),
        freezeProgressDays: Value(freezeProgressDays),
        lastActiveDate: Value(today),
      ),
    );

    await _unlockBadgeIfNeeded(newStreak);
  }

  /// Schedules or cancels tonight's streak-warning notification depending on
  /// whether the user has already completed a task/habit today. Call once
  /// when the app opens (after [evaluateMissedDay]).
  Future<void> refreshStreakWarningNotification() async {
    final settings = await _settings.ensureSettings();
    if (!settings.notifyStreakWarning) {
      await _notifications.cancelStreakWarning();
      return;
    }

    final state = await ensureStreakState();
    final today = _dateOnly(_now());
    final alreadyActiveToday =
        state.lastActiveDate != null &&
        _dateOnly(state.lastActiveDate!) == today;

    if (alreadyActiveToday) {
      await _notifications.cancelStreakWarning();
      return;
    }

    final l10n = await _l10n();
    await _notifications.scheduleTonightsStreakWarning(
      title: l10n.notifStreakWarningTitle,
      body: l10n.notifStreakWarningBody,
    );
  }

  Future<void> _unlockBadgeIfNeeded(int streakDays) async {
    final rank = streakRankForDays(streakDays);
    await _db
        .into(_db.badgeUnlocks)
        .insert(
          BadgeUnlocksCompanion.insert(rank: rank),
          onConflict: DoNothing(target: [_db.badgeUnlocks.rank]),
        );
  }

  /// Breaks the streak (or consumes freezes) when full days have passed
  /// with no task/habit completion. Call once when the app opens. Each missed
  /// day needs its own freeze; one freeze cannot forgive a multi-day gap.
  Future<void> evaluateMissedDay() async {
    final today = _dateOnly(_now());
    final state = await ensureStreakState();
    if (state.lastActiveDate == null) return;
    final lastActive = _dateOnly(state.lastActiveDate!);
    final daysSinceActive = today.difference(lastActive).inDays;
    if (daysSinceActive <= 1) return;

    final missedDays = daysSinceActive - 1;
    final freezesToUse = missedDays < state.freezeCount
        ? missedDays
        : state.freezeCount;
    final remainingMissed = missedDays - freezesToUse;
    final newFreezeCount = state.freezeCount - freezesToUse;

    if (remainingMissed > 0) {
      // Not enough freezes to cover the gap — streak breaks.
      //
      // `lastActiveDate` is left untouched on purpose: it still records the last
      // real completion, which the history strip needs. The cost is that the gap
      // stays > 1 day forever, so this branch runs on every later rollover; the
      // `wasActive` guard keeps the notification to the single transition.
      final wasActive = state.currentStreak > 0;
      await (_db.update(
        _db.streakState,
      )..where((s) => s.id.equals(state.id))).write(
        StreakStateCompanion(
          currentStreak: const Value(0),
          freezeProgressDays: const Value(0),
          freezeCount: Value(newFreezeCount),
        ),
      );
      // A reset used to happen silently: the user saw the number drop with no
      // explanation and reasonably assumed the streak was broken code.
      if (wasActive) {
        final settings = await _settings.ensureSettings();
        if (settings.notifyStreakWarning) {
          final l10n = await _l10n();
          await _notifications.showStreakBrokenNotification(
            title: l10n.streakBrokenTitle,
            body: l10n.streakBrokenBody,
          );
        }
      }
    } else {
      // All missed days covered by freezes — streak survives.
      await (_db.update(
        _db.streakState,
      )..where((s) => s.id.equals(state.id))).write(
        StreakStateCompanion(
          freezeCount: Value(newFreezeCount),
          lastActiveDate: Value(_addDays(today, -1)),
        ),
      );
      if (freezesToUse > 0) {
        final settings = await _settings.ensureSettings();
        if (settings.notifyFreezeUsed) {
          final l10n = await _l10n();
          await _notifications.showFreezeUsedNotification(
            title: l10n.notifFreezeUsedTitle,
            body: l10n.notifFreezeUsedBody,
          );
        }
      }
    }
  }

  DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Calendar-day arithmetic, not absolute-time subtraction: across a
  /// daylight-saving change `subtract(Duration(days: 1))` can land at 23:00 or
  /// 01:00 and stop matching the midnight-normalised day keys.
  DateTime _addDays(DateTime day, int delta) =>
      DateTime(day.year, day.month, day.day + delta);

  /// Sources that mean "the user completed something". `adjustment` is excluded
  /// because re-settling a completed task's priority awards XP without a
  /// completion happening that day.
  static const _completionSources = {XpSource.task, XpSource.habit};

  /// Days (date-only, oldest first) on which at least one completion stuck.
  ///
  /// Backfilled habits and task due dates do not count. New events record
  /// completion counts independently of priority changes and old XP refunds.
  Future<List<DateTime>> activeDays({int lookbackDays = 60}) async {
    final start = _addDays(_dateOnly(_now()), -lookbackDays);
    final rows = await (_db.select(
      _db.xpEvents,
    )..where((e) => e.createdAt.isBiggerOrEqualValue(start))).get();
    return _netActiveDays(rows);
  }

  /// Reactive version of [activeDays] for the profile history strip.
  Stream<List<DateTime>> watchActiveDays({int lookbackDays = 6}) {
    final start = _addDays(_dateOnly(_now()), -lookbackDays);
    return (_db.select(_db.xpEvents)
          ..where((e) => e.createdAt.isBiggerOrEqualValue(start)))
        .watch()
        .map(_netActiveDays);
  }

  List<DateTime> _netActiveDays(Iterable<XpEvent> events) {
    final tasks = <DateTime, int>{};
    final habits = <DateTime, int>{};
    final legacyXp = <DateTime, int>{};
    for (final event in events) {
      if (!_completionSources.contains(event.source)) continue;
      final day = _dateOnly(event.createdAt);
      final delta = event.completionDelta;
      if (delta == null) {
        legacyXp[day] = (legacyXp[day] ?? 0) + event.amount;
        continue;
      }
      final counts = event.source == XpSource.task ? tasks : habits;
      counts[day] = (counts[day] ?? 0) + delta;
    }
    final days = {...legacyXp.keys, ...tasks.keys, ...habits.keys};
    return days.where((day) {
      final habitCount = habits[day] ?? 0;
      if ((tasks[day] ?? 0) > 0 || habitCount > 0) return true;
      // A habit checked before the upgrade can still be undone today. Its
      // log identifies the day and the old award was always a flat 15 XP.
      return (legacyXp[day] ?? 0) + habitCount * habitXp > 0;
    }).toList()..sort();
  }

  /// Consecutive active days ending today, or ending yesterday when today has
  /// no completion yet. An unfinished today must not read as a broken streak.
  Future<int> streakFromHistory({int lookbackDays = 400}) async {
    final active = (await activeDays(lookbackDays: lookbackDays)).toSet();
    final today = _dateOnly(_now());
    var cursor = active.contains(today) ? today : _addDays(today, -1);

    var streak = 0;
    while (active.contains(cursor)) {
      streak++;
      cursor = _addDays(cursor, -1);
    }
    return streak;
  }

  /// Raises a stored streak that drifted below the real history.
  ///
  /// Monotonic on purpose: it never lowers a value, so a streak kept alive by a
  /// freeze stays intact, and running it on every app open is idempotent.
  /// Returns whether anything was written.
  Future<bool> repairStreakFromHistory({int lookbackDays = 400}) async {
    // Read-modify-write inside one transaction: the midnight isolate and a live
    // UI can both reach this, and a stale write would roll `lastActiveDate`
    // back and desynchronise the freeze counters.
    final changed = await _db.transaction(() async {
      final computed = await streakFromHistory(lookbackDays: lookbackDays);
      if (computed == 0) return false;
      final today = _dateOnly(_now());
      final computedLastActive =
          (await activeDays(lookbackDays: 0)).contains(today)
          ? today
          : _addDays(today, -1);
      final state = await ensureStreakState();
      final newCurrent = computed > state.currentStreak
          ? computed
          : state.currentStreak;
      final newLongest = computed > state.longestStreak
          ? computed
          : state.longestStreak;
      if (newCurrent == state.currentStreak &&
          newLongest == state.longestStreak) {
        return false;
      }

      // History repair can only advance the date. An explicit undo owns
      // the reverse transition.
      final stored = state.lastActiveDate == null
          ? null
          : _dateOnly(state.lastActiveDate!);
      final lastActive = stored != null && stored.isAfter(computedLastActive)
          ? stored
          : computedLastActive;

      await (_db.update(
        _db.streakState,
      )..where((s) => s.id.equals(state.id))).write(
        StreakStateCompanion(
          currentStreak: Value(newCurrent),
          longestStreak: Value(newLongest),
          lastActiveDate: Value(lastActive),
        ),
      );
      return true;
    });

    if (!changed) return false;
    final state = await ensureStreakState();
    await _unlockBadgeIfNeeded(state.currentStreak);
    return true;
  }
}
