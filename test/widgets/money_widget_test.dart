import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/theme/money_palette.dart';
import 'package:tazk/core/widgets/app_shell.dart';
import 'package:tazk/data/database/database.dart';
import 'package:tazk/data/models/enums.dart';
import 'package:tazk/data/models/money.dart';
import 'package:tazk/data/repositories/money_repository.dart';
import 'package:tazk/data/repositories/settings_repository.dart';
import 'package:tazk/features/money/money_category_grid.dart';
import 'package:tazk/features/money/money_entry_screen.dart';
import 'package:tazk/features/money/money_keypad.dart';
import 'package:tazk/features/money/money_screen.dart';
import 'package:tazk/main.dart';
import 'package:tazk/providers/database_provider.dart';
import 'package:tazk/widgets/home_widget_service.dart';
import 'package:tazk/widgets/money_widget_request.dart';
import 'package:tazk/widgets/widget_push_gate.dart';

import '../features/money/money_harness.dart';

class _Gate extends WidgetPushGate {
  _Gate(this.mounted);

  final Set<String> mounted;

  @override
  Future<Set<String>> mountedProviders() async => mounted;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ketukan widget', () {
    test('hanya tautan uang yang dibaca, termasuk kategori sendiri', () {
      MoneyWidgetRequest? parse(String uri) =>
          MoneyWidgetRequest.tryParse(Uri.parse(uri));
      expect(parse('tazk://money/new')!.categoryKey, isNull);
      expect(parse('tazk://money/new?category=makan')!.categoryKey, 'makan');
      expect(
        parse('tazk://money/new?category=custom%3A7')!.categoryKey,
        moneyCustomKey(7),
      );
      expect(parse(''), isNull);
      expect(parse('homeWidget://completetask?id=1'), isNull);
      expect(parse('tazk://money'), isNull);
    });

    void tapWidget(WidgetTester tester, String? category) {
      final shell = find.byType(AppShell, skipOffstage: false);
      ProviderScope.containerOf(tester.element(shell))
          .read(moneyWidgetRequestProvider.notifier)
          .state = MoneyWidgetRequest(
        categoryKey: category,
      );
    }

    testWidgets('membuka layar mencatat sekali dengan kategori terpilih', (
      tester,
    ) async {
      final h = await MoneyHarness.pump(tester);
      await h.tap(find.byKey(shellTabItemKey(0)));
      tapWidget(tester, 'jajan');
      await h.settle();

      expect(find.byType(MoneyEntryScreen), findsOneWidget);
      expect(find.text('Isi Nominal'), findsOneWidget);
      await tester.tap(find.byKey(moneyPadKeyKey(MoneyPadKey.five)));
      await tester.pump();
      await h.tap(find.byKey(moneySaveKey));

      expect((await h.entries()).single.category, 'jajan');
      expect(find.byType(MoneyEntryScreen), findsNothing);
      expect(find.byType(MoneyScreen), findsOneWidget);
      await h.dispose();
    });

    testWidgets('layar mencatat yang masih terbuka diganti, bukan ditumpuk', (
      tester,
    ) async {
      final h = await MoneyHarness.pump(tester);
      await h.tap(find.byKey(moneyAddButtonKey));
      await tester.tap(find.byKey(moneyPadKeyKey(MoneyPadKey.nine)));
      await tester.pump();
      // Lembar tanggal terbuka di atasnya.
      await h.tap(find.byKey(moneyDateButtonKey));
      expect(find.text('Kemarin'), findsOneWidget);

      tapWidget(tester, 'makan');
      await h.settle();
      expect(find.text('Kemarin'), findsNothing);
      expect(
        find.byType(MoneyEntryScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(tester.widget<Text>(find.byKey(moneyAmountKey)).data, 'Rp0');

      await tester.binding.handlePopRoute();
      await h.settle();
      expect(find.byType(MoneyScreen), findsOneWidget);
      expect(await h.entries(), isEmpty);
      await h.dispose();
    });

    testWidgets('kategori yang sudah dihapus tidak ikut terpilih', (
      tester,
    ) async {
      final h = await MoneyHarness.pump(tester);
      final category = await h.repo.createCategory(
        kind: MoneyKind.expense,
        name: 'Rusak',
        icon: 'servis',
        color: CategoryColor.sage,
      );
      await h.repo.deleteCategory(category.customId!);
      tapWidget(tester, category.key);
      await h.settle();
      expect(find.byKey(moneyCategoryTileKey(category.key)), findsNothing);
      expect(find.text('Pilih Kategori'), findsOneWidget);
      await h.dispose();
    });
  });

  testWidgets(
    'app mati: ketukan menunggu splash, lalu membuka form satu kali',
    (tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      // The splash waits for these; without an answer it never moves on.
      final answers = <String, Object? Function(MethodCall)>{
        'home_widget': (call) =>
            call.method == 'initiallyLaunchedFromHomeWidget'
            ? 'tazk://money/new?category=transport'
            : true,
        'flutter_timezone': (_) => 'UTC',
        'dexterous.com/flutter/local_notifications': (_) => null,
        'com.tazk.tazk/app_settings': (call) =>
            call.method == 'getMountedWidgets' ? <String>[] : null,
      };
      for (final MapEntry(:key, :value) in answers.entries) {
        final channel = MethodChannel(key);
        messenger.setMockMethodCallHandler(
          channel,
          (call) async => value(call),
        );
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      }

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db
          .into(db.userProfile)
          .insert(const UserProfileCompanion(name: Value('Budi')));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const TazkApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(MoneyEntryScreen), findsNothing);

      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(MoneyEntryScreen), findsOneWidget);
      expect(find.text('Isi Nominal'), findsOneWidget);

