import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/backup_file.dart';

export '../../data/models/backup_file.dart'
    show kMaxBackupBytes, ensureBackupSizeWithinLimit;

String ensureExportSizeWithinLimit(String json) {
  backupUtf8Length(json);
  return json;
}

/// Platform edge of the backup screen, kept behind an interface so the widget
/// tests never touch the OS share sheet or the file picker.
abstract class BackupIo {
  /// Writes [json] to a temp `.json` file and opens the OS share sheet.
  ///
  /// A successful handoff does not tell us whether the file was saved.
  Future<ShareResultStatus> shareJson(String json, String fileName);

  /// Picks a `.json` file and returns its text, or null if cancelled.
  Future<String?> pickJson();
}

class PlatformBackupIo implements BackupIo {
  const PlatformBackupIo();

  @override
  Future<ShareResultStatus> shareJson(String json, String fileName) async {
    ensureExportSizeWithinLimit(json);
    final dir = await getTemporaryDirectory();
    final folder = await dir.createTemp('tazk-');
    try {
      final file = File('${folder.path}/$fileName');
      await file.writeAsString(json, flush: true);
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/json')],
          fileNameOverrides: [fileName],
        ),
      );
      return result.status;
    } finally {
      // Android shares a separate copy managed by share_plus.
      try {
        await folder.delete(recursive: true);
      } on FileSystemException catch (error) {
        debugPrint('Backup cleanup failed: ${error.osError?.errorCode}');
      }
    }
  }

  @override
  Future<String?> pickJson() async {
    final typeGroup = XTypeGroup(
      label: 'JSON',
      extensions: const ['json'],
      mimeTypes: const ['application/json'],
      uniformTypeIdentifiers: const ['public.json'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) return null;
    ensureBackupSizeWithinLimit(await file.length());
    var bytes = 0;
    return utf8.decoder
        .bind(
          file.openRead().map((chunk) {
            bytes += chunk.length;
            ensureBackupSizeWithinLimit(bytes);
            return chunk;
          }),
        )
        .join();
  }
}
