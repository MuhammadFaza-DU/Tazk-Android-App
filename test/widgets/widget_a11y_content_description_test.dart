import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Widget rows inflate through RemoteViews, so TalkBack has no layout content to
// infer meaning from. The row is one target, so it says everything at once: the
// title, the time, and what the next tap will do.
void main() {
  final factory = File(
    'android/app/src/main/kotlin/com/tazk/tazk/TazkRemoteViewsFactory.kt',
  ).readAsStringSync();
  final strings = File(
    'android/app/src/main/res/values/strings.xml',
  ).readAsStringSync();

  test('the row says its title, time, and action', () {
    expect(
      factory,
      matches(RegExp(r'setContentDescription\(\s*R\.id\.item_root\b')),
    );
    expect(factory, contains('listOfNotNull(row.title, time.ifEmpty { null }, action)'));
  });

  test('check label maps the done state to mark done vs mark undone', () {
    expect(factory, contains('R.string.widget_mark_done'));
    expect(factory, contains('R.string.widget_mark_undone'));
  });

  test('widget_mark_done and widget_mark_undone strings are defined', () {
    expect(strings, contains('name="widget_mark_done"'));
    expect(strings, contains('name="widget_mark_undone"'));
    expect(strings, contains('Mark done'));
    expect(strings, contains('Mark not done'));

    final indonesian = File(
      'android/app/src/main/res/values-in/strings.xml',
    ).readAsStringSync();
    expect(indonesian, contains('Tandai selesai'));
    expect(indonesian, contains('Tandai belum selesai'));
  });
}