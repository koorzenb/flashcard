import 'package:flashcard/models/gender.dart';
import 'package:flashcard/models/word_attributes.dart';
import 'package:flashcard/widgets/word_attributes_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hosts [WordAttributesInput] with its value kept in local state, the way
/// the details screen does.
class _Host extends StatefulWidget {
  final WordAttributes initial;

  const _Host(this.initial);

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late WordAttributes attributes = widget.initial;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: WordAttributesInput(
        attributes: attributes,
        onChanged: (value) => setState(() => attributes = value),
      ),
    ),
  );
}

void main() {
  Set<Gender> selectedGenders(WidgetTester tester) =>
      tester
          .widget<SegmentedButton<Gender>>(find.byType(SegmentedButton<Gender>))
          .selected;

  WordAttributes current(WidgetTester tester) =>
      tester.state<_HostState>(find.byType(_Host)).attributes;

  testWidgets('offers only masculine and feminine', (tester) async {
    await tester.pumpWidget(const _Host(WordAttributes.blank()));

    expect(find.text('Masculine'), findsOneWidget, reason: 'male option');
    expect(find.text('Feminine'), findsOneWidget, reason: 'female option');
    expect(find.text('Neutral'), findsNothing, reason: 'neutral was removed');
  });

  testWidgets('starts with no gender selected', (tester) async {
    await tester.pumpWidget(const _Host(WordAttributes.blank()));

    expect(selectedGenders(tester), isEmpty, reason: 'no default gender');
  });

  testWidgets('selects a gender and can switch between them', (tester) async {
    await tester.pumpWidget(const _Host(WordAttributes.blank()));

    await tester.tap(find.text('Feminine'));
    await tester.pumpAndSettle();
    expect(current(tester).gender, Gender.female, reason: 'female picked');

    await tester.tap(find.text('Masculine'));
    await tester.pumpAndSettle();
    expect(current(tester).gender, Gender.male, reason: 'switched to male');
  });

  testWidgets('cannot clear a chosen gender', (tester) async {
    await tester.pumpWidget(
      const _Host(WordAttributes(gender: Gender.male, isPlural: false)),
    );

    await tester.tap(find.text('Masculine'));
    await tester.pumpAndSettle();

    expect(
      current(tester).gender,
      Gender.male,
      reason: 'tapping the selected gender again keeps it selected',
    );
    expect(selectedGenders(tester), {Gender.male}, reason: 'still shown');
  });
}
