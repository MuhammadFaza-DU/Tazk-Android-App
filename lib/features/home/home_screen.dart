import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/motion/glide_items.dart';
import '../../core/motion/swap_text.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/day_label.dart';
import '../../core/widgets/animated_xp_progress.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/celebration_overlay.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/exact_alarm_banner.dart';
import '../../core/widgets/fit_line.dart';
import '../../core/widgets/notification_permission_banner.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/skeleton_list.dart';
import '../../data/database/database.dart';
import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/gamification_providers.dart';
import '../../providers/habit_providers.dart';
import '../../providers/task_providers.dart';
import '../../widgets/battery_optimization.dart';
import '../calendar/calendar_screen.dart';
import '../stats/stats_screen.dart';
import '../habits/habit_card.dart';
import '../habits/habit_form_screen.dart';
import '../pomodoro/pomodoro_controller.dart';
import '../pomodoro/pomodoro_screen.dart';
import '../profile/profile_screen.dart';
import '../tasks/swipeable_task.dart';
import '../tasks/task_card.dart';
import 'backup_reminder_card.dart';

/// Jarak konten ke tepi layar di board `01 Home` (kartu, judul section, dan
/// tombol CTA rata di 20dp).
const double _pagePadding = 20;

/// Jarak antar section (board: kartu level → "Tugas Hari Ini" → "Habits …").
const double _sectionGap = 24;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // PRD "Error States": if the corrupt database had to be reset, tell the
    // user plainly instead of letting their tasks silently vanish.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!databaseRecoveredFromCorruption.value) return;
      databaseRecoveredFromCorruption.value = false;
      showAppSnackbar(context, AppLocalizations.of(context)!.dbResetMessage);
    });
    // Asks once, only if Android is restricting this app: an idle app has its
    // background work deferred, which is what made widget taps look frozen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(maybePromptBatteryOptimization(context));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final streak = ref.watch(streakStateProvider).valueOrNull;
    final tasksAsync = ref.watch(todayTasksProvider);
    final habitsAsync = ref.watch(activeHabitsProvider);
    final today = ref.watch(currentDateProvider);
    final todayHabits = ref.watch(todayHabitsProvider);
    final habitRecords = ref.watch(habitRecordsProvider).valueOrNull;

    ref.listen(streakStateProvider, (previous, next) {
      final prevDays = previous?.valueOrNull?.currentStreak ?? 0;
      final nextDays = next.valueOrNull?.currentStreak ?? 0;
      final prevRank = prevDays > 0 ? streakRankForDays(prevDays) : null;
      final nextRank = nextDays > 0 ? streakRankForDays(nextDays) : null;
      if (prevRank != null &&
          nextRank != null &&
          nextRank.index > prevRank.index) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showRankCelebration(context, rankLabel: nextRank.label(context));
        });
      }
    });

    ref.listen(userProfileProvider, (previous, next) {
      final prevLevel = previous?.valueOrNull?.level ?? 0;
      final nextLevel = next.valueOrNull?.level ?? 0;
      // `prevLevel > 0` menolak emisi pertama (loading → data): level awal
      // bukan kenaikan, hanya status saat ini.
      if (prevLevel > 0 && nextLevel > prevLevel) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showLevelCelebration(
            context,
            level: nextLevel,
            title: l10n.levelLabel(nextLevel),
          );
        });
      }
    });

    final tasks = tasksAsync.valueOrNull ?? const <Task>[];
    final remainingTasks = tasks.where((task) => !task.isCompleted).length;
    final doneHabits = todayHabits
        .where((habit) => habitRecords?[habit.id]?[today]?.done ?? false)
        .length;

    final rawName = profile?.name.trim() ?? '';
    final displayName = rawName.isEmpty
        ? l10n.appTitle
        : rawName.split(RegExp(r'\s+')).first;
    final lateTasks =
        ref
            .watch(openTasksProvider)
            .valueOrNull
            ?.where((task) => task.date.isBefore(today) && !task.isCompleted)
            .toList() ??
        const <Task>[];
    final empty =
        tasksAsync.asData?.value.isEmpty == true &&
        habitsAsync.asData?.value.isEmpty == true &&
        lateTasks.isEmpty;
    final canStart = ref.watch(
      pomodoroControllerProvider.select((c) => c.isEditable),
    );
    bool done(Habit h) => habitRecords?[h.id]?[today]?.done ?? false;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            _box(
              _HomeHeader(
                name: displayName,
                today: today,
                onAvatarTap: _openProfile,
              ),
              top: 20,
              bottom: 16,
            ),
            if (!canStart)
              _box(
                AppButton.primary(
                  label: l10n.focusBackToSession,
                  onPressed: _openPomodoro,
                ),
                bottom: 12,
              ),
            if (empty)
              _box(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton.primary(
                      label: l10n.homeAddTask,
                      onPressed: () => openTaskForm(context),
                    ),
                    const SizedBox(height: 8),
                    AppButton.ghost(
                      label: l10n.homeAddHabit,
                      onPressed: _addHabit,
                    ),
                    const SizedBox(height: 12),
                    Text(l10n.homeNoTasksTitle, textAlign: TextAlign.center),
                  ],
                ),
              )
            else ...[
              if (lateTasks.isNotEmpty)
                _box(
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      '${l10n.tasksLate} (${lateTasks.length})',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: context.colors.danger),
                    ),
                    children: [
                      for (final task in lateTasks)
                        TaskCard(
                          key: ValueKey('late_${task.id}'),
                          task: task,
                          showDate: true,
                          canDuplicate: false,
                        ),
                    ],
                  ),
                  bottom: 8,
                ),
              _box(
                _TodayHeading(
                  title: l10n.homeTasksToday,
                  action: tasks.isNotEmpty
                      ? _CountLabel(l10n.homeTasksRemaining(remainingTasks))
                      : null,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              _tasks(tasksAsync, l10n),
              const SliverToBoxAdapter(child: SizedBox(height: _sectionGap)),
              _box(
                _TodayHeading(
                  title: l10n.homeHabitsToday,
                  action: todayHabits.isNotEmpty && habitRecords != null
                      ? _CountLabel(
                          l10n.homeHabitsProgress(
                            doneHabits,
                            todayHabits.length,
                          ),
                        )
                      : null,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              _habits(habitsAsync, [
                ...todayHabits.where((h) => !done(h)),
                ...todayHabits.where(done),
              ], l10n),
            ],
            if (canStart)
              _box(
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton.primary(
                    label: l10n.homeStartPomodoroButton,
                    onPressed: _openPomodoro,
                    height: 59,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    labelStyle: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontSize: 15),
                  ),
                ),
                top: _sectionGap,
                bottom: 24,
              ),
            _box(
              _LevelCard(
                profile: profile,
                streak: streak,
                onProfile: _openProfile,
              ),
              top: canStart ? 0 : 16,
              bottom: 12,
            ),
            _box(const NotificationPermissionBanner()),
            _box(const ExactAlarmBanner()),
            _box(const BackupReminderCard(), bottom: 16),
          ],
        ),
      ),
    );
  }

  /// Sliver ber-padding horizontal halaman (padding diterapkan sekali, seperti
  /// aturan `DESIGN.md` `Layout`).
  SliverPadding _pad(Widget sliver, {double top = 0, double bottom = 0}) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(_pagePadding, top, _pagePadding, bottom),
      sliver: sliver,
    );
  }

  SliverPadding _box(Widget child, {double top = 0, double bottom = 0}) {
    return _pad(
      SliverToBoxAdapter(child: child),
      top: top,
      bottom: bottom,
    );
  }

  Widget _list(List<GlideItem> items) => _pad(
    GlideItems(
      items: items,
      builder: (context, children) => SliverList.list(children: children),
    ),
  );

  GlideItem _item(Key key, Widget card) => GlideItem(
    key as LocalKey,
    Padding(padding: const EdgeInsets.only(bottom: 10), child: card),
  );

  Widget _error(AppLocalizations l10n, VoidCallback onRetry) => _box(
    ErrorState(
      title: l10n.stateErrorTitle,
      message: l10n.stateErrorMessage,
      retryLabel: l10n.stateRetryAction,
      onRetry: onRetry,
    ),
  );

  Widget _tasks(AsyncValue<List<Task>> tasksAsync, AppLocalizations l10n) =>
      tasksAsync.when(
        data: (tasks) => _list([
          if (tasks.isEmpty)
            _item(
              const ValueKey('empty'),
              EmptyState(
                mascot: 'otter-sleep',
                title: l10n.homeNoTasksTitle,
                message: l10n.homeNoTasksBody,
                action: AppButton.primary(
                  label: l10n.homeAddTask,
                  onPressed: () => openTaskForm(context),
                ),
              ),
            ),
          for (final task in [
            ...tasks.where((t) => !t.isCompleted),
            ...tasks.where((t) => t.isCompleted),
          ])
            _item(
              ValueKey('task-${task.id}'),
              SwipeableTask(
                task: task,
                child: TaskCard(
                  key: Key('home_task_card_${task.id}'),
                  task: task,
                  canDuplicate: false,
                ),
              ),
            ),
        ]),
        loading: () => _box(const SkeletonList()),
        error: (_, _) => _error(l10n, () => ref.invalidate(todayTasksProvider)),
      );

  Widget _habits(
    AsyncValue<List<Habit>> habitsAsync,
    List<Habit> todayHabits,
    AppLocalizations l10n,
  ) {
    final today = ref.watch(currentDateProvider);
    return switch ((habitsAsync, ref.watch(habitRecordsProvider))) {
      (AsyncError(), _) || (_, AsyncError()) => _error(l10n, () {
        ref.invalidate(activeHabitsProvider);
        ref.invalidate(habitRecordsProvider);
      }),
      (AsyncData(value: final habits), AsyncData()) => _list([
        if (todayHabits.isEmpty)
          _item(
            const ValueKey('empty'),
            EmptyState(
              mascot: 'otter-water',
              title: habits.isEmpty
                  ? l10n.homeNoActiveHabits
                  : l10n.habitsNoneTitle,
              message: habits.isEmpty
                  ? l10n.habitsEmptyBody
                  : l10n.habitsNoneOn(l10n.longDay(today)),
              action: habits.isEmpty
                  ? AppButton.primary(
                      label: l10n.homeAddHabit,
                      onPressed: _addHabit,
                    )
                  : null,
            ),
          ),
        for (final habit in todayHabits)
          _item(
            ValueKey('habit-${habit.id}'),
            HabitCard(
              key: Key('home_habit_card_${habit.id}'),
              habit: habit,
              date: today,
            ),
          ),
      ]),
      _ => _box(const SkeletonList(rows: 2)),
    };
  }

  void _addHabit() {
    Navigator.of(context)
        .push(AppPageRoute<void>(builder: (_) => const HabitFormScreen()));
  }

  void _openPomodoro() {
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => const PomodoroScreen()));
  }

  void _openProfile() {
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => const ProfileScreen()));
  }
}

