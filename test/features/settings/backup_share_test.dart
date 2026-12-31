import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tazk/features/settings/backup_io.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const paths = MethodChannel('plugins.flutter.io/path_provider');
  const share = MethodChannel('dev.fluttercommunity.plus/share');

  for (final (raw, status) in [
    ('recipient', ShareResultStatus.success),
    ('', ShareResultStatus.dismissed),
    (
      'dev.fluttercommunity.plus/share/unavailable',
      ShareResultStatus.unavailable,
    ),
    (null, null),
  ]) {
    test('remove only this export after share ($status)', () async {
      final cache = await Directory.systemTemp.createTemp('tazk-test-');
      addTearDown(() => cache.delete(recursive: true));
      final other = await File('${cache.path}/keep').writeAsString('other');
      messenger.setMockMethodCallHandler(paths, (_) async => cache.path);
      addTearDown(() => messenger.setMockMethodCallHandler(paths, null));
      String? content;
      messenger.setMockMethodCallHandler(share, (call) async {
        final path = (call.arguments['paths'] as List).single as String;
        content = await File(path).readAsString();
        if (raw == null) throw PlatformException(code: 'unavailable');
        return raw;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(share, null));
      final result = const PlatformBackupIo().shareJson(
        '{"tasks":[]}',
        'backup.json',
      );
      if (status == null) {
        await expectLater(result, throwsA(isA<PlatformException>()));
      } else {
        expect(await result, status);
      }
      expect(content, '{"tasks":[]}');
      expect(await other.readAsString(), 'other');
      expect(await cache.list().length, 1);
    });
  }
}
