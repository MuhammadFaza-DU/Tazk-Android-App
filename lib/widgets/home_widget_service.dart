import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import '../core/theme/money_palette.dart';
import '../core/utils/day_label.dart';
import '../core/utils/money_labels.dart';
import '../data/database/database.dart';
import '../data/models/enums.dart';
import '../data/repositories/money_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../l10n/app_localizations.dart';
import 'widget_day.dart';
import 'widget_push_gate.dart';

/// Pushes today's tasks/habits and current streak into Android homescreen widgets.
class HomeWidgetService {
  HomeWidgetService(this._db, this._settings, {WidgetPushGate? gate})
    : _gate = gate ?? WidgetPushGate();

  final AppDatabase _db;
  final SettingsRepository _settings;
  final WidgetPushGate _gate;

  /// Number of times [_pushAll] has actually run. Incremented at the start of
  /// every real push, so it counts pushes — not callers of [refreshAll].
  @visibleForTesting
  int debugPushCount = 0;

  /// The most rows one widget receives.
  static const maxRows = 100;

  /// The day the calendar widget stays on, or null for today. Only a tap on a
  /// widget sets it: opening the app brings the calendar back to today.
  DateTime? calendarDay;

  static const tasksHabitsProviderName = 'TazkTasksHabitsWidgetProvider';
  static const tasksOnlyProviderName = 'TazkTasksOnlyWidgetProvider';
  static const habitsOnlyProviderName = 'TazkHabitsOnlyWidgetProvider';
  static const streakProviderName = 'TazkStreakWidgetProvider';
  static const calendarTasksHabitsProviderName =
      'TazkCalendarTasksHabitsWidgetProvider';
  static const moneyProviderName = 'TazkMoneyWidgetProvider';

  /// JSON read by `TazkMoneyWidgetProvider`.
  static const moneyDataKey = 'tazk_money_widget';

  /// The Kotlin package stays the same in every flavor, while the application
  /// id does not, so the class is addressed by its full name.
  static Future<void> _updateProvider(String className) async {
    final updated = await HomeWidget.updateWidget(
      qualifiedAndroidName: 'com.tazk.tazk.$className',
    );
    if (updated != true) throw StateError('Widget update not confirmed');
  }

  static Future<void> _save(String key, Object value) async {
    // Android returns the preferences commit result, including false on failure.
    if (await HomeWidget.saveWidgetData(key, value) != true) {
      throw StateError('Widget write not confirmed');
    }
  }

  Future<void>? _running;
  Future<void>? _queued;
  bool _isReading = false;
  bool _lastPushFailed = false;

  /// Ordinary edits are already saved even when the launcher is unavailable.
  /// A restore also offers to retry the launcher update separately.
  Future<void> refreshAfterRestore() async {
    await refreshAll();
    if (_lastPushFailed) throw StateError('Widget update failed');
  }

  /// Calls made before the running push reads the database share that push. A
  /// later one may follow a change it already missed, so it pushes again.
  Future<void> refreshAll() {
    final running = _running;
    if (running == null) {
      _isReading = false;
      return _running = _pushAll().whenComplete(() => _running = null);
    }
    if (!_isReading) return running;
    return _queued ??= running.then((_) {
      _queued = null;
      return refreshAll();
    });
  }

  Future<void> _pushAll() async {
    debugPushCount++;
    try {
      final mounted = await _gate.mountedProviders();
      _isReading = true;
      final now = DateTime.now();
      await _save('tazk_widget_day', int.parse(widgetDayKey(now)));
      final widgetSettings = await _settings.ensureSettings();
      await _save(
        'tazk_widget_dark',
        widgetSettings.themeMode == AppThemeMode.dark,
      );
      if (mounted.isNotEmpty) await _pushLabels(widgetSettings.language);
      await Future.wait([
        if (mounted.contains('tasksHabits') ||
            mounted.contains('tasksOnly') ||
            mounted.contains('habitsOnly'))
          _pushToday(),
        if (mounted.contains('streak')) _refreshStreak(),
        if (mounted.contains('calendar')) _pushCalendar(),
        if (mounted.contains('money')) _pushMoney(),
      ]);
      _lastPushFailed = false;
    } catch (error) {
      _lastPushFailed = true;
      debugPrint('HomeWidgetService: refreshAll failed: ${error.runtimeType}');
    }
  }

