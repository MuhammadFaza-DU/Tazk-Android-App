import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../data/models/backup_file.dart';
import '../../data/repositories/backup_repository.dart'
    show ActiveFocusDuringRestore;
import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/home_widget_provider.dart';
import '../../providers/repository_providers.dart';
import '../pomodoro/pomodoro_controller.dart';
import 'backup_io.dart';

/// Key aksi ekspor, impor, dan konfirmasi timpa di dialog.
const Key backupExportButtonKey = ValueKey('backup-export');
const Key backupImportButtonKey = ValueKey('backup-import');
const Key backupConfirmActionKey = ValueKey('backup-confirm');

/// Cadangkan & pulihkan offline — satu file JSON, tanpa akun dan tanpa server.
///
/// Tidak ada board untuk layar ini (brief T10.2); bentuknya mengikuti token
/// `DESIGN.md` dan konvensi yang sudah ada: `AppScaffold` + gutter 20, satu
/// `AppCard` berisi catatan, lalu dua aksi setinggi 48. Google Drive sengaja
/// ditunda, jadi barisnya tidak dibuat dan keterbatasannya dinyatakan apa adanya.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key, this.io = const PlatformBackupIo()});

  /// Titik sentuh platform; test menyuntikkan pengganti.
  final BackupIo io;

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  /// Mencegah dua aksi berjalan bersamaan (berbagi & impor sama-sama modal).
  String? _status;
  bool get _busy => _status != null;

  /// Nama file memakai jam lokal, tanpa locale data: `tazk-backup-20261102-0930`.
  static String fileNameFor(DateTime now) {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'tazk-backup-${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}.json';
  }

  Future<void> _export() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(settingsRepositoryProvider);
    setState(() => _status = l10n.backupPreparing);
    var sharing = false;
    try {
      final json = ensureExportSizeWithinLimit(
        await ref.read(backupRepositoryProvider).exportBackupJson(),
      );
      if (!mounted) return;
      sharing = true;
      final shared = await widget.io.shareJson(
        json,
        fileNameFor(DateTime.now()),
      );
      switch (shared) {
        case ShareResultStatus.unavailable:
          if (mounted) showAppSnackbar(context, l10n.backupShareUnknown);
          return;
        case ShareResultStatus.dismissed:
          return;
        case ShareResultStatus.success:
          break;
      }
      try {
        await settings.remindBackupIn(backupReminderInterval);
      } catch (error) {
        debugPrint('Backup reminder failed: ${error.runtimeType}');
        if (mounted) showAppSnackbar(context, l10n.backupReminderFailed);
        return;
      }
      if (!mounted) return;
      showAppSnackbar(context, l10n.backupExportDone);
    } on BackupException catch (error) {
      debugPrint('BackupScreen: export rejected: ${error.message}');
      if (!mounted) return;
      showAppSnackbar(
        context,
        error.failure == BackupFailure.tooLarge
            ? l10n.backupExportTooLarge
            : l10n.backupExportFailed,
      );
    } catch (error) {
      debugPrint('BackupScreen: export failed: ${error.runtimeType}');
      if (!mounted) return;
      showAppSnackbar(
        context,
        sharing && error is! FileSystemException
            ? l10n.backupShareFailed
            : l10n.backupExportFailed,
      );
    } finally {
      if (mounted) setState(() => _status = null);
    }
  }

  Future<void> _import() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final focus = ref.read(pomodoroControllerProvider);
    if (focus.blocksBackupRestore) {
      showAppSnackbar(context, l10n.backupFocusActive);
      return;
    }
    setState(() => _status = l10n.backupChecking);
    var reading = true;
    try {
      final picked = await widget.io.pickJson();
      if (picked == null || !mounted) return;
      reading = false;
      final backup = ref.read(backupRepositoryProvider);
      if (focus.blocksBackupRestore || await backup.hasStoredFocus()) {
        throw const ActiveFocusDuringRestore();
      }
      if (!mounted) return;
      final prepared = backup.prepareImport(picked);
      final inspection = prepared.inspection;
      final dropsMoney = await backup.wouldDropMoney(inspection);
      if (!mounted) return;
      if (focus.blocksBackupRestore) throw const ActiveFocusDuringRestore();
      final confirmed = await _confirmOverwrite(
        dropsMoney: dropsMoney,
        inspection: inspection,
      );
      if (confirmed != true || !mounted) return;

      final maintenance = ref.read(dailyMaintenanceServiceProvider);
      final widgets = ref.read(homeWidgetServiceProvider);
      setState(() => _status = l10n.backupRestoring);
      if (!await focus.runBackupRestore(prepared.restore)) {
        throw const ActiveFocusDuringRestore();
      }
      await _refreshAfterRestore({
        'reminders': maintenance.rescheduleAfterRestore,
        'widgets': widgets.refreshAfterRestore,
      });
    } on ActiveFocusDuringRestore {
      if (mounted) showAppSnackbar(context, l10n.backupFocusActive);
    } on BackupException catch (error) {
      debugPrint('BackupScreen: rejected backup: ${error.message}');
      if (!mounted) return;
      showAppSnackbar(context, switch (error.failure) {
        BackupFailure.tooLarge => l10n.backupTooLarge,
        BackupFailure.version => l10n.backupWrongVersion,
        BackupFailure.format => l10n.backupWrongFormat,
        BackupFailure.storage => l10n.backupStorageFailed,
        BackupFailure.corrupt => l10n.backupImportInvalid,
      });
    } on FormatException catch (error) {
      // File yang bukan UTF-8 gagal saat dibaca, sebelum sempat divalidasi.
      debugPrint('BackupScreen: unreadable backup: ${error.runtimeType}');
      if (!mounted) return;
      showAppSnackbar(context, l10n.backupWrongFormat);
    } catch (error) {
      debugPrint('BackupScreen: import failed: ${error.runtimeType}');
      if (!mounted) return;
      showAppSnackbar(
        context,
        reading ? l10n.backupReadFailed : l10n.backupStorageFailed,
      );
    } finally {
      if (mounted) setState(() => _status = null);
    }
  }

  Future<bool?> _confirmOverwrite({
    required bool dropsMoney,
    required BackupInspection inspection,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final date = inspection.exportedAt;
    final created = date == null
        ? l10n.backupNoDate
        : l10n.backupCreated(
            MaterialLocalizations.of(context).formatFullDate(date.toLocal()),
          );
    return showAppDialog<bool>(
      context,
      title: l10n.backupConfirmTitle,
      content: SingleChildScrollView(
        child: Text(
          '${l10n.backupConfirmBody}\n\n'
          '$created\n${l10n.backupVersion(kBackupVersion)}\n'
          '${l10n.backupSummary(inspection.taskCount, inspection.habitCount, inspection.moneyCount)}'
          '${dropsMoney ? '\n\n${l10n.backupConfirmDropsMoney}' : ''}',
        ),
      ),
      actions: [
        AppButton.ghost(
          label: l10n.cancelButton,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton.danger(
          key: backupConfirmActionKey,
          label: l10n.backupConfirmAction,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }

  /// Retry failed side effects only. The restore has already committed.
  Future<void> _refreshAfterRestore(
    Map<String, Future<void> Function()> pending, {
    bool retry = false,
  }) async {
    if (mounted) {
      setState(() => _status = AppLocalizations.of(context)!.backupRefreshing);
    }
    final failed = <String, Future<void> Function()>{};
    for (final entry in pending.entries) {
      try {
        await entry.value();
      } catch (error) {
        debugPrint(
          'BackupScreen: refresh ${entry.key} failed: ${error.runtimeType}',
        );
        failed[entry.key] = entry.value;
      }
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    showAppSnackbar(
      context,
      failed.isNotEmpty
          ? l10n.backupRefreshFailed
          : retry
          ? l10n.backupRefreshRecovered
          : l10n.backupImportDone,
      actionLabel: failed.isEmpty ? null : l10n.backupRetry,
      onAction: failed.isEmpty
          ? null
          : () async {
              if (!mounted || _busy) return;
              try {
                await _refreshAfterRestore(failed, retry: true);
              } finally {
                if (mounted) setState(() => _status = null);
              }
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.backupScreenTitle,
      body: ListView(
        padding: const EdgeInsets.all(20), // gutter board
        children: [
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.backupLocalNote,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AppButton.primary(
            key: backupExportButtonKey,
            label: l10n.backupExportAction,
            icon: Icons.ios_share_rounded,
            expanded: true,
            onPressed: _busy ? null : _export,
          ),
          const SizedBox(height: 12),
          AppButton.secondary(
            key: backupImportButtonKey,
            label: l10n.backupImportAction,
            icon: Icons.restore_rounded,
            expanded: true,
            onPressed: _busy ? null : _import,
          ),

          const SizedBox(height: 16),
          if (_status case final status?)
            Semantics(liveRegion: true, child: Text(status)),
          Text(
            l10n.backupDriveDeferred,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.inkMuted),
          ),
        ],
      ),
    );
  }
}
