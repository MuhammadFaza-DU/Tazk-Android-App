import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/focus_repository.dart';
import 'package:tazk/features/pomodoro/pomodoro_controller.dart';

/// A controller on a clock of its own, with what it stored and announced.
class _Focus {
  _Focus({
    this.stored,
    this.notify = true,
    this.foreground = true,
    this.failing = false,
  });

  DateTime now = DateTime(2026, 12, 28, 10);
  ActiveFocus? stored;
  bool notify;
  bool foreground;
  bool failing;
  final scheduled = <DateTime>[];
  int cancelled = 0;
  final finished = <(ActiveFocus, DateTime)>[];

  late final controller = PomodoroController(
    now: () => now,
    loadSession: () async => stored,
    saveSession: (session) async => stored = session,
    finishSession: (session, endedAt) async {
      if (failing) throw StateError('disk full');
      finished.add((session, endedAt));
      stored = null;
      return (
        minutes: session.minutes,
        habitName: session.habit?.name,
        minutesLeft: 0,
      );
    },
    scheduleCompletionNotification: (session) async =>
        scheduled.add(session.endsAt!),
    cancelCompletionNotification: () async => cancelled++,
    isFocusSessionNotificationEnabled: () => notify,
    isInForeground: () => foreground,
  );
}

void _run(_Focus focus, void Function(FakeAsync time) body) => fakeAsync((
  time,
) {
  body(time);
  focus.controller.dispose();
});

extension on FakeAsync {
  /// The clock moves on, with or without the timer noticing.
  void pass(_Focus focus, Duration duration, {bool asleep = false}) {
    focus.now = focus.now.add(duration);
    elapse(asleep ? const Duration(seconds: 1) : duration);
  }

  void wait(Future<void> future) {
    unawaited(future);
    flushMicrotasks();
  }
}

