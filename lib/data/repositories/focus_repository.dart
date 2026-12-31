import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../database/database.dart';
import 'habit_repository.dart';
import 'settings_repository.dart';

/// A focus session that has started and is neither finished nor stopped.
class ActiveFocus {
  const ActiveFocus({
    required this.minutes,
    required this.left,
    this.endsAt,
    this.habit,
  });

  /// How long the whole session is.
  final int minutes;

  /// What was left when it was last started or paused.
  final Duration left;

  /// Null while it is paused.
  final DateTime? endsAt;
  final Habit? habit;
}

/// What a finished session added.
typedef FinishedFocus = ({
  int minutes,
  String? habitName,

  /// Minutes still to go for the habit that day. 0 when it is done.
  int minutesLeft,
});

typedef FocusReceipt = ({FinishedFocus finished, int habitXp});

/// Keeps the session in progress, so it survives the app being closed, and
/// records it once it is over.
class FocusRepository {
  FocusRepository(this._db, this._settings, this._habits);

  final AppDatabase _db;
  final SettingsRepository _settings;
  final HabitRepository _habits;

  /// Null once it has been deleted, which keeps the row but turns it off.
  Future<Habit?> _habit(int id) => (_db.select(
    _db.habits,
  )..where((h) => h.id.equals(id) & h.isActive.equals(true))).getSingleOrNull();

  Future<ActiveFocus?> load() async {
    final stored = (await _settings.ensureSettings()).focusSession;
    if (stored == null) return null;
    try {
      final json = jsonDecode(stored) as Map<String, dynamic>;
      final endsAt = json['endsAt'] as int?;
      final habitId = json['habitId'] as int?;
      return ActiveFocus(
        minutes: json['minutes'] as int,
        left: Duration(seconds: json['left'] as int),
        endsAt: endsAt == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(endsAt),
        habit: habitId == null ? null : await _habit(habitId),
      );
    } on Object {
      // Unreadable: better no session than one that blocks every start.
      await save(null);
      return null;
    }
  }

  Future<void> save(ActiveFocus? session) async {
    final settings = await _settings.ensureSettings();
    await (_db.update(
      _db.appSettings,
    )..where((s) => s.id.equals(settings.id))).write(
      AppSettingsCompanion(
        focusSession: Value(
          session == null
              ? null
              : jsonEncode({
                  'minutes': session.minutes,
                  'left': session.left.inSeconds,
                  'endsAt': session.endsAt?.millisecondsSinceEpoch,
                  'habitId': session.habit?.id,
                }),
        ),
      ),
    );
  }

  /// Records [session] and clears it in one go, so it is never counted twice.
  /// Its habit is only done once the minutes of that day reach the target.
  Future<FinishedFocus> finish(ActiveFocus session, DateTime endedAt) async =>
      (await finishWithXp(session, endedAt)).finished;

  Future<FocusReceipt> finishWithXp(
    ActiveFocus session,
    DateTime endedAt,
  ) async {
    // It may have been removed while the session ran.
    final id = session.habit?.id;
    final receipt = await _db.transaction<FocusReceipt>(() async {
      final habit = id == null ? null : await _habit(id);
      await save(null);
      await _db
          .into(_db.focusSessions)
          .insert(
            FocusSessionsCompanion.insert(
              startedAt: endedAt.subtract(Duration(minutes: session.minutes)),
              minutes: session.minutes,
              habitId: Value(habit?.id),
            ),
          );
      if (habit == null) {
        return (
          finished: (minutes: session.minutes, habitName: null, minutesLeft: 0),
          habitXp: 0,
        );
      }
      final total = await _habits.addMinutesInTransaction(
        habit.id,
        session.minutes,
        endedAt,
      );
      final left = (habit.targetMinutes ?? 0) - total;
      final xp = left <= 0
          ? await _habits.completeInTransaction(habit.id, endedAt)
          : 0;
      return (
        finished: (
          minutes: session.minutes,
          habitName: habit.name,
          minutesLeft: left < 0 ? 0 : left,
        ),
        habitXp: xp,
      );
    });
    if (id != null && receipt.finished.habitName != null) {
      try {
        await _habits.refreshAfterProgress(
          id,
          endedAt,
          completed: receipt.finished.minutesLeft == 0,
        );
      } catch (error) {
        // The session is already committed. Retrying it would duplicate minutes.
        debugPrint('FocusRepository: refresh failed: ${error.runtimeType}');
      }
    }
    return receipt;
  }
}
