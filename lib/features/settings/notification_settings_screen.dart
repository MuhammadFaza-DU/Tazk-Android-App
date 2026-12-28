import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_switch.dart';
import '../../core/widgets/list_row.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/repository_providers.dart';
import '../../providers/settings_providers.dart';
import '../pomodoro/pomodoro_controller.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider).valueOrNull;
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(settingsRepositoryProvider);

    return AppScaffold(
      title: l10n.notificationsScreenTitle,
      body: ListView(
        padding: const EdgeInsets.all(20), // gutter board
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _ToggleRow(
                  title: l10n.notifTaskLabel,
                  subtitle: l10n.notifTaskSubtitle,
                  value: settings?.notifyTasks ?? true,
                  onChanged: (value) async {
                    await repo.updateNotificationPref(notifyTasks: value);
                    ref
                        .read(dailyMaintenanceServiceProvider)
                        .rescheduleAllReminders();
                  },
                ),
                _ToggleRow(
                  title: l10n.notifHabitLabel,
                  subtitle: l10n.notifHabitSubtitle,
                  value: settings?.notifyHabits ?? true,
                  onChanged: (value) async {
                    await repo.updateNotificationPref(notifyHabits: value);
                    ref
                        .read(dailyMaintenanceServiceProvider)
                        .rescheduleAllReminders();
                  },
                ),
                _ToggleRow(
                  title: l10n.notifStreakWarningLabel,
                  subtitle: l10n.notifStreakWarningSubtitle,
                  value: settings?.notifyStreakWarning ?? true,
                  onChanged: (value) async {
                    await repo.updateNotificationPref(
                      notifyStreakWarning: value,
                    );
                    ref
                        .read(dailyMaintenanceServiceProvider)
                        .rescheduleAllReminders();
                    ref
                        .read(gamificationRepositoryProvider)
                        .refreshStreakWarningNotification();
                  },
                ),
                _ToggleRow(
                  title: l10n.notifFreezeLabel,
                  subtitle: l10n.notifFreezeSubtitle,
                  value: settings?.notifyFreezeUsed ?? true,
                  onChanged: (value) =>
                      repo.updateNotificationPref(notifyFreezeUsed: value),
                ),
                // Channel ke-5 (board 21 "Sesi fokus selesai").
                _ToggleRow(
                  title: l10n.notifFocusSessionLabel,
                  subtitle: l10n.notifFocusSessionSubtitle,
                  value: settings?.notifyFocusSession ?? true,
                  onChanged: (value) async {
                    await repo.updateNotificationPref(
                      notifyFocusSession: value,
                    );
                    ref
                        .read(pomodoroControllerProvider)
                        .onFocusSessionNotificationPrefChanged(value);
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

/// Baris toggle bertema: `ListRow` + `Switch` (track `primary`, thumb
/// `onPrimary`). Seluruh baris bisa diketuk (tap target ≥48), setara perilaku
/// `SwitchListTile`.
class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.showDivider = true,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return ListRow(
      title: title,
      subtitle: subtitle,
      showDivider: showDivider,
      trailing: AppSwitch(
        value: value,
        onChanged: onChanged,
      ),
      onTap: () => onChanged(!value),
    );
  }
}