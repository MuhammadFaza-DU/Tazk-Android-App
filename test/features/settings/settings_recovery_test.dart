import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/widgets/app_switch.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/repositories/category_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/features/settings/categories_screen.dart';
import 'package:tazk/features/settings/notification_settings_screen.dart';
import 'package:tazk/features/settings/settings_screen.dart';
import 'package:tazk/providers/settings_providers.dart';

import '../../support/app_harness.dart';

void testPreferenceRecovery(Widget screen, {required bool detail}) {
  testWidgets(
    '${detail ? "switches" : "summary"} wait for data, recover from stream errors and discard stale values',
    (tester) async {
      final first = StreamController<AppSetting>.broadcast();
      final retry = StreamController<AppSetting>.broadcast();
      addTearDown(first.close);
      addTearDown(retry.close);
      var attempts = 0;
      final h = await AppHarness.pump(
        tester,
        screen,
        size: const Size(320, 640),
        textScale: 2,
        reduceMotion: true,
        overrides: [
          appSettingsProvider.overrideWith(
            (ref) => ++attempts == 1 ? first.stream : retry.stream,
          ),
        ],
      );
      final settings = await SettingsRepository(h.db).ensureSettings();
      void expectNoPreferences() {
        if (detail) {
          expect(find.byType(AppSwitch), findsNothing);
          expect(find.bySemanticsLabel('Tugas'), findsNothing);
        } else {
          expect(find.textContaining('dari 5 aktif'), findsNothing);
          expect(find.text('Jenis Pengingat'), findsNothing);
          expect(find.text('Izin Notifikasi Android'), findsOneWidget);
        }
      }

      expectNoPreferences();
      expect(find.text('Memuat…'), findsOneWidget);
      first.addError(StateError('offline'));
      await h.settle();
      expectNoPreferences();
      expect(find.text('Gagal memuat data'), findsOneWidget);
      await h.tap(find.text('Coba Lagi'));
      expect(attempts, 2);
      expectNoPreferences();
      expect(find.text('Memuat…'), findsOneWidget);
      retry.add(settings.copyWith(notifyTasks: false));
      await h.settle();
      if (detail) {
        expect(find.byType(AppSwitch), findsNWidgets(5));
        expect(
          tester.widget<AppSwitch>(find.byType(AppSwitch).first).value,
          isFalse,
        );
      } else {
        expect(find.text('4 dari 5 aktif di Tazk'), findsOneWidget);
      }
      retry.addError(StateError('lost connection'));
      await h.settle();
      expectNoPreferences();
      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await h.close();
    },
    timeout: const Timeout(Duration(seconds: 15)),
  );
}

void main() {
  testPreferenceRecovery(const NotificationSettingsScreen(), detail: true);
  testPreferenceRecovery(const SettingsScreen(), detail: false);

  testWidgets(
    'failed color write rolls back rename and preserves draft for retry',
    (tester) async {
      late int id;
      final h = await AppHarness.pump(
        tester,
        const CategoriesScreen(),
        seed: (db) async {
          final repo = CategoryRepository(db);
          id = await repo.createCategory('Kerja', CategoryColor.sky);
          await repo.createCategory('Kafé', CategoryColor.sage);
          await db.customStatement('''
        CREATE TRIGGER reject_color BEFORE UPDATE OF color ON categories
        BEGIN SELECT RAISE(ABORT, 'color write failed'); END
      ''');
        },
      );
      Future<Category> stored() => (h.db.select(
        h.db.categories,
      )..where((c) => c.id.equals(id))).getSingle();
      await h.tap(find.byKey(categoryRenameButtonKey(id)));
      await tester.enterText(find.byKey(categoryNameFieldKey), ' KAFÉ ');
      await h.tap(find.byKey(categoryColorOptionKey(CategoryColor.plum)));
      await h.tap(find.byKey(categorySaveButtonKey));
      expect(find.text('Nama kategori itu sudah dipakai'), findsOneWidget);
      await tester.enterText(find.byKey(categoryNameFieldKey), ' Pekerjaan ');
      await h.tap(find.byKey(categorySaveButtonKey));
      expect(find.text('Kategori belum tersimpan. Coba lagi.'), findsOneWidget);
      expect((await stored()).name, 'Kerja');
      expect((await stored()).color, CategoryColor.sky);
      await h.db.customStatement('DROP TRIGGER reject_color');
      await h.tap(find.byKey(categorySaveButtonKey));
      expect(find.byKey(categoryEditorSheetKey), findsNothing);
      expect((await stored()).name, 'Pekerjaan');
      expect((await stored()).color, CategoryColor.plum);
      await h.close();
    },
    timeout: const Timeout(Duration(seconds: 15)),
  );

  testWidgets(
    'failed deletion identifies the action and retains the category',
    (tester) async {
      late int id;
      final h = await AppHarness.pump(
        tester,
        const CategoriesScreen(),
        seed: (db) async {
          id = await CategoryRepository(db)
              .createCategory('Kerja', CategoryColor.sky);
          await db.customStatement('''
        CREATE TRIGGER reject_delete BEFORE DELETE ON categories
        BEGIN SELECT RAISE(ABORT, 'delete failed'); END
      ''');
        },
      );
      await h.tap(find.byKey(categoryDeleteButtonKey(id)));
      await h.tap(find.text('Hapus'));
      expect(find.text('Kategori belum terhapus. Coba lagi.'), findsOneWidget);
      expect(find.textContaining('belum tersimpan'), findsNothing);
      expect((await h.db.select(h.db.categories).getSingle()).name, 'Kerja');
      await h.close();
    },
    timeout: const Timeout(Duration(seconds: 15)),
  );
}