  /// Fixed widget text, read by `widgetText` on the Kotlin side.
  Future<void> _pushLabels(AppLanguage language) async {
    final l10n = await _l10n(language);
    for (final MapEntry(:key, :value) in {
      'loading': l10n.widgetLoading,
      'today_title': l10n.widgetTodayTitle,
      'tasks_title': l10n.widgetTasksTitle,
      'habits_title': l10n.widgetHabitsTitle,
      'mark_done': l10n.widgetMarkDone,
      'mark_undone': l10n.widgetMarkUndone,
      'previous_week': l10n.weekPrevious,
      'next_week': l10n.weekNext,
    }.entries) {
      await _save('tazk_widget_$key', value);
    }
  }

  /// Pushes the most used expense categories to the quick-add money widget.
  /// Never throws: the money entry is already saved when this runs.
  Future<void> refreshMoneyWidget() async {
    try {
      if ((await _gate.mountedProviders()).contains('money')) {
        await _pushMoney();
      }
    } catch (error) {
      debugPrint('HomeWidgetService: refreshMoneyWidget failed: $error');
    }
  }

  Future<void> _pushMoney() async {
    final settings = await _settings.ensureSettings();
    final l10n = await _l10n(settings.language);
    final palette = MoneyPalette.forTheme(
      dark: settings.themeMode == AppThemeMode.dark,
    );
    final categories = await MoneyRepository(_db).topExpenseCategories();
    await _save(
      moneyDataKey,
      jsonEncode({
        'title': l10n.moneyEntryTitle,
        'add': l10n.moneyAdd,
        'categories': [
          for (final category in categories)
            {
              'key': category.key,
              'name': moneyCategoryName(l10n, category),
              'label': l10n.moneyWidgetAdd(moneyCategoryName(l10n, category)),
              'icon': category.icon,
              'tint': palette.tint(category.color).toARGB32(),
            },
        ],
      }),
    );
    await _updateProvider(moneyProviderName);
  }

  /// Moves the calendar widget to [day].
  Future<void> showCalendarDay(DateTime day) async {
    calendarDay = dateOnly(day);
    try {
      await _pushCalendar();
    } catch (error) {
      debugPrint('HomeWidgetService: showCalendarDay failed: $error');
    }
  }

  static Future<AppLocalizations> _l10n(AppLanguage language) async {
    final locale = Locale(language == AppLanguage.english ? 'en' : 'id');
    // Day names are only there once this has run, and a widget tap has no app
    // around it to do so.
    await GlobalMaterialLocalizations.delegate.load(locale);
    return lookupAppLocalizations(locale);
  }

  Future<void> _pushToday() async {
    final day = (await _days(dateOnly(DateTime.now()), 1)).single;
    final l10n = await _l10n((await _settings.ensureSettings()).language);

    await _saveList(
      'today',
      l10n,
      day,
      empty: l10n.widgetNothingPlanned,
      hadAny: day.hasTasks || day.hasHabits,
    );
    await _saveList(
      'tasks',
      l10n,
      day,
      habits: false,
      empty: l10n.widgetTasksEmpty,
      hadAny: day.hasTasks,
    );
    await _saveList(
      'habits',
      l10n,
      day,
      tasks: false,
      empty: l10n.widgetHabitsEmpty,
      hadAny: day.hasHabits,
    );
    await _updateProvider(tasksHabitsProviderName);
    await _updateProvider(tasksOnlyProviderName);
    await _updateProvider(habitsOnlyProviderName);
  }

  Future<void> _pushCalendar() async {
    final today = dateOnly(DateTime.now());
    final selected = calendarDay ?? today;
    final week = await _days(mondayOf(selected), 7);
    final l10n = await _l10n((await _settings.ensureSettings()).language);
    final day = week.singleWhere((day) => day.day == selected);
    await _saveList(
      'calendar',
      l10n,
      day,
      empty: l10n.widgetNothingPlanned,
      hadAny: day.hasTasks || day.hasHabits,
      extra: {
        'days': [
          for (final cell in week)
            {
              'day': widgetDayKey(cell.day),
              'weekday': l10n.weekdayShort(cell.day.weekday),
              'title': l10n.longDay(cell.day),
              'label': cell.left > 0
                  ? l10n.calendarLeftOn(l10n.longDay(cell.day))
                  : l10n.longDay(cell.day),
              'left': cell.left > 0,
            },
        ],
      },
    );
    await _updateProvider(calendarTasksHabitsProviderName);
  }

