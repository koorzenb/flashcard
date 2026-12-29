import 'dart:math';

import '../models/word.dart';

/// Picks the word to practise next, at random, so that every word comes up
/// once before any word is repeated.
///
/// The queue remembers which words were shown rather than keeping a copy of
/// the words that are left. It is given the live list each time, so a word
/// that was added, edited or deleted since the last card is always respected.
class PracticeQueue {
  PracticeQueue({Random? random}) : _random = random ?? Random();

  final Random _random;
  final Set<String> _shown = {};
  Word? _current;

  /// The word on display, or `null` when there is nothing to practise.
  Word? get current => _current;

  /// Moves on to another of [words].
  ///
  /// Returns `true` when every word had been shown and the round starts over.
  bool advance(List<Word> words) {
    if (words.isEmpty) {
      _shown.clear();
      _current = null;
      return false;
    }

    var candidates =
        words.where((word) => !_shown.contains(_keyOf(word))).toList();
    final startedOver = candidates.isEmpty;
    if (startedOver) {
      _shown.clear();
      final previous = _current;
      candidates =
          words
              .where((word) => previous == null || !_isSame(word, previous))
              .toList();
      // Only one word to practise: repeating it is the only option.
      if (candidates.isEmpty) candidates = words;
    }

    final next = candidates[_random.nextInt(candidates.length)];
    _shown.add(_keyOf(next));
    _current = next;
    return startedOver;
  }

  /// Brings [current] in line with [words] after the list changed.
  ///
  /// An edited word is refreshed in place. When the current word is gone, or
  /// there was none yet, another word is picked.
  void sync(List<Word> words) {
    final previous = _current;
    if (previous != null) {
      final index = words.indexWhere((word) => _isSame(word, previous));
      if (index != -1) {
        _current = words[index];
        return;
      }
    }
    advance(words);
  }

  static bool _isSame(Word a, Word b) => _keyOf(a) == _keyOf(b);

  /// The document id, or the text for a cached record that has none.
  static String _keyOf(Word word) =>
      word.id.isNotEmpty ? word.id : '${word.native}|${word.translation}';
}