      await tester.binding.handlePopRoute();
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(MoneyEntryScreen), findsNothing);
      expect(find.byType(MoneyScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 10));
    },
  );

  group('data widget', () {
    const channel = MethodChannel('home_widget');
    late AppDatabase db;
    late SettingsRepository settings;
    late List<Map<String, dynamic>> pushed;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      settings = SettingsRepository(db);
      pushed = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'saveWidgetData' &&
                call.arguments['id'] == HomeWidgetService.moneyDataKey) {
              pushed.add(jsonDecode(call.arguments['data'] as String));
            }
            return true;
          });
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      await db.close();
    });

    List<Object?> names() => [
      for (final c in pushed.last['categories']) c['name'],
    ];

    test(
      'tiga kategori tersering, lalu bawaan, mengikuti bahasa dan tema',
      () async {
        final service = HomeWidgetService(db, settings);
        await service.refreshMoneyWidget();
        expect(names(), ['Makan', 'Jajan', 'Transport']);
        expect(pushed.last['title'], 'Catat Uang');
        final light = pushed.last['categories'][0]['tint'];

        final repo = MoneyRepository(db);
        final kos = kBuiltInMoneyCategories.firstWhere((c) => c.key == 'kos');
        await repo.addEntry(category: kos, amount: 5, day: DateTime.now());
        await settings.updateLanguage(AppLanguage.english);
        expect(names().first, isNot('Kos'));
        expect(pushed.last['categories'][0]['key'], 'kos');
        expect(names(), hasLength(3));

        await settings.updateThemeMode(AppThemeMode.dark);
        final makan = (pushed.last['categories'] as List).firstWhere(
          (c) => c['key'] == 'makan',
        );
        expect(makan['tint'], isNot(light));
      },
    );

    test('tidak ada kiriman jika widget uang tidak terpasang', () async {
      final service = HomeWidgetService(db, settings, gate: _Gate({'streak'}));
      await service.refreshMoneyWidget();
      await service.refreshAll();
      expect(pushed, isEmpty);

      final placed = HomeWidgetService(db, settings, gate: _Gate({'money'}));
      await placed.refreshAll();
      expect(pushed, hasLength(1));
    });

    test('setiap perubahan catatan memberi tahu widget', () async {
      var calls = 0;
      final repo = MoneyRepository(db, onChanged: () => calls++);
      final category = await repo.createCategory(
        kind: MoneyKind.expense,
        name: 'Bensin',
        icon: 'transport',
        color: CategoryColor.sky,
      );
      final entry = await repo.addEntry(
        category: category,
        amount: 5,
        day: DateTime.now(),
      );
      await repo.updateEntry(
        entry,
        category: category,
        amount: 6,
        day: DateTime.now(),
      );
      await repo.deleteEntry(entry.id);
      await repo.restoreEntry(entry);
      await repo.updateCategory(
        category.customId!,
        name: 'Bengkel',
        icon: 'servis',
        color: CategoryColor.sage,
      );
      await repo.deleteCategory(category.customId!);
      expect(calls, 6);
    });

    test('gagal mengirim ke widget tidak melempar kesalahan', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (_) async => throw PlatformException(code: 'gagal'),
          );
      await HomeWidgetService(db, settings).refreshMoneyWidget();
    });
  });

  group('sisi Android', () {
    const main = 'android/app/src/main';
    final provider = File(
      '$main/kotlin/com/tazk/tazk/${HomeWidgetService.moneyProviderName}.kt',
    ).readAsStringSync();

    test('provider terdaftar dan memakai kunci data yang sama', () {
      expect(
        File('$main/AndroidManifest.xml').readAsStringSync(),
        contains(
          'android:name=".${HomeWidgetService.moneyProviderName}" '
          'android:exported="false"',
        ),
      );
      expect(provider, contains('"${HomeWidgetService.moneyDataKey}"'));
      for (final key in ['key', 'name', 'label', 'icon', 'tint']) {
        expect(provider, matches(RegExp('row\\.get\\w+\\("$key"\\)')));
      }
    });

    test('isi bawaan sama dengan sisi Dart', () {
      final keys = RegExp(
        r'category\("(\w+)", R\.string\.\w+, R\.color\.(\w+)\)',
      ).allMatches(provider).toList();
      expect([for (final m in keys) m.group(1)], kMoneyWidgetDefaults);
      for (final (folder, dark) in [
        ('values', false),
        ('values-night', true),
      ]) {
        final colors = File('$main/res/$folder/colors.xml').readAsStringSync();
        for (final m in keys) {
          final category = kBuiltInMoneyCategories.firstWhere(
            (c) => c.key == m.group(1),
          );
          final hex = MoneyPalette.forTheme(dark: dark)
              .tint(category.color)
              .toARGB32()
              .toRadixString(16)
              .substring(2)
              .toUpperCase();
          expect(colors, contains('name="${m.group(2)}">#$hex<'));
        }
      }
    });

    test('tombol punya keterangan untuk pembaca layar', () {
      expect(provider, contains('setContentDescription(R.id.money_tile,'));
    });
  });
}
