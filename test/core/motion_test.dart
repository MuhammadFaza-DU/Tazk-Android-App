import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tazk/core/motion/frozen_while.dart';
import 'package:tazk/core/motion/glide_items.dart';
import 'package:tazk/core/motion/slide_pages.dart';
import 'package:tazk/core/motion/slide_switcher.dart';
import 'package:tazk/core/motion/sliding_pill.dart';
import 'package:tazk/core/motion/swap_text.dart';
import 'package:tazk/core/motion/touch_surface.dart';
import 'package:tazk/core/motion/wave.dart';
import 'package:tazk/core/theme/app_motion.dart';
import 'package:tazk/core/theme/app_theme.dart';
import 'package:tazk/core/widgets/app_dialog.dart';
import 'package:tazk/core/widgets/app_page_route.dart';
import 'package:tazk/core/widgets/app_sheet.dart';
import 'package:tazk/core/widgets/app_snackbar.dart';

const _frame = Duration(milliseconds: 16);

Widget _app(Widget home, {bool still = false}) => MaterialApp(
  theme: AppTheme.light,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: still),
    child: child!,
  ),
  home: home,
);

/// A list with one card that opens a page holding "Isi".
class _Opener extends StatefulWidget {
  const _Opener();

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        const SizedBox(height: 300),
        Padding(
          padding: const EdgeInsets.all(20),
          child: TouchSurface(
            radius: 14,
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                AppPageRoute<void>(
                  builder: (_) => const Scaffold(
                    body: Align(
                      alignment: Alignment.topLeft,
                      child: Text('Isi'),
                    ),
                  ),
                ),
              ),
              child: const SizedBox(height: 64, child: Text('Kartu')),
            ),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => taps++),
          child: Text('Ketukan $taps'),
        ),
      ],
    ),
  );
}

Rect _growth(WidgetTester tester) {
  final clip = tester.widget<ClipRRect>(find.byKey(pageGrowthKey));
  return clip.clipper!.getClip(const Size(800, 500)).outerRect;
}

