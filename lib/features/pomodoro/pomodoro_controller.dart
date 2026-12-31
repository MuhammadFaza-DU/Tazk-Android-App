import 'dart:async';
import 'dart:ui' show AppLifecycleState, Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/database.dart';
import '../../data/models/enums.dart';
import '../../data/repositories/focus_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/habit_providers.dart';
import '../../providers/notification_provider.dart';
import '../../providers/repository_providers.dart';
import '../../providers/settings_providers.dart';

enum PomodoroSessionStatus { idle, running, paused }

List<Habit> availablePomodoroHabits({
  required Iterable<Habit> habits,
  required bool Function(Habit habit) isDueToday,
  required bool Function(int habitId) isCompletedToday,
}) {
  return habits
      .where(
        (habit) =>
            habit.hasProgress &&
            (habit.targetMinutes ?? 0) > 0 &&
            isDueToday(habit) &&
            !isCompletedToday(habit.id),
      )
      .toList();
}

/// What a finished session is worth, in one sentence.
String focusMessage(AppLocalizations l10n, FinishedFocus finished) {
  final (:minutes, :habitName, :minutesLeft) = finished;
  if (habitName == null) return l10n.focusDoneFree(minutes);
  return minutesLeft > 0
      ? l10n.focusDonePartly(minutes, habitName, minutesLeft)
      : l10n.focusDoneHabit(minutes, habitName);
}

final pomodoroControllerProvider = ChangeNotifierProvider<PomodoroController>((
  ref,
) {
  final focus = ref.watch(focusRepositoryProvider);
  final notifications = ref.watch(notificationServiceProvider);

  return PomodoroController(
    loadSession: focus.load,
    saveSession: focus.save,
    finishSession: focus.finish,
    finishSessionWithXp: focus.finishWithXp,
    scheduleCompletionNotification: (session) {
      final english =
          ref.read(appSettingsProvider).valueOrNull?.language ==
          AppLanguage.english;
      final l10n = lookupAppLocalizations(Locale(english ? 'en' : 'id'));
      final habit = session.habit;
      final before = habit == null
          ? 0
          : ref
                    .read(habitRecordsProvider)
                    .valueOrNull?[habit.id]?[ref.read(currentDateProvider)]
                    ?.minutes ??
                0;
      final left = (habit?.targetMinutes ?? 0) - before - session.minutes;
      return notifications.scheduleFocusSessionComplete(
        title: l10n.sessionCompleteTitle,
        body: focusMessage(l10n, (
          minutes: session.minutes,
          habitName: habit?.name,
          minutesLeft: left < 0 ? 0 : left,
        )),
        scheduledDate: session.endsAt!,
      );
    },
    cancelCompletionNotification: notifications.cancelFocusSessionComplete,
    isFocusSessionNotificationEnabled: () =>
        ref.read(appSettingsProvider).valueOrNull?.notifyFocusSession ?? true,
    isInForeground: () =>
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused &&
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.hidden,
  );
});

class PomodoroController extends ChangeNotifier {
  PomodoroController({
    required this.loadSession,
    required this.saveSession,
    required this.finishSession,
    required this.scheduleCompletionNotification,
    required this.cancelCompletionNotification,
    DateTime Function()? now,
    this.isFocusSessionNotificationEnabled,
    this.isInForeground,
    this.canEarnHabitXp,
    this.finishSessionWithXp,
  }) : _now = now ?? DateTime.now;

  final Future<ActiveFocus?> Function() loadSession;
  final Future<void> Function(ActiveFocus? session) saveSession;
  final Future<FinishedFocus> Function(ActiveFocus session, DateTime endedAt)
  finishSession;

  /// Only called for a running session, so [ActiveFocus.endsAt] is set.
  final Future<void> Function(ActiveFocus session)
  scheduleCompletionNotification;
  final Future<void> Function() cancelCompletionNotification;

  /// The "Sesi fokus" setting. Null counts as on.
  final bool Function()? isFocusSessionNotificationEnabled;
  final bool Function()? isInForeground;

  /// Retained for source compatibility; a preview cannot prove an award.
  final Future<bool> Function(int, DateTime)? canEarnHabitXp;
  final Future<FocusReceipt> Function(ActiveFocus, DateTime)?
  finishSessionWithXp;
  final DateTime Function() _now;

