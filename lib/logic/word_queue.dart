import '../models/word.dart';

/// Holds the word on display and decides which word follows it.
///
/// A queue never keeps a copy of the list. It is given the live list each
/// time, so a word that was added, edited or deleted since the last card is
/// always respected.
abstract class WordQueue {
  Word? _current;

  /// The word on display, or `null` when there is nothing to practise.
  Word? get current => _current;

  /// Picks the word to show next from [words], which is never empty.
  Word pickNext(List<Word> words);

  /// Moves on to another of [words].
  void advance(List<Word> words) {
    _current = words.isEmpty ? null : pickNext(words);
  }

  /// Brings [current] in line with [words] after the list changed.
  ///
  /// An edited word is refreshed in place. When the current word is gone, or
  /// there was none yet, another word is picked.
  void sync(List<Word> words) {
    final previous = _current;
    if (previous != null) {
      final index = words.indexWhere((word) => isSame(word, previous));
      if (index != -1) {
        _current = words[index];
        return;
      }
    }
    advance(words);
  }

  /// The [words] other than [current], or all of them when there is no other.
  List<Word> othersThanCurrent(List<Word> words) {
    final previous = _current;
    if (previous == null) return words;
    final others = words.where((word) => !isSame(word, previous)).toList();
    return others.isEmpty ? words : others;
  }

  /// Whether [a] and [b] are the same word, possibly before and after an edit.
  static bool isSame(Word a, Word b) => keyOf(a) == keyOf(b);

  /// The document id, or the text for a cached record that has none.
  static String keyOf(Word word) =>
      word.id.isNotEmpty ? word.id : '${word.native}|${word.translation}';
}
