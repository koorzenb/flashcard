import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flashcard/widgets/niqqud_reference_card.dart';

/// Mirrors `NiqqudReferenceData._isBaseLetter` so the test can compute the
/// expected number of letter clusters without reaching into private members.
int _baseLetterCount(String row) {
  var count = 0;
  for (final rune in row.runes) {
    if ((rune >= 0x05D0 && rune <= 0x05EA) ||
        (rune >= 0x05F0 && rune <= 0x05F4)) {
      count++;
    }
  }
  return count;
}

int _expectedChipCount() =>
    NiqqudReferenceData.rows.fold(0, (sum, row) => sum + _baseLetterCount(row));

void main() {
  // Load the bundled Hebrew font from disk so glyph widths match production.
  // (The font is declared under `flutter.fonts`, which the test asset bundle
  // does not expose, so rootBundle cannot serve it. Reading the file directly
  // mirrors what the app renders, including the family's Regular-only asset.)
  setUpAll(() async {
    final bytes = await File('fonts/NotoSansHebrew-Regular.ttf').readAsBytes();
    final loader = FontLoader('Noto Sans Hebrew');
    loader.addFont(Future<ByteData>.value(bytes.buffer.asByteData()));
    await loader.load();
  });

  testWidgets('rows fit on a single line, are centered, and chips are shrunk', (
    WidgetTester tester,
  ) async {
    // Render comfortably wide so the header (whose default titleMedium is
    // unrelated to this change) does not overflow. Chip widths are intrinsic,
    // so the row-fit assertions below are valid at any narrower screen too.
    const cardWidth = 600.0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: cardWidth,
              child: NiqqudReferenceCard(onClose: () {}),
            ),
          ),
        ),
      ),
    );

    final card = find.byType(NiqqudReferenceCard);

    // 1) No horizontal scrolling: every keyboard row lives on one line.
    expect(find.byType(SingleChildScrollView), findsNothing);

    // 2) Every letter cluster renders as a chip.
    final chips = find.descendant(of: card, matching: find.byType(Chip));
    expect(chips, findsNWidgets(_expectedChipCount()));

    // 3) Chips are shrunk: the non-interactive 48px tap-target minimum is
    //    dropped, the default inner label padding is removed, and the outer
    //    padding is well below the original 20px (horizontal: 10 each side).
    for (var i = 0; i < chips.evaluate().length; i++) {
      final chip = tester.widget<Chip>(chips.at(i));
      expect(
        chip.materialTapTargetSize,
        equals(MaterialTapTargetSize.shrinkWrap),
      );
      expect(chip.labelPadding!.resolve(TextDirection.ltr).horizontal, 0);
      expect(chip.padding!.resolve(TextDirection.ltr).horizontal, lessThan(20));
    }

    // 4) Collect the three keyboard rows (ancestor Rows of the chips). The
    //    header row has no chips, so it is excluded automatically.
    final rowsByKeyElement = <Element, Finder>{};
    for (var i = 0; i < chips.evaluate().length; i++) {
      final rowFinder = find.ancestor(
        of: chips.at(i),
        matching: find.byType(Row),
      );
      final rowElement = rowFinder.evaluate().single;
      rowsByKeyElement[rowElement] = rowFinder;
    }
    expect(rowsByKeyElement.length, equals(NiqqudReferenceData.rows.length));

    // Each data row is right-to-left and centered within the card width, so
    // rows with fewer clusters sit in the middle instead of hugging the edge.
    for (final rowFinder in rowsByKeyElement.values) {
      final row = tester.widget<Row>(rowFinder);
      expect(row.mainAxisAlignment, equals(MainAxisAlignment.center));
      expect(row.textDirection, equals(TextDirection.rtl));
    }

    // 5) Each row fits within a typical small phone (~360dp). The usable row
    //    width is 360 - 8 (form padding) - 32 (card padding) = 320px. Chip
    //    widths are intrinsic, so if they fit here they fit on any narrower
    //    device too. Rows that don't fill 320px are centered via step 4 above,
    //    which is exactly the "extra space" case to center-align.
    const narrowPhoneContentWidth = 320.0;
    final rowWidths = <double>[];
    for (final rowFinder in rowsByKeyElement.values) {
      final chipsInRow = find.descendant(
        of: rowFinder,
        matching: find.byType(Chip),
      );
      final chipCount = chipsInRow.evaluate().length;
      var occupied = 0.0;
      for (var i = 0; i < chipCount; i++) {
        occupied += tester.renderObject<RenderBox>(chipsInRow.at(i)).size.width;
      }
      occupied += 4.0 * chipCount; // the 4px SizedBox spacers between chips
      rowWidths.add(occupied);
      expect(
        occupied,
        lessThanOrEqualTo(narrowPhoneContentWidth),
        reason: 'a row should fit on a single line even on a small phone',
      );
    }

    // 6) The rows are not all equally wide, so at least one row has extra space
    //    to be centered in (otherwise centering would be a no-op).
    expect(rowWidths.toSet().length, greaterThan(1));
  });
}
