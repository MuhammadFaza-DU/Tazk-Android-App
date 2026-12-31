import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_shell.dart';

import '../support/app_harness.dart';

void main() {
  testWidgets('all five tab labels fit at 320dp and 200%', (tester) async {
    final app = await AppHarness.pump(
      tester,
      const AppShell(),
      size: const Size(320, 640),
      textScale: 2,
      reduceMotion: true,
    );
    for (final key in [...List.generate(4, shellTabItemKey), shellTabMoreKey]) {
      final tab = find.byKey(key);
      final label = find.descendant(of: tab, matching: find.byType(Text));
      final text = find.descendant(of: label, matching: find.byType(RichText));
      expect(
        tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
        isFalse,
      );
      expect(
        tester
            .getSize(find.descendant(of: tab, matching: find.byType(InkWell)))
            .shortestSide,
        greaterThanOrEqualTo(48),
      );
      await app.tap(tab);
      expect(tester.takeException(), isNull);
    }
    expect(find.text('Kalender').hitTestable(), findsOneWidget);
    await app.close();
  });
}