/// Header board `01 Home`: sapaan + tanggal hari ini di kiri, avatar inisial di
/// kanan. Tidak ada ikon menu (DESIGN `Navigation`).
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.name,
    required this.today,
    required this.onAvatarTap,
  });

  final String name;
  final DateTime today;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.homeGreeting(name),
                  maxLines: 1,
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 28,
                    color: colors.ink,
                  ),
                ),
              ),
              Tooltip(
                message: l10n.navCalendar,
                child: InkWell(
                  onTap: () => Navigator.of(
                    context,
                  ).push(AppPageRoute(builder: (_) => const CalendarScreen())),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 20,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            DateFormat(
                              'EEEE, d MMMM',
                              l10n.localeName,
                            ).format(today),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _ProfileAvatar(initial: _initialOf(name), onTap: onAvatarTap),
      ],
    );
  }
}

/// Huruf pertama nama (rune-aware supaya emoji/karakter non-BMP tidak pecah).
String _initialOf(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed.characters.first.toUpperCase();
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.initial, required this.onTap});

  static const double diameter = 48;

  final String initial;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      button: true,
      label: l10n.navProfile,
      excludeSemantics: true,
      onTap: onTap,
      child: TouchSurface(
        radius: 24,
        child: Material(
          key: const Key('home_avatar'),
          color: colors.honeyContainer,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: diameter,
              height: diameter,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    initial,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu gamifikasi `01 Home` — latar `primary`, radius `xl` (24), padding 16.
/// Bukan kartu surface: dia satu-satunya bidang berwarna penuh di layar.
class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.profile,
    required this.streak,
    required this.onProfile,
  });
  final VoidCallback onProfile;

  final UserProfileData? profile;
  final StreakStateData? streak;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final level = profile?.level ?? 1;
    final xp = profile?.xp ?? 0;
    final needed = 100 * level;
    final streakDays = streak?.currentStreak ?? 0;
    final rankLabel = streakDays > 0
        ? streakRankForDays(streakDays).label(context)
        : null;

    final large = MediaQuery.textScalerOf(context).scale(14) > 19;
    return Semantics(
      button: true,
      label: l10n.navProfile,
      child: InkWell(
        onTap: onProfile,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          key: const Key('home_level_card'),
          padding: const EdgeInsets.all(16), // spacing.lg
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(24), // rounded.xl
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FitLine(
                      style: theme.textTheme.headlineLarge,
                      child: SwapText(
                        l10n.levelLabel(level),
                        softWrap: false,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (!large) Flexible(child: _StreakPill(days: streakDays)),
                  Icon(Icons.chevron_right_rounded, color: colors.onPrimary),
                ],
              ),
              if (large) _StreakPill(days: streakDays),
              const SizedBox(height: 10),
              AnimatedXpProgress(
                value: needed == 0 ? 0 : xp / needed,
                level: level,
                height: 8,
                trackColor: colors.xpTrack,
                fillColor: colors.honey,
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => Navigator.of(context)
                    .push(AppPageRoute(builder: (_) => const StatsScreen())),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Semantics(
                        container: true,
                        liveRegion: true,
                        child: SwapText(
                          rankLabel == null
                              ? l10n.homeXpProgress(xp, needed)
                              : l10n.homeXpMeta(xp, needed, rankLabel),
                          maxLines: null,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onPrimaryMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.insights_outlined,
                            color: colors.onPrimary,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.homeViewStats,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colors.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Streak pill `01 Home`: latar `honey`, label `on-honey`, ikon api 14.
class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      key: const Key('home_streak_pill'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: colors.honey,
        borderRadius: BorderRadius.circular(999), // rounded.pill
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 14,
            color: colors.onHoney,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: SwapText(
              l10n.homeStreakDays(days),
              maxLines: null,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onHoney,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayHeading extends StatelessWidget {
  const _TodayHeading({required this.title, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(14) <= 15 &&
        MediaQuery.sizeOf(context).width >= 390) {
      return SectionHeader(title: title, action: action);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
        ?action,
      ],
    );
  }
}

class _CountLabel extends StatelessWidget {
  const _CountLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => SwapText(
    text,
    maxLines: null,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: context.colors.inkMuted,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}
