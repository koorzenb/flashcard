import 'dart:math';

import '../models/word.dart';
import 'word_queue.dart';

/// Picks the word to practise next at random, with harder words more likely.
///
/// There are no rounds: any word can come up at any time, except the one that
/// was just shown.
class WeightedQueue extends WordQueue {
  WeightedQueue({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// How likely [word] is to be picked, relative to the other words. The
  /// hardest words are five times as likely as the easiest.
  static int weightOf(Word word) => word.difficulty;

  @override
  Word pickNext(List<Word> words) {
    final candidates = othersThanCurrent(words);
    final total = candidates.fold(0, (sum, word) => sum + weightOf(word));

    var remaining = _random.nextInt(total);
    for (final word in candidates) {
      remaining -= weightOf(word);
      if (remaining < 0) return word;
    }
    return candidates.last;
  }
}
