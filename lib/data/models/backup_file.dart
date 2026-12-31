/// Version of the backup envelope written by `BackupRepository`.
///
/// Bump this only when the row shapes change in a way older readers cannot
/// understand; import rejects every value except the one below.
const int kBackupVersion = 1;
const int kMaxBackupBytes = 10 * 1024 * 1024;

enum BackupFailure { tooLarge, format, version, corrupt, storage }

void ensureBackupSizeWithinLimit(int bytes) {
  if (bytes > kMaxBackupBytes) {
    throw const BackupException(
      'Backup exceeds size limit.',
      BackupFailure.tooLarge,
    );
  }
}

/// Count bytes without allocating another copy of a potentially large file.
int backupUtf8Length(String text) {
  ensureBackupSizeWithinLimit(text.length);
  var bytes = 0;
  for (final rune in text.runes) {
    bytes += rune < 128
        ? 1
        : rune < 2048
        ? 2
        : rune < 65536
        ? 3
        : 4;
    ensureBackupSizeWithinLimit(bytes);
  }
  return bytes;
}

/// A backup that cannot be read or restored: unknown format, unsupported
/// version, checksum mismatch, or a row that fails to parse mid-restore.
///
/// A restore that throws this never leaves the database half-written — the
/// rows that were already inserted are rolled back.
class BackupException implements Exception {
  const BackupException(this.message, [this.failure = BackupFailure.corrupt]);

  final String message;
  final BackupFailure failure;

  @override
  String toString() => 'BackupException: $message';
}

class BackupInspection {
  const BackupInspection({
    required this.taskCount,
    required this.habitCount,
    required this.moneyCount,
    required this.exportedAt,
    required this.legacyMoney,
  });

  final int taskCount;
  final int habitCount;
  final int moneyCount;
  final DateTime? exportedAt;
  final bool legacyMoney;
}
