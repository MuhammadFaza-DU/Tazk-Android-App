import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/pill_segmented.dart';
import '../../data/database/database.dart';
import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/exact_alarm_permission_provider.dart';
import '../../providers/notification_permission_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/repository_providers.dart';
import '../../providers/settings_providers.dart';
import 'about_screen.dart';
import 'backup_screen.dart';
import 'battery_optimization_row.dart';
import 'categories_screen.dart';
import 'notification_settings_screen.dart';
import 'settings_row.dart';
import 'update_check_row.dart';

int reminderCount(AppSetting settings) {
  return [
    settings.notifyTasks,
    settings.notifyHabits,
    settings.notifyStreakWarning,
    settings.notifyFreezeUsed,
    settings.notifyFocusSession,
  ].where((enabled) => enabled).length;
}

/// Layar Pengaturan — fidelity board `design-export/08 Pengaturan.png`
/// (780×1482 px, dibagi 2 → frame 390dp).
///
/// Hasil ukur board:
/// - gutter kiri/kanan 20 (border kartu di x=39-40 px), radius kartu `md`,
///   satu kartu per grup berisi baris berdivider;
/// - label grup `ink-muted` 13/w600, rata tepi kartu, 16 di atas
///   kartu, 24 dari kartu sebelumnya;
/// - tiap baris: petak ikon 30×30 `primary-container` radius 8 + ikon 18
///   `primary`, judul `body` 15, sub-judul `caption` 12 `ink-muted`, chevron
///   18 `ink-muted` di kanan;
/// - urutan grup: Pemberitahuan → Tampilan → Bahasa → Kategori → Data →
///   Lainnya (Data ditambahkan T10.2 bersama baris cadangkan/pulihkan).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appSettingsProvider);
    final settings = state.isLoading || state.hasError
        ? null
        : state.requireValue;
    final permission = ref.watch(notificationPermissionProvider);
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(settingsRepositoryProvider);
    final colors = context.colors;

    Future<void> saveSetting(Future<void> Function() save) async {
      try {
        await save();
      } catch (error) {
        debugPrint('settings preference write failed: $error');
        if (context.mounted) {
          showAppSnackbar(context, l10n.settingsWriteFailed);
        }
      }
    }

    final count = settings == null ? null : reminderCount(settings);
    final denied = permission.status == NotificationPermissionStatus.denied;
    final exact = ref.watch(exactAlarmProvider).status;

    void openNotificationSettings() {
      Navigator.of(
        context,
      ).push(AppPageRoute(builder: (_) => const NotificationSettingsScreen()));
    }

    return AppScaffold(
      title: l10n.settingsScreenTitle,
      body: ListView(
        padding: const EdgeInsets.all(20), // gutter board
        children: [
          // --- Pemberitahuan ---
          _SectionLabel(l10n.settingsNotifications),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (count == null)
                  SettingsLoadStatus(loading: state.isLoading)
                else
                  SettingsRow(
                    leading: const _IconTile(Icons.notifications_rounded),
                    title: l10n.settingsReminders,
                    subtitle: l10n.settingsReminderCount(count),
                    trailing: const _Chevron(),
                    onTap: openNotificationSettings,
                  ),
                SettingsRow(
                  leading: _IconTile(switch (permission.status) {
                    NotificationPermissionStatus.unknown =>
                      Icons.help_outline_rounded,
                    NotificationPermissionStatus.granted =>
                      Icons.notifications_active_rounded,
                    NotificationPermissionStatus.denied =>
                      Icons.notifications_off_rounded,
                  }, tint: denied ? colors.danger : null),
                  title: l10n.notifStatusLabel,
                  subtitle: switch (permission.status) {
                    NotificationPermissionStatus.unknown =>
                      l10n.settingsUnknown,
                    NotificationPermissionStatus.granted =>
                      l10n.notifStatusEnabled,
                    NotificationPermissionStatus.denied =>
                      (count ?? 0) > 0
                          ? l10n.settingsAndroidBlocked
                          : l10n.notifStatusDisabled,
                  },
                  trailing: const _Chevron(),
                  onTap: () async {
                    await ref
                        .read(notificationServiceProvider)
                        .openOsNotificationSettings();
                    // Re-query saat balik dari pengaturan sistem.
                    if (context.mounted) {
                      await ref
                          .read(notificationPermissionProvider.notifier)
                          .check();
                    }
                  },
                ),
                SettingsRow(
                  leading: _IconTile(
                    switch (exact) {
                      ExactAlarmStatus.unknown => Icons.help_outline_rounded,
                      ExactAlarmStatus.allowed => Icons.alarm_on_rounded,
                      ExactAlarmStatus.denied => Icons.alarm_off_rounded,
                    },
                    tint: exact == ExactAlarmStatus.denied
                        ? colors.danger
                        : null,
                  ),
                  title: l10n.exactAlarmSettingsTitle,
                  subtitle: switch (exact) {
                    ExactAlarmStatus.unknown => l10n.settingsUnknown,
                    ExactAlarmStatus.allowed => l10n.exactAlarmActive,
                    ExactAlarmStatus.denied => l10n.exactAlarmInactive,
                  },
                  trailing: const _Chevron(),
                  onTap: () async {
                    await ref
                        .read(notificationServiceProvider)
                        .requestExactAlarmPermission();
                    if (context.mounted) {
                      await ref.read(exactAlarmProvider.notifier).check();
                    }
                  },
                ),
                // Pengecualian optimasi baterai bisa diubah kapan saja. Dulu
                // hanya ditawarkan sekali saat app pertama dibuka, sehingga
                // penolakan di awal tidak bisa ditarik kembali.
                const BatteryOptimizationRow(showDivider: false),
              ],
            ),
          ),

          if (settings != null) ...[
            const SizedBox(height: 24), // spacing.xl — antar-grup
            _SectionLabel(l10n.settingsAppearance),
            AppCard(
              child: PillSegmented<AppThemeMode>(
                strong: true,
                segments: [
                  (AppThemeMode.light, l10n.themeLight),
                  (AppThemeMode.dark, l10n.themeDark),
                ],
                value: settings.themeMode,
                onChanged: (value) =>
                    saveSetting(() => repo.updateThemeMode(value)),
              ),
            ),

            const SizedBox(height: 24),
            _SectionLabel(l10n.settingsLanguage),
            AppCard(
              child: PillSegmented<AppLanguage>(
                strong: true,
                segments: [
                  (AppLanguage.indonesian, l10n.languageIndonesian),
                  (AppLanguage.english, l10n.languageEnglish),
                ],
                value: settings.language,
                onChanged: (value) =>
                    saveSetting(() => repo.updateLanguage(value)),
              ),
            ),
          ],
          const SizedBox(height: 24),
          _SectionLabel(l10n.settingsCategories),
          AppCard(
            padding: EdgeInsets.zero,
            child: SettingsRow(
              leading: const _IconTile(Icons.label_outline_rounded),
              title: l10n.manageCategoriesLabel,
              trailing: const _Chevron(),
              showDivider: false,
              onTap: () {
                Navigator.of(
                  context,
                ).push(AppPageRoute(builder: (_) => const CategoriesScreen()));
              },
            ),
          ),

          const SizedBox(height: 24),
          // Grup DATA (T10.2). Board `08` menampilkan baris Drive + baris ekspor;
          // Drive ditunda, jadi hanya satu baris `Cadangkan & pulihkan`.
          _SectionLabel(l10n.settingsData),
          AppCard(
            padding: EdgeInsets.zero,
            child: SettingsRow(
              leading: const _IconTile(Icons.save_alt_rounded),
              title: l10n.settingsBackupLabel,
              subtitle: l10n.settingsBackupSubtitle,
              trailing: const _Chevron(),
              showDivider: false,
              onTap: () {
                Navigator.of(context)
                    .push(AppPageRoute(builder: (_) => const BackupScreen()));
              },
            ),
          ),

          const SizedBox(height: 24),
          _SectionLabel(l10n.navMore),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                // T11.2: cek pembaruan manual (tanpa cek otomatis/banner, sesuai
                // keputusan owner). Ditambah di atas Tentang di grup LAINNYA.
                const UpdateCheckRow(),
                Divider(height: 1, thickness: 1, color: colors.border),
                SettingsRow(
                  leading: const _IconTile(Icons.info_outline_rounded),
                  title: l10n.settingsAbout,
                  trailing: const _Chevron(),
                  showDivider: false,
                  onTap: () {
                    Navigator.of(
                      context,
                    ).push(AppPageRoute(builder: (_) => const AboutScreen()));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Label grup: `label` (13/w600) warna `ink-muted`, rata tepi
/// kartu (tanpa inset), 16 di atas kartu berikutnya.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16), // spacing.lg
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: context.colors.inkMuted, letterSpacing: 0.4),
        ),
      ),
    );
  }
}

/// Petak ikon baris: 30×30 `primary-container` radius 8, ikon 18 `primary`
/// (atau `danger` saat status mati). Board mengukur 60×60 px @2x.
class _IconTile extends StatelessWidget {
  const _IconTile(this.icon, {this.tint});

  final IconData icon;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 18, color: tint ?? colors.primary),
    );
  }
}

/// Chevron kanan baris — 18 `ink-muted` (board: glyph 8×16 px @2x).
class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.chevron_right_rounded,
      size: 18,
      color: context.colors.inkMuted,
    );
  }
}
