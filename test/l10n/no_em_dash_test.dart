import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Bos reads an em dash as machine-written text, so none may reach the screen.
void main() {
  for (final path in ['lib/l10n/app_id.arb', 'lib/l10n/app_en.arb']) {
    test('$path has no em dash', () {
      final arb =
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      expect(
        [
          for (final MapEntry(:key, :value) in arb.entries)
            if (value is String && value.contains('\u2014')) key,
        ],
        isEmpty,
      );
    });
  }

  for (final folder in ['values', 'values-in']) {
    test('Android $folder strings have no em dash', () {
      final xml =
          File('android/app/src/main/res/$folder/strings.xml')
              .readAsStringSync();
      expect(xml.contains('\u2014'), isFalse);
    });
  }
}
