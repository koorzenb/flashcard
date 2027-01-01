import '../models/word.dart';
import '../storage/word_storage.dart';

class WordLogic {
  WordLogic._();

  /// Adds [word] to [words], keeps the list sorted, and caches it.
  static void addWord(Word word, List<Word> words) {
    words.add(word);
    words.sort((a, b) => a.translation.compareTo(b.translation));
    WordStorage.box.words = words.toList();
  }

  /// Replaces the word that [edited] is an edit of, and caches the list.
  ///
  /// The word keeps the difficulty it has in [words]: a review may have changed
  /// it after the edit was started. Returns `false` when it is not in the list.
  static bool updateWord(Word edited, List<Word> words) {
    final index = words.indexWhere((word) => word.id == edited.id);
    if (index == -1) return false;
    words[index] = edited.withDifficulty(words[index].difficulty);
    WordStorage.box.words = words.toList();
    return true;
  }

  /// The user's words: the cached [words], or those from [fetchWords] when
  /// nothing is cached. Empty when the user has no words yet.
  static Future<List<Word>> initializeWords(
    List<Word> words,
    Future<List<Word>> Function() fetchWords,
  ) async {
    final cachedWords = words.where((word) => !_isBlank(word)).toList();
    if (cachedWords.isNotEmpty) return cachedWords;

    final fetchedWords = await fetchWords();
    if (fetchedWords.isNotEmpty) {
      fetchedWords.sort((a, b) => a.translation.compareTo(b.translation));
      WordStorage.box.words = fetchedWords;
    }
    return fetchedWords;
  }

  /// Earlier versions stood in a blank word for an empty list, and cached it
  /// along with the first word the user added.
  static bool _isBlank(Word word) =>
      word.id.isEmpty && word.native.isEmpty && word.translation.isEmpty;
}
