import 'word.dart';

/// One meaning in the word list, with every form the user has entered for it
/// (for example the masculine and feminine forms of a verb).
///
/// Forms are linked through [Word.groupKey]. A word that is not linked to any
/// other word becomes a group with a single form.
class WordGroup {
  /// Matches a leading parenthetical such as "(he) " or "(she) ".
  static final RegExp _leadingParenthetical = RegExp(r'^\s*\([^)]*\)\s*');

  final String key;
  final List<Word> forms;

  const WordGroup({required this.key, required this.forms});

  bool get hasMultipleForms => forms.length > 1;

  /// The heading shown for the group.
  ///
  /// A single form keeps its translation as it is. With several forms the
  /// leading parenthetical that tells them apart ("(he)", "(she)") is removed
  /// from the first form's translation, so "(he) is reading" reads
  /// "is reading".
  String get meaning {
    final translation = forms.first.translation;
    if (!hasMultipleForms) {
      return translation;
    }
    final stripped = translation.replaceFirst(_leadingParenthetical, '');
    return stripped.isEmpty ? translation : stripped;
  }

  /// Groups [words] by [Word.groupKey], keeping the order in which each group
  /// first appears, and the order of forms within a group.
  static List<WordGroup> fromWords(Iterable<Word> words) {
    final byKey = <String, List<Word>>{};
    for (final word in words) {
      byKey.putIfAbsent(word.groupKey, () => <Word>[]).add(word);
    }
    return byKey.entries
        .map((entry) => WordGroup(key: entry.key, forms: entry.value))
        .toList();
  }

  /// Groups [allWords], keeping only groups with at least one form in
  /// [matches], so a search hit on one form shows the whole group.
  static List<WordGroup> matching(
    Iterable<Word> allWords,
    Iterable<Word> matches,
  ) {
    final keys = matches.map((word) => word.groupKey).toSet();
    return fromWords(allWords.where((word) => keys.contains(word.groupKey)));
  }
}
