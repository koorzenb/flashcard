import 'package:flashcard/models/gender.dart';
import 'package:flashcard/widgets/gender_marker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('GenderPill', () {
    testWidgets('shows symbol and letter for masculine', (tester) async {
      await tester.pumpWidget(_wrap(const GenderPill(gender: Gender.male)));

      expect(find.text('♂'), findsOneWidget, reason: 'male symbol is shown');
      expect(find.text('M'), findsOneWidget, reason: 'male letter is shown');
    });

    testWidgets('shows symbol and letter for feminine', (tester) async {
      await tester.pumpWidget(_wrap(const GenderPill(gender: Gender.female)));

      expect(find.text('♀'), findsOneWidget, reason: 'female symbol is shown');
      expect(find.text('F'), findsOneWidget, reason: 'female letter is shown');
    });

    testWidgets('renders nothing without a gender', (tester) async {
      await tester.pumpWidget(_wrap(const GenderPill(gender: null)));

      expect(find.byType(Text), findsNothing, reason: 'no pill for no gender');
    });
  });

  group('GenderStripe', () {
    BoxDecoration? decorationOf(WidgetTester tester) {
      final boxes = find.descendant(
        of: find.byType(GenderStripe),
        matching: find.byType(DecoratedBox),
      );
      if (boxes.evaluate().isEmpty) {
        return null;
      }
      return tester.widget<DecoratedBox>(boxes.first).decoration
          as BoxDecoration;
    }

    testWidgets('draws a coloured leading stripe for a gender', (tester) async {
      await tester.pumpWidget(
        _wrap(const GenderStripe(gender: Gender.female, child: Text('x'))),
      );

      final border = decorationOf(tester)?.border as BorderDirectional?;
      expect(
        border?.start.color,
        Gender.female.color,
        reason: 'the stripe uses the gender colour',
      );
      expect(
        border?.start.width,
        GenderStripe.stripeWidth,
        reason: 'the stripe has the configured width',
      );
    });

    testWidgets('adds no stripe without a gender', (tester) async {
      await tester.pumpWidget(
        _wrap(const GenderStripe(gender: null, child: Text('x'))),
      );

      expect(decorationOf(tester), isNull, reason: 'no border for no gender');
      expect(find.text('x'), findsOneWidget, reason: 'child still renders');
    });
  });
}