  /// One list as a single value, so a widget never reads half of an update.
  Future<void> _saveList(
    String name,
    AppLocalizations l10n,
    WidgetDay day, {
    bool tasks = true,
    bool habits = true,
    required String empty,
    required bool hadAny,
    Map<String, Object?> extra = const {},
  }) async {
    final rows = [
      if (tasks)
        for (final task in day.tasks)
          {
            'kind': 'task',
            'id': task.id,
            'title': task.title,
            ..._time(task.time, l10n),
          },
      if (habits)
        for (final habit in day.habits)
          {
            'kind': 'habit',
            'id': habit.id,
            'title': habit.name,
            ..._time(habit.scheduledTime, l10n),
            // A habit cannot be ticked before its day.
            if (day.day.isAfter(DateTime.now())) 'locked': true,
          },
    ];
    await _save(
      'tazk_list_$name',
      jsonEncode({
        'day': widgetDayKey(day.day),
        'left': rows.isEmpty
            ? ''
            : rows.length > maxRows
            ? l10n.widgetMore(maxRows, rows.length)
            : l10n.widgetLeft(rows.length),
        if (rows.length > maxRows)
          'overflow': l10n.widgetMore(maxRows, rows.length),
        'empty': hadAny ? l10n.widgetAllDone : empty,
        'rows': rows.take(maxRows).toList(),
        ...extra,
      }),
    );
  }

  /// English follows the clock setting of the phone, which only Android knows
  /// while the app is closed, so it gets both.
  static Map<String, String> _time(DateTime? time, AppLocalizations l10n) =>
      switch (time) {
        null => const {},
        _ when l10n.localeName == 'id' => {
          'time': DateFormat('HH.mm').format(time),
        },
        _ => {
          'time': DateFormat('HH:mm').format(time),
          'time12': DateFormat('h:mm a').format(time),
        },
      };

  /// [count] days from [from] on.
  Future<List<WidgetDay>> _days(DateTime from, int count) async {
    final to = DateTime(from.year, from.month, from.day + count);
    final tasks =
        await (_db.select(_db.tasks)..where(
              (t) =>
                  t.date.isBiggerOrEqualValue(from) &
                  t.date.isSmallerThanValue(to),
            ))
            .get();
    final habits = await (_db.select(
      _db.habits,
    )..where((h) => h.isActive.equals(true))).get();
    final logs =
        await (_db.select(_db.habitLogs)..where(
              (l) =>
                  l.isCompleted.equals(true) &
                  l.date.isBiggerOrEqualValue(from) &
                  l.date.isSmallerThanValue(to),
            ))
            .get();
    final ticked = {for (final log in logs) (log.habitId, dateOnly(log.date))};
    return [
      for (var i = 0; i < count; i++)
        WidgetDay.of(
          DateTime(from.year, from.month, from.day + i),
          tasks: tasks,
          habits: habits,
          ticked: ticked,
        ),
    ];
  }

  Future<void> _refreshStreak() async {
    final state = await _db.select(_db.streakState).getSingleOrNull();
    final days = state?.currentStreak ?? 0;
    final settings = await _settings.ensureSettings();
    final l10n = await _l10n(settings.language);
    final rankLabel = days > 0
        ? _rankLabel(streakRankForDays(days), l10n)
        : '-';

    // PRD 3.7 + gap D2: streak widget must respect the app language, not
    // hardcode Indonesian. Push fully-localized strings for the launcher.
    final daysText = l10n.homeStreakDays(days);
    final activeText = l10n.widgetStreakActiveLabel;
    await _save('tazk_streak_days', days);
    await _save('tazk_streak_days_text', daysText);
    await _save('tazk_streak_rank', rankLabel);
    await _save('tazk_streak_active_text', activeText);
    await _updateProvider(streakProviderName);
  }

  String _rankLabel(StreakRank rank, AppLocalizations l10n) => switch (rank) {
    StreakRank.perintis => l10n.rankPerintis,
    StreakRank.petarung => l10n.rankPetarung,
    StreakRank.penakluk => l10n.rankPenakluk,
    StreakRank.sangAhli => l10n.rankSangAhli,
    StreakRank.sangMaster => l10n.rankSangMaster,
    StreakRank.legenda => l10n.rankLegenda,
  };
}
