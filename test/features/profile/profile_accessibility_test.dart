import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/profile/profile_screen.dart';

import '../../support/app_harness.dart';

void main() {
  testWidgets(
    'full profile, freeze explanation and badge requirements at 200%',
    (tester) async {
      final name = 'Nama pengguna yang panjang sekali';
      final app = await AppHarness.pump(
        tester,
        const ProfileScreen(),
        size: const Size(320, 640),
        textScale: 2,
        dark: true,
        reduceMotion: true,
        seed: (db) async {
          await db
              .into(db.userProfile)
              .insert(
                UserProfileCompanion(
                  name: Value(name),
                  createdAt: Value(DateTime(2019, 12)),
                  level: const Value(100),
                ),
              );
          await db
              .into(db.streakState)
              .insert(
                const StreakStateCompanion(
                  freezeCount: Value(1),
                  currentStreak: Value(3),
                ),
              );
        },
      );
      expect(tester.widget<Text>(find.text(name)).maxLines, isNull);
      expect(
        tester.widget<Text>(find.text('Bergabung 7 tahun lalu')).maxLines,
        isNull,
      );
      await tester.scrollUntilVisible(find.text('Tugas Selesai Hari Ini'), 200);
      await tester.scrollUntilVisible(
        find.textContaining('Freeze melindungi'),
        200,
      );
      final badge = find.byKey(profileBadgeTileKey(StreakRank.petarung));
      await tester.scrollUntilVisible(badge, 200);
      await app.tap(badge);
      expect(find.textContaining('3 dari 7 hari'), findsOneWidget);
      expect(find.textContaining('4 hari lagi'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await app.close();
    },
  );
}
