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
    expect(controller.nextWord(), isFalse, reason: 'must not throw');
  });

  test('nextWord goes through the words and reports starting over', () async {
    final controller = WordController.from([a, b], () async => []);
    await controller.loaded;
    final first = controller.currentWord;

    expect(controller.nextWord(), isFalse, reason: 'second word of two');
    expect(controller.currentWord, isNot(first), reason: 'moved on');
    expect(controller.nextWord(), isTrue, reason: 'all words were shown');
  });
}
