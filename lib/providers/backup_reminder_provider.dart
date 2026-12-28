import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/settings_repository.dart';
import 'current_date_provider.dart';
import 'gamification_providers.dart';
import 'repository_providers.dart';
import 'settings_providers.dart';

final _hasUserDataProvider = StreamProvider<bool>((ref) {
  return ref.watch(backupRepositoryProvider).watchHasUserData();
});

/// Whether Home should suggest a backup today. False until everything it
/// depends on has loaded, so the card never flashes on startup.
final backupReminderDueProvider = Provider<bool>((ref) {
  final settings = ref.watch(appSettingsProvider).valueOrNull;
  final profile = ref.watch(userProfileProvider).valueOrNull;
  if (settings == null || profile == null) return false;

  final due =
      settings.backupRemindAt ?? profile.createdAt.add(backupReminderInterval);
  final dueDay = DateTime(due.year, due.month, due.day);
  if (ref.watch(currentDateProvider).isBefore(dueDay)) return false;
  return ref.watch(_hasUserDataProvider).valueOrNull ?? false;
});