NavigatorState _nav(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

void main() {
  group('a screen', () {
    testWidgets('grows out of the card that was tapped', (tester) async {
      await tester.pumpWidget(_app(const _Opener()));
      final card = tester.getRect(find.byType(InkWell).first);

      await tester.tap(find.text('Kartu'));
      await tester.pump();
      await tester.pump();
      expect(_growth(tester).top, closeTo(card.top, 4));
      expect(_growth(tester).height, closeTo(card.height, 6));

      await tester.pump(AppMotion.base ~/ 4);
      final midway = _growth(tester);
      expect(midway.height, greaterThan(card.height + 40));
      expect(midway.height, lessThan(600));

      await tester.pumpAndSettle();
      expect(_growth(tester), const Rect.fromLTWH(0, 0, 800, 500));
    });

    testWidgets('turns back from where it is when closed halfway', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _Opener()));
      await tester.tap(find.text('Kartu'));
      await tester.pump();
      await tester.pump(AppMotion.base ~/ 3);
      final before = _growth(tester);

      // Twice without time passing: the card is looked up again in between.
      _nav(tester).pop();
      await tester.pump();
      await tester.pump();
      expect(_growth(tester).height, closeTo(before.height, 4));
      await tester.pump(_frame);
      expect(_growth(tester).height, lessThan(before.height));

      await tester.pumpAndSettle();
      expect(find.text('Isi'), findsNothing);
    });

    testWidgets('gives the touch back at once when it closes', (tester) async {
      await tester.pumpWidget(_app(const _Opener()));
      await tester.tap(find.text('Kartu'));
      await tester.pumpAndSettle();

      _nav(tester).pop();
      await tester.pump();
      await tester.pump(_frame);
      await tester.tapAt(const Offset(90, 418));
      await tester.pump();
      expect(find.text('Ketukan 1'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('starts leaving within the first tenth of a second', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _Opener()));
      await tester.tap(find.text('Kartu'));
      await tester.pumpAndSettle();

      _nav(tester).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(_growth(tester).height, lessThan(598));
      await tester.pumpAndSettle();
    });

    testWidgets('draws only one live screen while moving', (tester) async {
      Finder around(String text) => find.ancestor(
        of: find.text(text, skipOffstage: false),
        matching: find.byType(FrozenWhile, skipOffstage: false),
      );
      bool frozen(String text) => tester
          .widgetList<SnapshotWidget>(
            find.descendant(
              of: around(text),
              matching: find.byType(SnapshotWidget, skipOffstage: false),
              skipOffstage: false,
            ),
          )
          .any((snapshot) => snapshot.controller.allowSnapshotting);

      await tester.pumpWidget(_app(const SizedBox()));
      _nav(tester).push(AppPageRoute<void>(builder: (_) => const _Opener()));
      await tester.pumpAndSettle();
      expect(frozen('Kartu'), isFalse);

      await tester.tap(find.text('Kartu'));
      await tester.pump();
      await tester.pump(_frame);
      expect(frozen('Kartu'), isTrue);
      expect(frozen('Isi'), isFalse);
      await tester.pumpAndSettle();
      expect(frozen('Isi'), isFalse);

      _nav(tester).pop();
      await tester.pump();
      await tester.pump(_frame);
      expect(frozen('Kartu'), isFalse);
      expect(frozen('Isi'), isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('appears at once with reduced motion', (tester) async {
      await tester.pumpWidget(_app(const _Opener(), still: true));
      await tester.tap(find.text('Kartu'));
      await tester.pump();
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.getTopLeft(find.text('Isi')), Offset.zero);
    });
  });

  group('SlideSwitcher', () {
    Widget at(int order) => _app(
      Scaffold(
        body: SlideSwitcher(
          order: order,
          child: TextButton(onPressed: () {}, child: Text('Hari $order')),
        ),
      ),
    );

    testWidgets('moves the old view out while the new one comes in', (
      tester,
    ) async {
      await tester.pumpWidget(at(1));
      await tester.pumpWidget(at(2));
      await tester.pump(AppMotion.base ~/ 5);
      expect(tester.getTopLeft(find.text('Hari 1')).dx, lessThan(0));
      expect(tester.getTopLeft(find.text('Hari 2')).dx, greaterThan(100));

      await tester.pumpAndSettle();
      expect(find.text('Hari 1'), findsNothing);
      expect(tester.getTopLeft(find.byType(TextButton)).dx, 0);
    });

    testWidgets('comes from the left when going back', (tester) async {
      await tester.pumpWidget(at(2));
      await tester.pumpWidget(at(1));
      await tester.pump(AppMotion.base ~/ 5);
      expect(tester.getTopLeft(find.text('Hari 1')).dx, lessThan(0));
      await tester.pumpAndSettle();
    });

    testWidgets('does not jump when switched again halfway', (tester) async {
      await tester.pumpWidget(at(1));
      await tester.pumpWidget(at(2));
      await tester.pump(AppMotion.base ~/ 4);
      final before = tester.getTopLeft(find.text('Hari 2')).dx;
      await tester.pumpWidget(at(3));
      await tester.pump(_frame);
      expect(
        tester.getTopLeft(find.text('Hari 2')).dx,
        closeTo(before, 30),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hari 3'), findsOneWidget);
      expect(find.text('Hari 2'), findsNothing);
    });

    /// A view of a given height inside a card, with something below it.
    Widget card(int order, double height) => _app(
      Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SlideSwitcher(
              order: order,
              child: SizedBox(
                height: height,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Wave(child: Text('Isi $order')),
                ),
              ),
            ),
            const Text('Bawah'),
          ],
        ),
      ),
    );

    testWidgets('gives the view the full width', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: ListView(
              children: const [
                SlideSwitcher(order: 0, child: Column(children: [Text('Isi')])),
              ],
            ),
          ),
        ),
      );
      expect(tester.getCenter(find.text('Isi')).dx, closeTo(400, .5));
    });

    testWidgets('sets off from where everything was', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: ListView(
              children: const [
                SlideSwitcher(order: 0, child: Column(children: [Text('Isi')])),
              ],
            ),
          ),
        ),
      );
      final before = tester.getTopLeft(find.text('Isi'));
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: ListView(
              children: const [
                SlideSwitcher(order: 1, child: Column(children: [Text('Baru')])),
              ],
            ),
          ),
        ),
      );
      expect(tester.getTopLeft(find.text('Isi')), before);
      await tester.pumpAndSettle();
    });

    testWidgets('moves what is below along with the height', (tester) async {
      double below() => tester.getTopLeft(find.text('Bawah')).dy;

      await tester.pumpWidget(card(1, 100));
      await tester.pumpWidget(card(2, 300));
      expect(below(), 100);
      await tester.pump(AppMotion.base ~/ 5);
      expect(below(), inExclusiveRange(100, 300));

      // Back again halfway: from where it is, not from either end.
      final halfway = below();
      await tester.pumpWidget(card(1, 100));
      expect(below(), closeTo(halfway, .5));
      await tester.pumpAndSettle();
      expect(below(), 100);
    });

    testWidgets('changes height at once with reduced motion', (tester) async {
      Widget still(int order, double height) => _app(
        still: true,
        Column(
          children: [
            SlideSwitcher(order: order, child: SizedBox(height: height)),
            const Text('Bawah'),
          ],
        ),
      );
      await tester.pumpWidget(still(1, 100));
      await tester.pumpWidget(still(2, 300));
      expect(tester.getTopLeft(find.text('Bawah')).dy, 300);
    });

    testWidgets('its rows do not jump when switched halfway', (tester) async {
      await tester.pumpWidget(card(1, 500));
      await tester.pumpWidget(card(2, 500));
      await tester.pump(AppMotion.base ~/ 6);
      final before = tester.getTopLeft(find.text('Isi 2')).dx;
      await tester.pumpWidget(card(3, 500));
      expect(tester.getTopLeft(find.text('Isi 2')).dx, closeTo(before, .5));
      await tester.pumpAndSettle();
    });
  });

  testWidgets('SlidePages keeps every page alive and shows the chosen one', (
    tester,
  ) async {
    Widget at(int index) => _app(
      Scaffold(
        body: SlidePages(
          index: index,
          children: const [TextField(key: Key('satu')), Text('Dua')],
        ),
      ),
    );
    await tester.pumpWidget(at(0));
    await tester.enterText(find.byType(TextField), 'draf');
    await tester.pumpWidget(at(1));
    await tester.pump(AppMotion.base ~/ 5);
    expect(tester.getTopLeft(find.byKey(const Key('satu'))).dx, lessThan(0));
    await tester.pumpAndSettle();
    expect(find.text('draf'), findsNothing);
    await tester.pumpWidget(at(0));
    await tester.pumpAndSettle();
    expect(find.text('draf'), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(const Key('satu'))).dx, 0);
  });

  group('GlideItems', () {
    Widget list(List<String> names) => _app(
      Scaffold(
        body: GlideItems(
          items: [
            for (final name in names)
              GlideItem(ValueKey(name), SizedBox(height: 50, child: Text(name))),
          ],
          builder: (context, children) => ListView(children: children),
        ),
      ),
    );

    testWidgets('shows the first list without moving it', (tester) async {
      await tester.pumpWidget(list(['a', 'b']));
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.getTopLeft(find.text('b')).dy, 50);
    });

    testWidgets('opens room for a new row and closes the gap of a removed one', (
      tester,
    ) async {
      await tester.pumpWidget(list(['a', 'c']));
      await tester.pumpWidget(list(['a', 'b', 'c']));
      await tester.pump(AppMotion.base ~/ 4);
      final opening = tester.getTopLeft(find.text('c')).dy;
      expect(opening, inExclusiveRange(50, 100));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('c')).dy, 100);

      await tester.pumpWidget(list(['b', 'c']));
      await tester.pump(AppMotion.base ~/ 4);
      expect(tester.getTopLeft(find.text('b')).dy, inExclusiveRange(0, 50));
      await tester.pumpAndSettle();
      expect(find.text('a'), findsNothing);
      expect(tester.getTopLeft(find.text('b')).dy, 0);
    });

    testWidgets('settles in the new order when a row moves', (tester) async {
      await tester.pumpWidget(list(['a', 'b', 'c']));
      await tester.pumpWidget(list(['b', 'c', 'a']));
      await tester.pumpAndSettle();
      expect(find.text('a'), findsOneWidget);
      expect(tester.getTopLeft(find.text('b')).dy, 0);
      expect(tester.getTopLeft(find.text('a')).dy, 100);
    });
  });

  testWidgets('SlidingPill travels from where it is when redirected', (
    tester,
  ) async {
    Widget at(int index) => _app(
      Center(
        child: SizedBox(
          width: 300,
          height: 48,
          child: SlidingPill(index: index, count: 3, color: Colors.green),
        ),
      ),
    );
    double left() =>
        tester.state<SlidingPillState>(find.byType(SlidingPill)).edges.$1;
    await tester.pumpWidget(at(0));
    expect(left(), 0);
    await tester.pumpWidget(at(2));
    await tester.pump(AppMotion.base ~/ 3);
    final midway = left();
    expect(midway, inExclusiveRange(0, 2 / 3));
    await tester.pumpWidget(at(0));
    await tester.pump(_frame);
    expect(left(), closeTo(midway, .05));
    await tester.pumpAndSettle();
    expect(left(), 0);
  });

  testWidgets('SwapText shows the new value from the first frame', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const SwapText('1 dari 2')));
    await tester.pumpWidget(_app(const SwapText('2 dari 2')));
    await tester.pump(_frame);
    expect(find.text('2 dari 2'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('1 dari 2'), findsNothing);
  });

  group('a sheet', () {
    Future<void> open(WidgetTester tester, {bool still = false}) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showAppSheet<void>(
                  context,
                  child: const SizedBox(height: 300, child: Text('Lembar')),
                ),
                child: const Text('Buka'),
              ),
            ),
          ),
          still: still,
        ),
      );
      await tester.tap(find.text('Buka'));
      await tester.pump();
    }

    testWidgets('rises over the full move time', (tester) async {
      await open(tester);
      await tester.pump(AppMotion.base ~/ 5);
      final rising = tester.getTopLeft(find.text('Lembar')).dy;
      await tester.pumpAndSettle();
      final resting = tester.getTopLeft(find.text('Lembar')).dy;
      expect(rising, greaterThan(resting + 40));
    });

    testWidgets('follows the finger and closes when pulled far enough', (
      tester,
    ) async {
      await open(tester);
      await tester.pumpAndSettle();
      final resting = tester.getTopLeft(find.text('Lembar')).dy;
      final drag = await tester.startGesture(
        tester.getCenter(find.byType(AppSheetHandle)),
      );
      await drag.moveBy(const Offset(0, 30));
      await drag.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(tester.getTopLeft(find.text('Lembar')).dy, greaterThan(resting + 50));
      await drag.moveBy(const Offset(0, 150));
      await drag.up();
      await tester.pumpAndSettle();
      expect(find.text('Lembar'), findsNothing);
    });

    testWidgets('springs back after a short pull', (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      final resting = tester.getTopLeft(find.text('Lembar')).dy;
      await tester.timedDrag(
        find.byType(AppSheetHandle),
        const Offset(0, 50),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Lembar')).dy, closeTo(resting, 1));
    });

    testWidgets('closes when the dimmed page is tapped', (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(400, 40));
      await tester.pumpAndSettle();
      expect(find.text('Lembar'), findsNothing);
    });

    testWidgets('is there at once with reduced motion', (tester) async {
      await open(tester, still: true);
      await tester.pump();
      final first = tester.getTopLeft(find.text('Lembar'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Lembar')), first);
    });
  });

  group('the keyboard stays away after coming back from', () {
    final openers = <String, void Function(BuildContext)>{
      'a screen': (context) => Navigator.of(context).push(
        AppPageRoute<void>(builder: (_) => const Scaffold(body: Text('Isi'))),
      ),
      'a sheet': (context) => showAppSheet<void>(
        context,
        child: const SizedBox(height: 200, child: Text('Isi')),
      ),
      'a dialog': (context) =>
          showAppDialog<void>(context, content: const Text('Isi')),
    };
    for (final MapEntry(key: name, value: open) in openers.entries) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(
          _app(
            Scaffold(
              body: Column(
                children: [
                  const TextField(),
                  Builder(
                    builder: (context) => TextButton(
                      onPressed: () => open(context),
                      child: const Text('Buka'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.showKeyboard(find.byType(TextField));
        expect(tester.testTextInput.isVisible, isTrue);

        await tester.tap(find.text('Buka'));
        await tester.pumpAndSettle();
        expect(find.text('Isi'), findsOneWidget);
        _nav(tester).pop();
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isFalse);
      });
    }
  });

  testWidgets('a message can be undone while it is still rising', (
    tester,
  ) async {
    var undone = false;
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppSnackbar(
                context,
                'Terhapus',
                actionLabel: 'Urungkan',
                onAction: () => undone = true,
              ),
              child: const Text('Hapus'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Hapus'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Urungkan'));
    expect(undone, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Terhapus'), findsNothing);
  });
}
