import 'dart:async';

import 'package:flashcard/controllers/word_controller.dart';
import 'package:flashcard/models/word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final a = Word(id: 'a', native: 'א', pronunciation: '', translation: 'a');
  final b = Word(id: 'b', native: 'ב', pronunciation: '', translation: 'b');

  test('is loading, with no words, until the fetch completes', () async {
    final fetch = Completer<List<Word>>();
    final controller = WordController.from([], () => fetch.future);

    expect(controller.isLoading, isTrue, reason: 'fetch still running');
    expect(controller.words, isEmpty, reason: 'safe to search while loading');

    fetch.complete([]);
    await controller.loaded;

    expect(controller.isLoading, isFalse, reason: 'fetch completed');
    expect(controller.currentWord, isNull, reason: 'the user has no words');
  });

  test('a single cached word is shown on the card', () async {
    final controller = WordController.from([a], () async => []);
    await controller.loaded;

    expect(controller.currentWord, a, reason: 'one word is enough');
  });

  test('a failed fetch leaves an empty, usable list', () async {
    final controller = WordController.from(
      [],
      () async => throw StateError(''),
    );
    await controller.loaded;

    expect(controller.isLoading, isFalse, reason: 'must not load forever');
    expect(controller.words, isEmpty, reason: 'nothing was fetched');
    expect(controller.nextWord, returnsNormally, reason: 'must not throw');
  });

  test('nextWord moves on to another word', () async {
    final controller = WordController.from([a, b], () async => []);
    await controller.loaded;
    final first = controller.currentWord;

    controller.nextWord();

    expect(controller.currentWord, isNot(first), reason: 'moved on');
  });

  group('reviewWord', () {
    late List<Word> saved;
    late List<Word> savedList;

    Future<WordController> load(List<Word> words) async {
      saved = [];
      savedList = [];
      final controller = WordController.from(
        words,
        () async => [],
        saveReview: (words, reviewed) {
          savedList = words.toList();
          saved.add(reviewed);
        },
      );
      await controller.loaded;
      return controller;
    }

    test('a recognized word becomes easier and is saved', () async {
      final controller = await load([a]);

      controller.reviewWord(recognized: true);

      expect(controller.currentWord!.difficulty, 2, reason: 'one easier');
      expect(controller.words.single.difficulty, 2, reason: 'list follows');
      expect(saved.single.difficulty, 2, reason: 'sent to be saved');
      expect(savedList.single.difficulty, 2, reason: 'cache gets the change');
    });

    test('a missed word becomes harder and stays on the card', () async {
      final controller = await load([a, b]);
      final id = controller.currentWord!.id;

      controller.reviewWord(recognized: false);

      expect(controller.currentWord!.id, id, reason: 'the card must not jump');
      expect(controller.currentWord!.difficulty, 4, reason: 'one harder');
      expect(
        controller.words.where((word) => word.id != id).single.difficulty,
        3,
        reason: 'the other word was not reviewed',
      );
    });

    test('saves nothing when the difficulty stays the same', () async {
      final controller = await load([a.withDifficulty(1)]);

      controller.reviewWord(recognized: true);

      expect(saved, isEmpty, reason: 'already the easiest');
    });

    test('does nothing without words', () async {
      final controller = await load([]);

      controller.reviewWord(recognized: true);

      expect(saved, isEmpty, reason: 'there was nothing to review');
    });
  });
}
