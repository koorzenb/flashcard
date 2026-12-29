import 'package:flashcard/logic/practice_queue.dart';
import 'package:flashcard/models/word.dart';
import 'package:flutter_test/flutter_test.dart';

Word _word(String id, {String? translation}) => Word(
  id: id,
  native: 'native-$id',
  pronunciation: '',
  translation: translation ?? 'translation-$id',
);

void main() {
  late PracticeQueue queue;
  final a = _word('a');
  final b = _word('b');
  final c = _word('c');

  setUp(() => queue = PracticeQueue());

  group('advance', () {
    test('shows every word once before starting over', () {
      final words = [a, b, c];
      final shown = <String>{};

      for (var i = 0; i < words.length; i++) {
        expect(queue.advance(words), isFalse, reason: 'round still going');
        shown.add(queue.current!.id);
      }

      expect(shown, {'a', 'b', 'c'}, reason: 'no word repeats in a round');
      expect(queue.advance(words), isTrue, reason: 'a new round starts');
    });

    test('does not repeat the last word when starting over', () {
      final words = [a, b];
      for (var i = 0; i < 40; i++) {
        final previous = queue.current?.id;
        queue.advance(words);
        expect(queue.current!.id, isNot(previous), reason: 'draw $i');
      }
    });

    test('keeps showing the only word', () {
      queue.advance([a]);

      expect(queue.advance([a]), isTrue, reason: 'one word is a full round');
      expect(queue.current, a, reason: 'there is nothing else to show');
    });

    test('has nothing to show without words', () {
      expect(queue.advance([]), isFalse, reason: 'no round to start over');
      expect(queue.current, isNull, reason: 'no words');
    });

    test('includes a word added during the round', () {
      queue.advance([a]);

      expect(queue.advance([a, b]), isFalse, reason: 'b was not shown yet');
      expect(queue.current, b, reason: 'only b is left in this round');
    });

    test('tells apart cached words that have no id', () {
      final first = Word(native: 'x', pronunciation: '', translation: '1');
      final second = Word(native: 'y', pronunciation: '', translation: '2');

      queue.advance([first, second]);

      expect(
        queue.advance([first, second]),
        isFalse,
        reason: 'the second word was not shown yet',
      );
    });
  });

  group('sync', () {
    test('shows the first word once it is added', () {
      queue.sync([]);
      expect(queue.current, isNull, reason: 'no words yet');

      queue.sync([a]);
      expect(queue.current, a, reason: 'the card appears without a restart');
    });

    test('keeps the current word when another is added', () {
      queue.sync([a]);
      queue.sync([a, b]);

      expect(queue.current, a, reason: 'the card must not jump');
    });

    test('refreshes the current word after an edit', () {
      final edited = _word('a', translation: 'edited');
      queue.sync([a]);
      queue.sync([edited]);

      expect(queue.current, edited, reason: 'the card shows the edit');
    });

    test('moves on when the current word is deleted', () {
      queue.sync([a]);
      queue.sync([b, c]);

      expect([b, c], contains(queue.current), reason: 'a no longer exists');
    });

    test('is empty again when the last word is deleted', () {
      queue.sync([a]);
      queue.sync([]);

      expect(queue.current, isNull, reason: 'nothing left to practise');
    });
  });
}
