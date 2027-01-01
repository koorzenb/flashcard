import 'dart:io';

import 'package:flashcard/logic/word_logic.dart';
import 'package:flashcard/models/word.dart';
import 'package:flashcard/storage/word_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../test_helper.dart';

const kTestDataFolder = './test_data_word_logic';

void main() {
  setUpAll(() async {
    TestsHelper.deleteTestDataFolder(kTestDataFolder);
    Hive.init(Directory(kTestDataFolder).path);
    await WordStorage.init(kTestDataFolder);
  });

  tearDownAll(() async {
    await Hive.close();
    TestsHelper.deleteTestDataFolder(kTestDataFolder);
  });

  group('addWord() -', () {
    test('adds, sorts and caches', () {
      final words = [
        Word(
          native: 'wordB',
          pronunciation: 'pronunciationB',
          translation: 'translationB',
        ),
      ];

      WordLogic.addWord(
        Word(
          native: 'wordA',
          pronunciation: 'pronunciationA',
          translation: 'translationA',
        ),
        words,
      );

      final expectedWords = [
        Word(
          native: 'wordA',
          pronunciation: 'pronunciationA',
          translation: 'translationA',
        ),
        Word(
          native: 'wordB',
          pronunciation: 'pronunciationB',
          translation: 'translationB',
        ),
      ];

      expect(
        WordStorage.box.words[0].translation,
        expectedWords[0].translation,
        reason:
            'should add a word to the list, sort the list and save to storage',
      );
    });
  });

  group('updateWord() -', () {
    Word word(String id, {String native = 'typo', int difficulty = 3}) => Word(
      id: id,
      native: native,
      pronunciation: '',
      translation: id,
      difficulty: difficulty,
    );

    test('an edit keeps a difficulty that changed in the meantime', () {
      final beforeReview = word('a');
      final words = [beforeReview.withDifficulty(4), word('b')];

      final isUpdated = WordLogic.updateWord(
        word('a', native: 'fixed', difficulty: beforeReview.difficulty),
        words,
      );

      final expected = word('a', native: 'fixed', difficulty: 4);
      expect(isUpdated, isTrue, reason: 'the word is in the list');
      expect(words, [expected, word('b')], reason: 'edited, and still missed');
      expect(WordStorage.box.words.first, expected, reason: 'cached as well');
    });

    test('a word that is not in the list changes nothing', () {
      final words = [word('b')];

      expect(WordLogic.updateWord(word('a'), words), isFalse);
      expect(words, [word('b')], reason: 'nothing to replace');
    });
  });

  group('initializeWords() -', () {
    late List<Word> _database;
    late List<Word> _passedWords;

    setUp(() {
      _database = [
        Word(
          native: 'word2',
          pronunciation: 'pronunciation2',
          translation: 'translation2',
        ),
        Word(
          native: 'word1',
          pronunciation: 'pronunciation1',
          translation: 'translation1',
        ),
        Word(
          native: 'word3',
          pronunciation: 'pronunciation3',
          translation: 'translation3',
        ),
      ];

      _passedWords = [
        Word(
          native: 'word4',
          pronunciation: 'pronunciation4',
          translation: 'translation4',
        ),
        Word(
          native: 'word5',
          pronunciation: 'pronunciation5',
          translation: 'translation5',
        ),
        Word(
          native: 'word6',
          pronunciation: 'pronunciation6',
          translation: 'translation6',
        ),
      ];
    });

    test('no words provided and no words on database', () async {
      final words = await WordLogic.initializeWords([], () async => []);

      expect(words, isEmpty, reason: 'no stand-in word for an empty list');
    });

    test('a blank word cached by an earlier version is dropped', () async {
      final blank = Word(native: '', pronunciation: '', translation: '');

      final words = await WordLogic.initializeWords([
        blank,
        ..._passedWords,
      ], () async => []);

      expect(words, _passedWords, reason: 'only the real words are kept');
    });

    test('a cache with only a blank word counts as empty', () async {
      final blank = Word(native: '', pronunciation: '', translation: '');

      final words = await WordLogic.initializeWords([
        blank,
      ], () async => _database.toList());

      expect(words.length, 3, reason: 'should fetch the words instead');
    });

    test('no words provided and words on database', () async {
      final words = await WordLogic.initializeWords(
        [],
        () async => _database.toList(),
      );

      expect(
        words[0].native,
        _database[1].native,
        reason: 'should return words from database and have it sorted',
      );
    });

    test('words provided and no words on database', () async {
      final words = await WordLogic.initializeWords(
        _passedWords.toList(),
        () async => [],
      );

      expect(
        words[0].native,
        _passedWords[0].native,
        reason: 'should return words from provided list and have it sorted',
      );
    });

    test('words provided and words on database', () async {
      final words = await WordLogic.initializeWords(
        _passedWords.toList(),
        () async => _database,
      );

      expect(
        words[0].native,
        _passedWords[0].native,
        reason: 'should return words from provided list and have it sorted',
      );
    });
  });
}
