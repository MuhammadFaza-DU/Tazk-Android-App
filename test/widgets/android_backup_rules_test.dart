import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _domains = [
  'root',
  'file',
  'database',
  'sharedpref',
  'external',
  'device_root',
  'device_file',
  'device_database',
  'device_sharedpref',
];

void _expectExcludesEverything(String rules) {
  expect(rules, isNot(contains('<include')));
  for (final domain in _domains) {
    expect(rules, contains('<exclude domain="$domain" path="."/>'));
  }
}

/// Tazk promises that data never leaves the phone, so Android must not copy it
/// to the user's Google account.
void main() {
  String read(String path) =>
      File('android/app/src/main/$path').readAsStringSync();

  test('the manifest points at both sets of backup rules', () {
    final manifest = read('AndroidManifest.xml');
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
  });

  test('Android 12+ keeps data out of the cloud but allows phone transfers',
      () {
    final rules = read('res/xml/data_extraction_rules.xml');
    final cloud = RegExp(
      '<cloud-backup>(.*)</cloud-backup>',
      dotAll: true,
    ).firstMatch(rules)!.group(1)!;
    _expectExcludesEverything(cloud);
    expect(rules, isNot(contains('<device-transfer')));
  });

  test('Android 11 and lower keeps data out of the cloud', () {
    _expectExcludesEverything(read('res/xml/backup_rules.xml'));
  });
}