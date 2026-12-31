import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tazk/core/widgets/app_switch.dart';
import 'package:tazk/core/theme/app_colors.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_card.dart';
import 'package:tazk/core/widgets/pill_segmented.dart';
import 'package:tazk/core/widgets/list_row.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/features/settings/backup_screen.dart';
import 'package:tazk/features/settings/categories_screen.dart';
import 'package:tazk/features/settings/notification_settings_screen.dart';
import 'package:tazk/features/settings/settings_screen.dart';
import 'package:tazk/l10n/app_localizations.dart';
import 'package:tazk/providers/database_provider.dart';
import 'package:tazk/providers/exact_alarm_permission_provider.dart';
import 'package:tazk/providers/notification_permission_provider.dart';

/// Uji fidelity board `design-export/08 Pengaturan.png` untuk [SettingsScreen].
///
/// Board (780×1482 px, dibagi 2 → frame 390dp) menunjukkan:
/// - grup kartu berdivider dengan label huruf besar `ink-muted` di atasnya:
///   Pemberitahuan → Tampilan → Bahasa → Lainnya;
/// - tiap baris: petak ikon 30×30 `primary-container` radius 8 + ikon 18,
///   judul `body`, sub-judul `caption` `ink-muted`, chevron 18 di kanan;
/// - gutter 20 di board, dipakai 16 di kode (deviasi tercatat di laporan).

class _FakePermissionController extends NotificationPermissionController {
  _FakePermissionController(this._initial);

  final NotificationPermissionState _initial;

  @override
  NotificationPermissionState build() => _initial;
}

class _FakeExactAlarmController extends ExactAlarmController {
  _FakeExactAlarmController(this._initial);

  final ExactAlarmState _initial;

  @override
  ExactAlarmState build() => _initial;
}

