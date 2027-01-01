import 'package:flashcard/models/word_difficulty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recognizing makes a word one level easier, missing one harder', () {
    expect(WordDifficulty.after(3, recognized: true), 2);
    expect(WordDifficulty.after(3, recognized: false), 4);
  });

  test('stays within the easiest and hardest level', () {
    expect(WordDifficulty.after(1, recognized: true), 1);
    expect(WordDifficulty.after(5, recognized: false), 5);
  });
}
