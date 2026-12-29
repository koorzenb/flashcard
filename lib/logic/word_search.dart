import '../models/word.dart';
import '../models/word_group.dart';
import 'search_text.dart';

/// Looks words up by their translation or their Hebrew.
class WordSearch {
  WordSearch._();

  /// The groups in [words] with at least one form matching [query]. A hit on
  /// one form brings in the whole group, so linked forms always show together.
  /// A blank query returns every group.
  static List<WordGroup> find(List<Word> words, String query) =>
      WordGroup.matching(
        words,
        words.where(
          (word) => SearchText.matches(query, [word.translation, word.native]),
        ),
      );
}