/// Pump [SettingsScreen] dengan DB memori + locale `id` (copy board), pada
/// viewport 390dp supaya seluruh grup ikut dibangun (ListView bersifat lazy).
/// Tinggi 1400dp: baris pengecualian baterai (grup Pemberitahuan) menambah satu
/// baris, jadi enam grup tidak lagi muat di 1200.
Future<AppDatabase> _pumpScreen(
  WidgetTester tester, {
  NotificationPermissionState permission = const NotificationPermissionState(
    status: NotificationPermissionStatus.granted,
  ),
  ExactAlarmState exactAlarm = const ExactAlarmState(
    status: ExactAlarmStatus.allowed,
  ),
  double width = 390,
  double height = 1400,
}) async {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        notificationPermissionProvider.overrideWith(
          () => _FakePermissionController(permission),
        ),
        exactAlarmProvider.overrideWith(
          () => _FakeExactAlarmController(exactAlarm),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('id'),
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return db;
}

/// Lepas tree supaya query stream Drift berhenti sebelum pemeriksaan
/// pending-timer milik binding.
Future<void> _disposeScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

/// Petak ikon 30×30 (board: 60×60 px @2x).
final Finder _iconTiles = find.byWidgetPredicate(
  (widget) =>
      widget is Container &&
      widget.constraints?.maxWidth == 30 &&
      widget.constraints?.maxHeight == 30,
);

void main() {
  group('SettingsScreen — struktur board 08 Pengaturan', () {
    testWidgets('label grup dan urutan baris mengikuti board', (tester) async {
      await _pumpScreen(tester);

      // Enam grup dengan label yang mengikuti bahasa aplikasi. Grup Kategori
      // dan Data adalah tambahan yang disepakati setelah board awal.
      final labels = [
        'Notifikasi',
        'Tampilan',
        'Bahasa',
        'Kategori',
        'Data',
        'Lainnya',
      ];
      for (final label in labels) {
        expect(find.text(label), findsOneWidget, reason: 'label $label hilang');
      }

      // Urutan label dari atas ke bawah.
      final tops = [
        for (final label in labels) tester.getRect(find.text(label)).top,
      ];
      for (var i = 1; i < tops.length; i++) {
        expect(tops[i], greaterThan(tops[i - 1]));
      }

      // Urutan baris grup Pemberitahuan + baris grup Data + baris Lainnya.
      final rows = [
        'Jenis Pengingat',
        'Izin Notifikasi Android',
        'Alarm Presisi',
        'Aktivitas Latar Belakang',
        'Kategori Tugas dan Habit',
        'Cadangkan & Pulihkan',
        'Tentang Tazk',
      ];
      final rowTops = [
        for (final row in rows) tester.getRect(find.text(row)).top,
      ];
      for (var i = 1; i < rowTops.length; i++) {
        expect(
          rowTops[i],
          greaterThan(rowTops[i - 1]),
          reason: '${rows[i]} harus di bawah ${rows[i - 1]}',
        );
      }

      await _disposeScreen(tester);
    });

    testWidgets('tiap baris memakai petak ikon 30×30 + chevron 18', (
      tester,
    ) async {
      await _pumpScreen(tester);

      // Ringkasan pengingat menggantikan lima baris channel di layar utama.
      // Cek pembaruan dan pengecualian baterai tetap berupa aksi khusus.
      expect(_iconTiles, findsNWidgets(7));
      expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(6));

      final tile = tester.widget<Container>(_iconTiles.first);
      final decoration = tile.decoration! as BoxDecoration;
      expect(decoration.color, AppColors.light.primaryContainer);
      expect(decoration.borderRadius, BorderRadius.circular(8));

      expect(
        tester.getSize(find.byIcon(Icons.chevron_right_rounded).first),
        const Size(18, 18),
      );

      // Ikon board: bell, panah siklus, api, timer, info. Label = grup kategori
      // T7.3, dan `save_alt` = baris cadangkan/pulihkan T10.2.
      expect(find.byIcon(Icons.notifications_rounded), findsOneWidget);
      expect(find.byIcon(Icons.label_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.save_alt_rounded), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.system_update_rounded), findsOneWidget);

      await _disposeScreen(tester);
    });

    testWidgets('geometri: gutter 20, kartu penuh lebar, jarak antar-grup 24', (
      tester,
    ) async {
      await _pumpScreen(tester);

      final cards = find.byType(AppCard);
      expect(cards, findsNWidgets(6));

      final first = tester.getRect(cards.at(0));
      expect(first.left, 20); // gutter
      expect(first.width, 390 - 40);

      // Label grup rata tepi kartu (tanpa inset kiri).
      final label = tester.getRect(find.text('Tampilan'));
      expect(label.left, 20);

      // Kartu grup berikutnya: 24 (spacing.xl) + tinggi label + 16 (spacing.lg).
      final second = tester.getRect(cards.at(1));
      expect(second.top - first.bottom, closeTo(24 + label.height + 16, 0.01));

      await _disposeScreen(tester);
    });

    testWidgets('sub-judul status mengikuti izin (granted vs denied)', (
      tester,
    ) async {
      await _pumpScreen(
        tester,
        permission: const NotificationPermissionState(
          status: NotificationPermissionStatus.denied,
        ),
        exactAlarm: const ExactAlarmState(status: ExactAlarmStatus.denied),
      );

      expect(find.byIcon(Icons.notifications_off_rounded), findsOneWidget);
      expect(find.byIcon(Icons.alarm_off_rounded), findsOneWidget);
      expect(find.text('5 dari 5 aktif di Tazk'), findsOneWidget);
      expect(
        find.text(
          'Pengingat aktif di Tazk, tetapi Android memblokir notifikasi.',
        ),
        findsOneWidget,
      );
      expect(find.text('Nonaktif. Pengingat bisa terlambat.'), findsOneWidget);

      await _disposeScreen(tester);
    });

    testWidgets('status izin unknown tidak dianggap aktif', (tester) async {
      await _pumpScreen(
        tester,
        permission: const NotificationPermissionState(),
        exactAlarm: const ExactAlarmState(),
      );

      expect(find.byIcon(Icons.help_outline_rounded), findsNWidgets(2));
      expect(find.text('Status belum diketahui'), findsNWidgets(3));

      await _disposeScreen(tester);
    });

    testWidgets('ringkasan pengingat menghitung lima preferensi aktif', (
      tester,
    ) async {
      await _pumpScreen(tester);

      expect(find.text('Jenis Pengingat'), findsOneWidget);
      expect(find.text('5 dari 5 aktif di Tazk'), findsOneWidget);

      await _disposeScreen(tester);
    });
  });

  group('SettingsScreen — stress data', () {
    testWidgets('tidak overflow di layar sempit 320dp', (tester) async {
      // Tinggi 1600: enam grup (DATA masuk di T10.2) plus baris pengecualian
      // baterai tidak lagi muat di 1400 pada lebar 320, dan ListView tidak
      // membangun kartu di luar viewport.
      await _pumpScreen(tester, width: 320, height: 1600);

      expect(tester.takeException(), isNull);
      expect(find.byType(AppCard), findsNWidgets(6));
      expect(find.text('Jenis Pengingat'), findsOneWidget);

      await _disposeScreen(tester);
    });
  });

  group('SettingsScreen — pemilih tema & bahasa', () {
    testWidgets('tap segmen tema mengubah nilai provider', (tester) async {
      await _pumpScreen(tester);

      final themePicker = find.byType(PillSegmented<AppThemeMode>);
      expect(
        tester.widget<PillSegmented<AppThemeMode>>(themePicker).value,
        AppThemeMode.light,
      );

      await tester.tap(find.text('Gelap'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        tester.widget<PillSegmented<AppThemeMode>>(themePicker).value,
        AppThemeMode.dark,
      );

      await _disposeScreen(tester);
    });

    testWidgets('tap segmen bahasa mengubah nilai provider', (tester) async {
      await _pumpScreen(tester);

      final languagePicker = find.byType(PillSegmented<AppLanguage>);
      expect(
        tester.widget<PillSegmented<AppLanguage>>(languagePicker).value,
        AppLanguage.indonesian,
      );

      await tester.tap(find.text('English'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        tester.widget<PillSegmented<AppLanguage>>(languagePicker).value,
        AppLanguage.english,
      );

      await _disposeScreen(tester);
    });
  });

  group('SettingsScreen — navigasi & kontrol', () {
    testWidgets('baris pengingat membuka layar Notifikasi', (tester) async {
      await _pumpScreen(tester);

      await tester.tap(find.text('Jenis Pengingat'));
      await tester.pumpAndSettle();

      expect(find.byType(NotificationSettingsScreen), findsOneWidget);

      await _disposeScreen(tester);
    });

    testWidgets('baris Kelola kategori membuka layar Kategori', (tester) async {
      await _pumpScreen(tester);

      await tester.tap(find.text('Kategori Tugas dan Habit'));
      await tester.pumpAndSettle();

      expect(find.byType(CategoriesScreen), findsOneWidget);

      await _disposeScreen(tester);
    });

    testWidgets('baris Cadangkan & pulihkan membuka layar backup', (
      tester,
    ) async {
      await _pumpScreen(tester);

      await tester.tap(find.text('Cadangkan & Pulihkan'));
      await tester.pumpAndSettle();

      expect(find.byType(BackupScreen), findsOneWidget);
      expect(find.text('Ekspor Data'), findsOneWidget);

      await _disposeScreen(tester);
    });

    testWidgets(
      'setiap baris punya aksi, dan satu-satunya toggle adalah pengecualian baterai',
      (tester) async {
        await _pumpScreen(tester);

        final rows = tester.widgetList<ListRow>(find.byType(ListRow)).toList();
        expect(rows, hasLength(7));
        for (final row in rows.where(
          (row) => row.title != 'Aktivitas Latar Belakang',
        )) {
          expect(
            row.onTap,
            isNotNull,
            reason: 'baris "${row.title}" tanpa aksi',
          );
        }

        // Toggle notifikasi tetap tinggal di layar Notifikasi. Platform Android
        // tidak tersedia di harness ini, jadi status baterai tetap unknown dan
        // belum merender switch.
        final switches = find.byType(AppSwitch);
        expect(switches, findsNothing);

        await _disposeScreen(tester);
      },
    );
  });
}
