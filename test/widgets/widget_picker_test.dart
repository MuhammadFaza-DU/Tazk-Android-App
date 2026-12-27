import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// What the launcher's widget picker shows. Without a label every widget is
/// called "Tazk", and without a preview image the picker draws a blank card.
void main() {
  const res = 'android/app/src/main/res';
  const names = {
    'tasks_habits': ('Tasks & Habits', 'Tasks & Habits'),
    'tasks_only': ('Tasks', 'Tasks'),
    'habits_only': ('Habits', 'Habits'),
    'streak': ('Streak', 'Streak'),
    'calendar_tasks_habits': (
      'Calendar, Tasks & Habits',
      'Kalender, Tasks & Habits',
    ),
    'money': ('Quick Money', 'Catat Uang'),
  };

  final manifest =
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

  Map<String, String> strings(String folder) => {
        for (final match
            in RegExp(r'<string name="(\w+)">(.*?)</string>', dotAll: true)
                .allMatches(
                    File('$res/$folder/strings.xml').readAsStringSync()))
          match[1]!: match[2]!.replaceAll('&amp;', '&'),
      };

  test('the list above covers every widget in the manifest', () {
    final declared = RegExp(r'@xml/tazk_(\w+)_widget_info')
        .allMatches(manifest)
        .map((match) => match[1]);
    expect(declared.toSet(), names.keys.toSet());
  });

  // Shown until the app pushes text in the language chosen inside Tazk.
  test('widget layouts take their wording from string resources', () {
    const neutral = {'TASKS', 'HABITS', '-', '&#8249;', '&#8250;'};
    for (final layout in Directory('$res/layout').listSync().cast<File>()) {
      if (!layout.path.contains('widget_')) continue;
      final hardcoded = RegExp(r'android:text="([^"]*)"')
          .allMatches(layout.readAsStringSync())
          .map((match) => match[1]!)
          .where((text) => !text.startsWith('@') && !neutral.contains(text));
      expect(hardcoded, isEmpty, reason: layout.path);
    }
  });

  for (final MapEntry(key: widget, value: (english, indonesian))
      in names.entries) {
    test('$widget has its own name in both languages', () {
      final receiver = RegExp(r'<receiver.*?</receiver>', dotAll: true)
          .allMatches(manifest)
          .map((match) => match[0]!)
          .singleWhere((r) => r.contains('@xml/tazk_${widget}_widget_info'));
      expect(receiver, contains('android:label="@string/widget_${widget}_name"'));
      expect(strings('values')['widget_${widget}_name'], english);
      expect(strings('values-in')['widget_${widget}_name'], indonesian);
    });

    test('$widget has a description and a preview per language and theme', () {
      final info =
          File('$res/xml/tazk_${widget}_widget_info.xml').readAsStringSync();
      expect(
        info,
        contains('android:description="@string/widget_${widget}_description"'),
      );
      expect(strings('values'), contains('widget_${widget}_description'));
      expect(strings('values-in'), contains('widget_${widget}_description'));

      expect(
        info,
        contains('android:previewImage="@drawable/widget_preview_$widget"'),
      );
      for (final folder in [
        'drawable-nodpi',
        'drawable-night-nodpi',
        'drawable-in-nodpi',
        'drawable-in-night-nodpi',
      ]) {
        expect(
          File('$res/$folder/widget_preview_$widget.webp').existsSync(),
          isTrue,
          reason: folder,
        );
      }
    });
  }
}