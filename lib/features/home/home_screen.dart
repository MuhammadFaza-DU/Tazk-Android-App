import 'dart:async';
import 'dart:math' as math;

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
import '../../core/widgets/app_card.dart';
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

/// Jarak kartu dan judul bagian ke tepi layar Home.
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
    final focus = ref.watch(pomodoroControllerProvider);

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
            _box(
              _LevelCard(
                profile: profile,
                streak: streak,
                onProfile: _openProfile,
              ),
              bottom: _sectionGap,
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
            _box(
              _HomeFocusCard(controller: focus, onOpen: _openPomodoro),
              top: _sectionGap,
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

    return Semantics(
      button: true,
      label: l10n.navProfile,
      child: InkWell(
        onTap: onProfile,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          key: const Key('home_level_card'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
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
                  Icon(Icons.chevron_right_rounded, color: colors.onPrimary),
                ],
              ),
              const SizedBox(height: 10),
              AnimatedXpProgress(
                value: needed == 0 ? 0 : xp / needed,
                level: level,
                height: 8,
                trackColor: colors.xpTrack,
                fillColor: colors.honey,
              ),
              InkWell(
                onTap: () => Navigator.of(context)
                    .push(AppPageRoute(builder: (_) => const StatsScreen())),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 4,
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
                      if (streakDays > 0)
                        Row(
                          key: const Key('home_streak_meta'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              color: colors.onPrimaryMuted,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.homeStreakDays(streakDays),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onPrimaryMuted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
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

class _HomeFocusCard extends StatelessWidget {
  const _HomeFocusCard({required this.controller, required this.onOpen});

  final PomodoroController controller;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final idle = controller.isEditable;
    final status = switch (controller.status) {
      PomodoroSessionStatus.idle => l10n.pomodoroStatusIdle,
      PomodoroSessionStatus.running => l10n.pomodoroStatusRunning,
      PomodoroSessionStatus.paused => l10n.pomodoroStatusPaused,
    };

    return AppCard(
      key: const Key('home_focus_card'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        key: const Key('home_focus_content'),
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomPaint(
            key: const Key('home_focus_clock'),
            size: const Size(48, 54),
            painter: _SproutClock(theme.brightness),
          ),
          const SizedBox(height: 6),
          ValueListenableBuilder<Duration>(
            valueListenable: controller.remainingNotifier,
            builder: (context, remaining, _) {
              final value = idle ? controller.sessionDuration : remaining;
              final minutes = value.inMinutes.toString().padLeft(2, '0');
              final seconds = value.inSeconds
                  .remainder(60)
                  .toString()
                  .padLeft(2, '0');
              return FittedBox(
                key: const Key('home_focus_timer'),
                fit: BoxFit.scaleDown,
                child: Text(
                  '$minutes:$seconds',
                  softWrap: false,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.ink,
                    fontSize: 40,
                    height: 1.2,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            status,
            key: const Key('home_focus_status'),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: 14),
          AppButton.primary(
            key: const Key('home_focus_action'),
            label: idle
                ? l10n.homeStartPomodoroButton
                : l10n.focusBackToSession,
            icon: idle ? Icons.play_arrow_rounded : Icons.open_in_new_rounded,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

/// Decorative dial only. The digital readout carries the actual session time.
class _SproutClock extends CustomPainter {
  const _SproutClock(this.brightness);

  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final dark = brightness == Brightness.dark;
    final rim = dark ? const Color(0xFFABC780) : const Color(0xFF879447);
    final edge = dark ? const Color(0xFF789D60) : const Color(0xFF596E39);
    const amber = Color(0xFFCB771D);
    const center = Offset(24, 32);
    final brush = Paint()..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.scale(size.width / 48, size.height / 54);
    canvas.drawPath(
      Path()
        ..moveTo(24, 12)
        ..cubicTo(17, 13, 12, 10, 11, 4)
        ..cubicTo(18, 3, 23, 5, 24, 12),
      brush..color = edge,
    );
    canvas.drawPath(
      Path()
        ..moveTo(24, 12)
        ..cubicTo(23, 4, 29, 0, 38, 1)
        ..cubicTo(37, 8, 32, 12, 24, 12),
      brush..color = rim,
    );
    canvas.drawCircle(const Offset(24, 33), 21, brush..color = edge);
    canvas.drawCircle(center, 21, brush..color = rim);
    canvas.drawCircle(center, 17.2, brush..color = const Color(0xFFFFF2D5));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 16.5),
      -math.pi / 2,
      math.pi * .61,
      false,
      brush
        ..color = const Color(0xFFF1AD3E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    brush
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF815531);
    // The hand occupies the first marker.
    for (var i = 1; i < 8; i++) {
      final angle = (i + .5) * math.pi / 4;
      canvas.drawCircle(
        center + Offset.fromDirection(angle, 12.5),
        1.15,
        brush,
      );
    }
    canvas.drawLine(
      center,
      const Offset(36, 36.3),
      brush
        ..strokeWidth = 2.6
        ..color = amber,
    );
    canvas.drawCircle(center, 3.5, brush);
    canvas.drawCircle(center, 2.3, brush..color = const Color(0xFFF6B646));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SproutClock oldDelegate) =>
      oldDelegate.brightness != brightness;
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
