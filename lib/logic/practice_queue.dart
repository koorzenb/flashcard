import 'dart:math';

import '../models/word.dart';
import 'word_queue.dart';

/// Picks the word to practise next, at random, so that every word comes up
/// once before any word is repeated.
///
/// The queue remembers which words were shown rather than keeping a copy of
/// the words that are left.
class PracticeQueue extends WordQueue {
  PracticeQueue({Random? random}) : _random = random ?? Random();

  final Random _random;
  final Set<String> _shown = {};
  bool _startedOver = false;

  /// Moves on to another of [words].
  ///
  /// Returns `true` when every word had been shown and the round starts over.
  @override
  bool advance(List<Word> words) {
    _startedOver = false;
    if (words.isEmpty) _shown.clear();
    super.advance(words);
    return _startedOver;
  }

  @override
  Word pickNext(List<Word> words) {
    var candidates =
        words.where((word) => !_shown.contains(WordQueue.keyOf(word))).toList();
    if (candidates.isEmpty) {
      _startedOver = true;
      _shown.clear();
      candidates = othersThanCurrent(words);
    }

    final next = candidates[_random.nextInt(candidates.length)];
    _shown.add(WordQueue.keyOf(next));
    return next;
  }
}
