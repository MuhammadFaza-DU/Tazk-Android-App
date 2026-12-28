import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page_route.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/backup_reminder_provider.dart';
import '../../providers/repository_providers.dart';
import '../settings/backup_screen.dart';

/// Suggests a backup once 30 days pass without one. The data lives only on this
/// phone, so nothing else would bring it back.
class BackupReminderCard extends ConsumerWidget {
  const BackupReminderCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(backupReminderDueProvider);
    return AnimatedSize(
      duration: context.motion(AppMotion.base),
      curve: AppMotion.easeStandard,
      alignment: Alignment.topCenter,
      child: due ? const _Card() : const SizedBox(width: double.infinity),
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                l10n.backupReminderMessage,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.colors.ink),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                AppButton.ghost(
                  label: l10n.backupReminderLater,
                  onPressed: () => ref
                      .read(settingsRepositoryProvider)
                      .remindBackupIn(backupReminderSnooze),
                ),
                AppButton.ghost(
                  label: l10n.backupReminderAction,
                  onPressed: () => Navigator.of(context)
                      .push(AppPageRoute(builder: (_) => const BackupScreen())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
