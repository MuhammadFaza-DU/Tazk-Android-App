import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// PRD 3.7: the mascot appears in every home-screen widget except the calendar.
///
/// The images are loaded by name from Kotlin, so a typo or a renamed file would
/// only show up as a blank spot on the launcher.
void main() {
  const layoutDir = 'android/app/src/main/res/layout';
  const kotlinDir = 'android/app/src/main/kotlin/com/tazk/tazk';
  String layout(String name) => File('$layoutDir/$name.xml').readAsStringSync();
  String kotlin(String name) => File('$kotlinDir/$name.kt').readAsStringSync();

  const mascots = {
    'widget_list': ('WidgetList', 'widget_mascot'),
    'widget_streak': ('TazkStreakWidgetProvider', 'streak_mascot'),
    'widget_money': ('TazkMoneyWidgetProvider', 'money_mascot'),
  };

  for (final MapEntry(key: name, value: (provider, id)) in mascots.entries) {
    test('$name has a mascot and its provider fills it', () {
      expect(layout(name), contains('android:id="@+id/$id"'));
      expect(
        kotlin(provider),
        matches(RegExp('setImageViewBitmap\\(\\s*R\\.id\\.$id\\b')),
      );
    });
  }

  test('the calendar widget has no mascot', () {
    expect(layout('widget_calendar_tasks_habits'), isNot(contains('mascot')));
  });

  test('an empty list shows a mascot before the text', () {
    final xml = layout('widget_list');
    final image = xml.indexOf('@+id/widget_empty_mascot');
    expect(image, isPositive);
    expect(xml.indexOf('@+id/widget_empty_text'), greaterThan(image));
    // With match_parent Android ignores maxHeight and the mascot fills the
    // widget.
    final tag = xml.substring(image, xml.indexOf('/>', image));
    expect(tag, contains('android:layout_height="wrap_content"'));
    expect(tag, contains('android:maxHeight="64dp"'));
    expect(kotlin('WidgetList'), contains('R.id.widget_empty_mascot'));
    expect(kotlin('TazkHabitsOnlyWidgetProvider'), contains('otter-water'));
    for (final name in ['TasksOnly', 'TasksHabits']) {
      expect(kotlin('Tazk${name}WidgetProvider'), contains('otter-sleep'));
    }
  });

  test('a streak of zero swaps the flame for the sleeping mascot', () {
    final source = kotlin('TazkStreakWidgetProvider');
    expect(source, contains('mascot/otter-flame'));
    expect(source, contains('mascot/otter-sleep'));
  });

  test('every image the widgets ask for is bundled', () {
    final names = <String>{};
    for (final file in Directory(kotlinDir).listSync().whereType<File>()) {
      names.addAll(
        RegExp(r'"(mascot/[a-z-]+)"')
            .allMatches(file.readAsStringSync())
            .map((match) => match[1]!),
      );
    }
    expect(names, hasLength(4));
    expect(File('pubspec.yaml').readAsStringSync(), contains('- assets/mascot/'));
    for (final name in names) {
      final image = File('assets/$name.webp');
      expect(image.existsSync(), isTrue, reason: name);
      // Android caps the pixels one widget update may carry.
      expect(image.lengthSync(), lessThan(40 * 1024), reason: name);
    }
  });

  test('mascots are skipped by screen readers', () {
    for (final name in mascots.keys) {
      final images = RegExp(r'<ImageView[^>]*mascot[^>]*>')
          .allMatches(layout(name))
          .map((match) => match[0]!);
      expect(images, isNotEmpty, reason: name);
      for (final image in images) {
        expect(image, contains('android:importantForAccessibility="no"'));
      }
    }
  });
}
