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
    Color? colourOf(WidgetTester tester) => tester
        .widget<ColoredBox>(
          find.descendant(
            of: find.byType(GenderStripe),
            matching: find.byType(ColoredBox),
          ),
        )
        .color;

    testWidgets('paints the gender colour', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            height: 40,
            child: GenderStripe(gender: Gender.female),
          ),
        ),
      );

      expect(
        colourOf(tester),
        Gender.female.color,
        reason: 'the stripe uses the gender colour',
      );
      expect(
        tester.getSize(find.byType(GenderStripe)).width,
        GenderStripe.stripeWidth,
        reason: 'the stripe has the configured width',
      );
    });

    testWidgets('keeps its width but is transparent without a gender', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const SizedBox(height: 40, child: GenderStripe(gender: null))),
      );

      expect(
        colourOf(tester),
        Colors.transparent,
        reason: 'nothing visible for no gender',
      );
      expect(
        tester.getSize(find.byType(GenderStripe)).width,
        GenderStripe.stripeWidth,
        reason: 'the slot is reserved so rows line up',
      );
    });
  });

  group('StripedRow', () {
    testWidgets('stretches the stripe to the content height', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Align(
            alignment: Alignment.topLeft,
            child: StripedRow(
              stripe: GenderStripe(gender: Gender.male),
              child: SizedBox(height: 60, child: Text('x')),
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(GenderStripe)).height,
        60,
        reason: 'the stripe matches the row height',
      );
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(GenderStripe),
                matching: find.byType(ColoredBox),
              ),
            )
            .height,
        60 - 2 * GenderStripe.verticalInset,
        reason: 'the bar is inset at the top and bottom',
      );
      expect(find.text('x'), findsOneWidget, reason: 'content still renders');
    });
  });
}