void main() {
  test('only habits with minutes, due today and not done, can be chosen', () {
    final timed = _habit(id: 1, target: 10);
    final untimed = _habit(id: 2);
    final done = _habit(id: 3, target: 20);
    final notDue = _habit(id: 4, target: 15);

    expect(
      availablePomodoroHabits(
        habits: [timed, untimed, done, notDue],
        isDueToday: (habit) => habit.id != notDue.id,
        isCompletedToday: (id) => id == done.id,
      ),
      [timed],
    );
  });

  test('a chosen habit sets the timer to what it still needs', () {
    final controller = _Focus().controller..setHabitMode(true);
    controller.selectHabit(_habit(id: 1, target: 30));
    expect(controller.remaining, const Duration(minutes: 30));
    controller.selectHabit(_habit(id: 1, target: 30), progress: 12);
    expect(controller.remaining, const Duration(minutes: 18));
    controller.dispose();
  });

  test('nothing can be changed while a session runs', () {
    final focus = _Focus();
    final controller = focus.controller;
    final first = _habit(id: 1, target: 10);
    _run(focus, (time) {
      controller
        ..setHabitMode(true)
        ..selectHabit(first);
      time.wait(controller.start());
      controller
        ..selectHabit(_habit(id: 2, target: 15))
        ..setHabitMode(false)
        ..setDurationMinutes(30);
      expect(controller.selectedHabit, first);
      expect(controller.isHabitMode, isTrue);
      expect(controller.durationMinutes, 10);
    });
  });

  test('ticks move the clock without rebuilding the screen', () {
    final focus = _Focus();
    _run(focus, (time) {
      focus.controller.setDurationMinutes(10);
      time.wait(focus.controller.start());
      var rebuilds = 0;
      focus.controller.addListener(() => rebuilds++);
      time.pass(focus, const Duration(seconds: 1));
      expect(
        focus.controller.remainingNotifier.value,
        const Duration(minutes: 9, seconds: 59),
      );
      expect(rebuilds, 0);
    });
  });

  test('pausing keeps the time that is left, and resuming counts from now', () {
    final focus = _Focus();
    final controller = focus.controller;
    _run(focus, (time) {
      controller.setDurationMinutes(10);
      time
        ..wait(controller.start())
        ..pass(focus, const Duration(minutes: 3))
        ..wait(controller.pause());
      expect(controller.status, PomodoroSessionStatus.paused);
      expect(controller.remaining, const Duration(minutes: 7));
      expect(focus.cancelled, 1);
      expect(focus.stored!.endsAt, isNull);
      expect(focus.stored!.left, const Duration(minutes: 7));

      time
        ..pass(focus, const Duration(hours: 2))
        ..wait(controller.resume());
      expect(
        focus.scheduled.last,
        focus.now.add(const Duration(minutes: 7)),
      );
    });
  });

  test('a session that ends while the app sleeps is recorded once, at the '
      'time it ended', () {
    final focus = _Focus();
    final controller = focus.controller;
    _run(focus, (time) {
      controller.setDurationMinutes(10);
      time.wait(controller.start());
      final end = focus.now.add(const Duration(minutes: 10));
      time
        ..pass(focus, const Duration(minutes: 9), asleep: true)
        ..flushMicrotasks();
      expect(controller.status, PomodoroSessionStatus.running);
      time.pass(focus, const Duration(hours: 1), asleep: true);
      time.wait(controller.catchUp());
      time.pass(focus, const Duration(seconds: 5));

      expect(controller.status, PomodoroSessionStatus.idle);
      expect(focus.finished.single.$2, end);
      expect(controller.completionSerial, 1);
      expect(controller.lastFinished!.minutes, 10);
      expect(controller.remaining, const Duration(minutes: 10));
    });
  });

  test('the notification stays when the session ends out of sight', () {
    for (final (foreground, cancelled) in [(true, 1), (false, 0)]) {
      final focus = _Focus(foreground: foreground);
      _run(focus, (time) {
        time
          ..wait(focus.controller.start())
          ..pass(focus, const Duration(minutes: 25));
        expect(focus.finished, hasLength(1));
        expect(focus.cancelled, cancelled);
      });
    }
  });

  test('a session that cannot be recorded still ends, and says so', () {
    final focus = _Focus(failing: true);
    _run(focus, (time) {
      time
        ..wait(focus.controller.start())
        ..pass(focus, const Duration(minutes: 25));
      expect(focus.controller.completionSerial, 1);
      expect(focus.controller.lastFinished, isNull);
      // Still stored, so the next start of the app tries again.
      expect(focus.stored, isNotNull);
    });
  });

  group('after the app was closed', () {
    ActiveFocus session(DateTime? endsAt, {Habit? habit}) => ActiveFocus(
      minutes: 25,
      left: const Duration(minutes: 11),
      endsAt: endsAt,
      habit: habit,
    );

    test('a session goes on', () {
      final habit = _habit(id: 7, target: 60);
      final focus = _Focus(
        stored: session(DateTime(2026, 12, 28, 10, 4), habit: habit),
      );
      _run(focus, (time) {
        time.wait(focus.controller.restore());
        expect(focus.controller.status, PomodoroSessionStatus.running);
        expect(focus.controller.remaining, const Duration(minutes: 4));
        expect(focus.controller.selectedHabit, habit);
        expect(focus.controller.durationMinutes, 25);
        time.pass(focus, const Duration(minutes: 4));
        expect(focus.finished, hasLength(1));
      });
    });

    test('one that ended meanwhile is recorded', () {
      final end = DateTime(2026, 12, 28, 8, 30);
      final focus = _Focus(stored: session(end));
      _run(focus, (time) {
        time.wait(focus.controller.restore());
        expect(focus.finished.single.$2, end);
        expect(focus.controller.completionSerial, 1);
      });
    });

    test('a paused one is still paused', () {
      final focus = _Focus(stored: session(null));
      _run(focus, (time) {
        time
          ..wait(focus.controller.restore())
          ..pass(focus, const Duration(hours: 1));
        expect(focus.controller.status, PomodoroSessionStatus.paused);
        expect(focus.controller.remaining, const Duration(minutes: 11));
      });
    });
  });

  test('stopping records nothing, and can be taken back', () {
    final focus = _Focus();
    final controller = focus.controller;
    _run(focus, (time) {
      time
        ..wait(controller.start())
        ..pass(focus, const Duration(minutes: 5));
      final takeBack = controller.stop()!;
      time.flushMicrotasks();
      expect(controller.status, PomodoroSessionStatus.idle);
      expect(controller.remaining, const Duration(minutes: 25));
      expect(focus.stored, isNull);

      time
        ..pass(focus, const Duration(seconds: 4))
        ..wait(takeBack());
      expect(controller.status, PomodoroSessionStatus.running);
      expect(controller.remaining, const Duration(minutes: 20));
      expect(focus.stored!.endsAt, focus.scheduled.last);
      expect(focus.finished, isEmpty);
    });
  });

  test('a quick start and stop leaves no notification behind', () {
    final focus = _Focus();
    _run(focus, (time) {
      unawaited(focus.controller.start());
      focus.controller.stop();
      time.flushMicrotasks();
      expect(focus.scheduled, isEmpty);
      expect(focus.cancelled, greaterThan(0));
      expect(focus.stored, isNull);
    });
  });

  test('the setting decides about the notification, not about the session', () {
    final focus = _Focus(notify: false);
    final controller = focus.controller;
    _run(focus, (time) {
      time.wait(controller.start());
      expect(focus.scheduled, isEmpty);
      expect(controller.status, PomodoroSessionStatus.running);

      time.wait(controller.onFocusSessionNotificationPrefChanged(true));
      expect(focus.scheduled, [focus.now.add(const Duration(minutes: 25))]);
      final before = focus.cancelled;
      time.wait(controller.onFocusSessionNotificationPrefChanged(false));
      expect(focus.cancelled, before + 1);

      time.pass(focus, const Duration(minutes: 25));
      expect(focus.finished, hasLength(1));
      time.wait(controller.onFocusSessionNotificationPrefChanged(true));
      expect(focus.scheduled, hasLength(1));
    });
  });
}

Habit _habit({required int id, int? target}) => Habit(
  id: id,
  name: 'Baca buku',
  frequency: HabitFrequency.daily,
  hasProgress: target != null,
  targetMinutes: target,
  isActive: true,
  createdAt: DateTime(2026, 7, 12),
);
