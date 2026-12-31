import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../l10n/app_localizations.dart';
import '../../notifications/notification_service.dart';
import '../../providers/repository_providers.dart';
import '../../providers/settings_providers.dart';
import '../pomodoro/pomodoro_controller.dart';
import 'settings_row.dart';

class SettingsLoadStatus extends ConsumerWidget {
  const SettingsLoadStatus({super.key, required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Text(loading ? l10n.widgetLoading : l10n.stateErrorTitle),
          ),
          if (!loading)
            AppButton.ghost(
              label: l10n.stateRetryAction,
              onPressed: () => ref.invalidate(appSettingsProvider),
            ),
        ],
      ),
    );
  }
}

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    if (state.isLoading || state.hasError) {
      return AppScaffold(
        title: l10n.notificationsScreenTitle,
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [SettingsLoadStatus(loading: state.isLoading)],
        ),
      );
    }
    final settings = state.requireValue;
    final repo = ref.read(settingsRepositoryProvider);
    final reschedule = ref
        .read(dailyMaintenanceServiceProvider)
        .rescheduleAllReminders;
    final refreshStreak = ref
        .read(gamificationRepositoryProvider)
        .refreshStreakWarningNotification;

    Future<void> save(
      Future<void> Function() write, {
      Future<void> Function()? after,
    }) async {
      try {
        await write();
      } catch (error) {
        debugPrint(
          'Notification preference write failed: ${error.runtimeType}',
        );
        if (context.mounted) showAppSnackbar(context, l10n.settingsWriteFailed);
        return;
      }
      if (after == null) return;
      try {
        await NotificationService.checkReminderUpdates(after);
      } catch (error) {
        debugPrint('Reminder update failed: ${error.runtimeType}');
        if (context.mounted) {
          showAppSnackbar(context, l10n.settingsScheduleFailed);
        }
      }
    }

    return AppScaffold(
      title: l10n.notificationsScreenTitle,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SettingsSwitch(
                  title: l10n.notifTaskLabel,
                  subtitle: l10n.notifTaskSubtitle,
                  value: settings.notifyTasks,
                  onChanged: (value) => save(
                    () => repo.updateNotificationPref(notifyTasks: value),
                    after: reschedule,
                  ),
                ),
                SettingsSwitch(
                  title: l10n.notifHabitLabel,
                  subtitle: l10n.notifHabitSubtitle,
                  value: settings.notifyHabits,
                  onChanged: (value) => save(
                    () => repo.updateNotificationPref(notifyHabits: value),
                    after: reschedule,
                  ),
                ),
                SettingsSwitch(
                  title: l10n.notifStreakWarningLabel,
                  subtitle: l10n.notifStreakWarningSubtitle,
                  value: settings.notifyStreakWarning,
                  onChanged: (value) => save(
                    () =>
                        repo.updateNotificationPref(notifyStreakWarning: value),
                    after: () async {
                      await reschedule();
                      await refreshStreak();
                    },
                  ),
                ),
                SettingsSwitch(
                  title: l10n.notifFreezeLabel,
                  subtitle: l10n.notifFreezeSubtitle,
                  value: settings.notifyFreezeUsed,
                  onChanged: (value) => save(
                    () => repo.updateNotificationPref(notifyFreezeUsed: value),
                  ),
                ),
                SettingsSwitch(
                  title: l10n.notifFocusSessionLabel,
                  subtitle: l10n.notifFocusSessionSubtitle,
                  value: settings.notifyFocusSession,
                  onChanged: (value) async {
                    final timer = ref.read(pomodoroControllerProvider);
                    await save(
                      () => repo.updateNotificationPref(
                        notifyFocusSession: value,
                      ),
                      after: () =>
                          timer.onFocusSessionNotificationPrefChanged(value),
                    );
                  },
                  showDivider: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
