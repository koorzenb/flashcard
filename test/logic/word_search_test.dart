import 'package:flashcard/logic/word_search.dart';
import 'package:flashcard/models/word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final he = Word(
    id: 'm1',
    native: 'חוֹשֵׁב',
    pronunciation: 'choshev',
    translation: '(he) thinks',
  );
  final she = Word(
    id: 'f1',
    native: 'חוֹשֶׁבֶת',
    pronunciation: 'choshevet',
    translation: '(she) thinks',
    groupId: 'm1',
  );
  final sleep = Word(
    id: 's1',
    native: 'לִישׁוֹן',
    pronunciation: 'lishon',
    translation: '(to) Sleep',
  );
  final words = [he, she, sleep];

  test('finds a word by its English, ignoring case', () {
    expect(WordSearch.find(words, 'sleep').single.forms, [
      sleep,
    ], reason: 'translation matches');
  });

  test('finds a word by its Hebrew typed without niqqud', () {
    expect(WordSearch.find(words, 'לישון').single.forms, [
      sleep,
    ], reason: 'niqqud is ignored');
  });

  test('a hit on one form shows the whole group', () {
    expect(WordSearch.find(words, 'she').single.forms, [
      he,
      she,
    ], reason: 'linked forms stay together');
  });

  test('a blank query returns everything', () {
    expect(WordSearch.find(words, ' ').length, 2, reason: 'nothing filtered');
  });

  test('nothing matches, or there are no words', () {
    expect(WordSearch.find(words, 'zebra'), isEmpty, reason: 'no match');
    expect(WordSearch.find([], 'sleep'), isEmpty, reason: 'no words');
  });
}