  bool _isHabitMode = false;
  Habit? _selectedHabit;
  PomodoroSessionStatus _status = PomodoroSessionStatus.idle;
  int _durationMinutes = 25;
  Duration _remaining = const Duration(minutes: 25);
  DateTime? _endTime;
  Timer? _ticker;
  bool _disposed = false;
  int _completionSerial = 0;
  FinishedFocus? _lastFinished;
  int _lastHabitXp = 0;
  int get lastHabitXp => _lastHabitXp;
  late Future<void> _writes = Future.value();
  int _pendingFocusOperations = 0;
  int _dataGeneration = 0;
  bool _overwriting = false;

  // The timer is already idle while the final progress and XP are written.
  bool get blocksBackupRestore =>
      _disposed || _overwriting || !isEditable || _pendingFocusOperations != 0;

  Future<bool> runBackupRestore(Future<void> Function() overwrite) async {
    if (blocksBackupRestore) return false;
    _overwriting = true;
    try {
      await overwrite();
      // IDs in the replacement database can refer to different habits.
      _dataGeneration++;
      _selectedHabit = null;
      return true;
    } finally {
      _overwriting = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _enqueueWrite(Future<void> Function() write) {
    _pendingFocusOperations++;
    return _writes = _writes.then((_) => write()).whenComplete(() {
      _pendingFocusOperations--;
    });
  }

  final ValueNotifier<Duration> remainingNotifier = ValueNotifier(
    const Duration(minutes: 25),
  );

  /// Set by the focus screen while it is open. It then tells the user that a
  /// session is over. Otherwise the shell does.
  bool isScreenOpen = false;

  bool get isHabitMode => _isHabitMode;
  Habit? get selectedHabit => _selectedHabit;
  PomodoroSessionStatus get status => _status;
  int get durationMinutes => _durationMinutes;
  Duration get sessionDuration => Duration(minutes: _durationMinutes);
  Duration get remaining => _remaining;
  bool get isEditable => _status == PomodoroSessionStatus.idle;
  bool get canStart =>
      !_overwriting && (!_isHabitMode || _selectedHabit != null);

  /// Goes up with every finished session.
  int get completionSerial => _completionSerial;

  /// What the last finished session added. Null when it could not be recorded.
  FinishedFocus? get lastFinished => _lastFinished;

  ActiveFocus? get _session => isEditable
      ? null
      : ActiveFocus(
          minutes: _durationMinutes,
          left: _remaining,
          endsAt: _endTime,
          habit: _selectedHabit,
        );

  /// Picks up the session that was in progress when the app was closed. One
  /// that ended in the meantime is recorded now.
  Future<void> restore() async {
    if (_overwriting || _disposed) return;
    _pendingFocusOperations++;
    try {
      final session = await loadSession();
      if (session == null || !isEditable || _disposed) return;
      _adopt(session);
      await catchUp();
    } catch (error) {
      debugPrint('PomodoroController: restore failed: $error');
    } finally {
      _pendingFocusOperations--;
    }
  }

  void _adopt(ActiveFocus session) {
    _isHabitMode = session.habit != null;
    _selectedHabit = session.habit;
    _durationMinutes = session.minutes;
    _setRemaining(session.left);
    _endTime = session.endsAt;
    if (session.endsAt == null) {
      _status = PomodoroSessionStatus.paused;
    } else {
      _status = PomodoroSessionStatus.running;
      _startTicker();
    }
    notifyListeners();
  }

  void setHabitMode(bool value) {
    if (!isEditable || _isHabitMode == value) return;
    _isHabitMode = value;
    if (!value) {
      _selectedHabit = null;
      setDurationMinutes(25, notify: false);
    }
    notifyListeners();
  }

  /// Sets the timer to what is left of the habit's target after [progress].
  void selectHabit(Habit? habit, {int progress = 0}) {
    if (!isEditable || _overwriting) return;
    _selectedHabit = habit;
    if (habit?.targetMinutes case final target?) {
      setDurationMinutes(
        target > progress ? target - progress : target,
        notify: false,
      );
    }
    notifyListeners();
  }

  void clearSelectedHabitIfUnavailable(List<Habit> availableHabits) {
    final selected = _selectedHabit;
    if (!isEditable || selected == null) return;
    if (availableHabits.any((habit) => habit.id == selected.id)) return;
    _selectedHabit = null;
    notifyListeners();
  }

  void setDurationMinutes(int minutes, {bool notify = true}) {
    if (!isEditable || minutes <= 0) return;
    _durationMinutes = minutes;
    _setRemaining(sessionDuration);
    if (notify) notifyListeners();
  }

  Future<void> start() async {
    if (_disposed || !isEditable || !canStart) return;
    _run(sessionDuration);
    await _sync();
  }

  Future<void> resume() async {
    if (_status != PomodoroSessionStatus.paused) return;
    _run(_remaining);
    await _sync();
  }

  void _run(Duration left) {
    _setRemaining(left);
    _endTime = _now().add(left);
    _status = PomodoroSessionStatus.running;
    _startTicker();
    notifyListeners();
  }

  Future<void> pause() async {
    final endTime = _endTime;
    if (_status != PomodoroSessionStatus.running || endTime == null) return;
    _ticker?.cancel();
    final left = endTime.difference(_now());
    _setRemaining(left.isNegative ? Duration.zero : left);
    _endTime = null;
    _status = PomodoroSessionStatus.paused;
    notifyListeners();
    await _sync();
  }

  /// Stops without recording anything. Returns a way to take that back, which
  /// goes on with the time that was left.
  Future<void> Function()? stop() {
    if (isEditable) return null;
    final running = _status == PomodoroSessionStatus.running;
    final left = running ? _endTime!.difference(_now()) : _remaining;
    final minutes = _durationMinutes;
    final habit = _selectedHabit;
    final generation = _dataGeneration;
    unawaited(_sync());
    _end();
    notifyListeners();
    return () async {
      if (!isEditable ||
          _disposed ||
          _overwriting ||
          generation != _dataGeneration) {
        return;
      }
      _adopt(
        ActiveFocus(
          minutes: minutes,
          left: left,
          endsAt: running ? _now().add(left) : null,
          habit: habit,
        ),
      );
      await _sync();
    };
  }

  void _end() {
    _ticker?.cancel();
    _endTime = null;
    _status = PomodoroSessionStatus.idle;
    _setRemaining(sessionDuration);
  }

  /// Reacts to the "Sesi fokus" setting. Its new value is passed along because
  /// the stored one may still be on its way.
  Future<void> onFocusSessionNotificationPrefChanged(bool enabled) =>
      _sync(notify: enabled);

  /// Stores the session and sets its notification to match, one change after
  /// the other, so a quick start and stop cannot leave a notification behind.
  Future<void> _sync({bool? notify}) => _enqueueWrite(() async {
    if (_overwriting) return;
    final session = _session;
    try {
      await saveSession(session);
    } catch (error) {
      debugPrint('PomodoroController: saving the session failed: $error');
    }
    final wanted = notify ?? isFocusSessionNotificationEnabled?.call() ?? true;
    try {
      if (session?.endsAt != null && wanted) {
        await scheduleCompletionNotification(session!);
      } else {
        await cancelCompletionNotification();
      }
    } catch (error) {
      debugPrint('PomodoroController: notification failed: $error');
    }
  });

  /// Brings the timer in line with the clock, and finishes a session whose
  /// time is up. Runs every second, and when the app comes back to the front.
  Future<void> catchUp() async {
    final endTime = _endTime;
    if (endTime == null) return;
    final left = endTime.difference(_now());
    if (left > Duration.zero) return _setRemaining(left);

    final session = _session!;
    final recording = _enqueueWrite(() => _record(session, endTime));
    _end();
    _selectedHabit = null;
    notifyListeners();
    await recording;
    if (_disposed) return;
    _completionSerial += 1;
    notifyListeners();
  }

  Future<void> _record(ActiveFocus session, DateTime endedAt) async {
    // Out of sight, the notification is how the user hears about it.
    if (isInForeground?.call() ?? true) {
      try {
        await cancelCompletionNotification();
      } catch (error) {
        debugPrint('PomodoroController: notification failed: $error');
      }
    }
    _lastHabitXp = 0;
    try {
      final record = finishSessionWithXp;
      if (record == null) {
        _lastFinished = await finishSession(session, endedAt);
      } else {
        final receipt = await record(session, endedAt);
        _lastFinished = receipt.finished;
        _lastHabitXp = receipt.habitXp;
      }
    } catch (error) {
      debugPrint('PomodoroController: recording failed: $error');
      _lastFinished = null;
    }
  }

  void _setRemaining(Duration value) {
    _remaining = value;
    remainingNotifier.value = value;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => catchUp());
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    remainingNotifier.dispose();
    super.dispose();
  }
}
