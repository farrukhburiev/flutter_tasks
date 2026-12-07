import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/shopping_list_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/main.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

Widget app(Widget home) => MaterialApp(home: home);

void main() {
  testWidgets('home list shows the ten demos', (tester) async {
    await tester.pumpWidget(const MotionLabApp());
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(HomeScreen.demos, hasLength(10));
  });

  group('Part 2 · implicit and tween', () {
    testWidgets('AnimatedContainer grows from 100 to 220', (tester) async {
      await tester.pumpWidget(app(const ImplicitDemo()));
      final box = find.byKey(const ValueKey('implicit-box'));
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // starts the animation
      await tester.pump(const Duration(milliseconds: 300));
      final mid = tester.getSize(box).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('AnimatedOpacity fades the text in to 1.0', (tester) async {
      await tester.pumpWidget(app(const ImplicitDemo()));
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, 0.2);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });
  });

  group('Part 3 · explicit and staggered', () {
    testWidgets('Forward reaches 50 % after one of two seconds', (tester) async {
      await tester.pumpWidget(app(const ExplicitDemo()));
      expect(find.text('0 %'), findsOneWidget);

      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('50 %'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('100 %'), findsOneWidget);
      expect(find.text('Status: completed'), findsOneWidget);
    });

    testWidgets('staggered box ends 200 wide', (tester) async {
      await tester.pumpWidget(app(const StaggeredDemo()));
      final box = find.byKey(const ValueKey('stagger-box'));
      expect(tester.getSize(box).width, 50);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 200);
    });

    testWidgets('ball drops with gravity, bounces and settles', (tester) async {
      await tester.pumpWidget(app(const PhysicsDemo()));
      await tester.tap(find.text('Drop'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle(); // gravity, then the spring, then rest
      expect(tester.takeException(), isNull);
    });
  });

  group('Part 4 · Hero and lists', () {
    testWidgets('AnimatedList adds Item 4, then removes it', (tester) async {
      await tester.pumpWidget(app(const AnimatedListDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // first frame: the insert animation starts at 0
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);

      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
        of: find.widgetWithText(ListTile, 'Item 4'),
        matching: find.byIcon(Icons.delete),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('tapping a Hero box opens its detail page', (tester) async {
      await tester.pumpWidget(app(const HeroDemo()));
      await tester.tap(find.byKey(const ValueKey('hero-tile-0')));
      await tester.pumpAndSettle();
      expect(find.text('box-0'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('box-0')),
        findsOneWidget,
      );
    });

    testWidgets('shopping list: add slides in, clear all empties it',
        (tester) async {
      await tester.pumpWidget(app(const ShoppingListDemo()));
      expect(find.text('4 items'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Coffee');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('just added'), findsOneWidget);
      expect(find.text('5 items'), findsOneWidget);

      await tester.tap(find.text('Clear all'));
      await tester.pump(const Duration(milliseconds: 100));
      // one by one: after ~100 ms only the first rows are gone
      expect(find.text('No items'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('No items'), findsOneWidget);
      expect(find.text('Your list is empty. Add something above.'),
          findsOneWidget);
    });
  });

  group('Part 5 · custom painters', () {
    test('RingPainter repaints only when the sweep changes', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('CustomDemo runs for a second and paints a WavePainter',
        (tester) async {
      await tester.pumpWidget(app(const CustomDemo()));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is WavePainter,
        ),
        findsOneWidget,
      );
      // the ring tween lasts 1.2 s; the wave keeps repeating, so no settle
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('75 %'), findsOneWidget);
    });
  });
}
