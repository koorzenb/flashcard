import 'package:flashcard/logic/search_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pointed = 'חוֹשֵׁב'; // with holam, tsere and shin dot
  const plain = 'חושב';

  group('stripNiqqud', () {
    test('removes vowel points and shin/sin dots', () {
      expect(SearchText.stripNiqqud(pointed), plain);
      expect(SearchText.stripNiqqud('שָׂמֵחַ'), 'שמח');
    });

    test('removes dagesh and cantillation', () {
      expect(SearchText.stripNiqqud('בְּרֵאשִׁ֖ית'), 'בראשית');
    });

    test('keeps maqaf and non-Hebrew text', () {
      expect(SearchText.stripNiqqud('כָּל־הָעָם'), 'כל־העם');
      expect(SearchText.stripNiqqud('(he) thinks'), '(he) thinks');
    });
  });

  group('matches', () {
    test('plain query finds a pointed word', () {
      expect(SearchText.matches(plain, [pointed]), isTrue);
    });

    test('pointed query finds a plain word', () {
      expect(SearchText.matches(pointed, [plain]), isTrue);
    });

    test('partial query matches inside a pointed word', () {
      expect(SearchText.matches('וש', [pointed]), isTrue);
    });

    test('English search ignores case', () {
      expect(SearchText.matches('god', ['God saves']), isTrue);
    });

    test('checks every field', () {
      expect(SearchText.matches(plain, ['(he) thinks', pointed]), isTrue);
      expect(SearchText.matches('sleep', ['(he) thinks', pointed]), isFalse);
    });

    test('empty query matches everything', () {
      expect(SearchText.matches('', [pointed]), isTrue);
      expect(SearchText.matches('  ', [pointed]), isTrue);
    });
  });
}
