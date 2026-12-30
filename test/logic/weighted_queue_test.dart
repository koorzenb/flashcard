import 'dart:math';

import 'package:flashcard/logic/weighted_queue.dart';
import 'package:flashcard/models/word.dart';
import 'package:flutter_test/flutter_test.dart';

Word _word(String id, {int difficulty = 3}) => Word(
  id: id,
  native: 'native-$id',
  pronunciation: '',
  translation: 'translation-$id',
  difficulty: difficulty,
);

void main() {
  test('the hardest word is picked five times as often as the easiest', () {
    final words = [_word('easy', difficulty: 1), _word('hard', difficulty: 5)];
    final random = Random(1);
    var hard = 0;
    const draws = 6000;

    for (var i = 0; i < draws; i++) {
      // A new queue each time, so the previous word does not matter.
      final queue = WeightedQueue(random: random)..advance(words);
      if (queue.current!.id == 'hard') hard++;
    }

    expect(hard / (draws - hard), closeTo(5, 0.5), reason: '$hard of $draws');
  });

  test('never shows a word twice in a row, and still shows easy words', () {
    final words = [
      _word('easy', difficulty: 1),
      _word('medium'),
      _word('hard', difficulty: 5),
    ];
    final queue = WeightedQueue(random: Random(1));
    final shown = <String>{};

    for (var i = 0; i < 200; i++) {
      final previous = queue.current?.id;
      queue.advance(words);
      expect(queue.current!.id, isNot(previous), reason: 'draw $i');
      shown.add(queue.current!.id);
    }

    expect(shown, {'easy', 'medium', 'hard'}, reason: 'no word disappears');
  });

  test('does not repeat a word whose difficulty just changed', () {
    final queue = WeightedQueue()..advance([_word('a')]);

    queue.advance([_word('a', difficulty: 5), _word('b')]);

    expect(queue.current!.id, 'b', reason: 'a is still the same word');
  });

  test('keeps showing the only word', () {
    final word = _word('a');
    final queue = WeightedQueue()..advance([word]);

    queue.advance([word]);

    expect(queue.current, word, reason: 'there is nothing else to show');
  });

  test('has nothing to show without words', () {
    final queue = WeightedQueue()..advance([_word('a')]);

    queue.advance([]);

    expect(queue.current, isNull, reason: 'no words');
  });
}
