/// Text normalisation for the word-list search.
///
/// Hebrew words are often stored with niqqud (vowel points) and other
/// combining marks, but typed into the search bar without them (or the other
/// way round). Both sides are normalised before comparing so that, for
/// example, searching `חושב` finds `חוֹשֵׁב`.
class SearchText {
  SearchText._();

  /// Removes Hebrew combining marks: cantillation (te'amim), niqqud, dagesh,
  /// rafe and the shin/sin dots. Hebrew punctuation that is not a combining
  /// mark (maqaf, paseq, sof pasuq, nun hafukha) is kept.
  static String stripNiqqud(String text) {
    if (text.isEmpty) return text;
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      if (!_isHebrewMark(rune)) buffer.writeCharCode(rune);
    }
    return buffer.toString();
  }

  /// Normalises [text] for comparison: strips niqqud, lower-cases, and trims.
  static String normalize(String text) =>
      stripNiqqud(text).toLowerCase().trim();

  /// Whether any of [fields] contains [query], ignoring niqqud and case.
  /// An empty (or whitespace-only) query matches everything.
  static bool matches(String query, Iterable<String> fields) {
    final needle = normalize(query);
    if (needle.isEmpty) return true;
    return fields.any((field) => normalize(field).contains(needle));
  }

  static bool _isHebrewMark(int rune) =>
      (rune >= 0x0591 && rune <= 0x05BD) || // cantillation, vowel points, meteg
      rune == 0x05BF || // rafe
      rune == 0x05C1 || // shin dot
      rune == 0x05C2 || // sin dot
      rune == 0x05C4 || // upper dot
      rune == 0x05C5 || // lower dot
      rune == 0x05C7; // qamats qatan
}
