/// How hard a word is to recognize, from [easiest] to [hardest].
///
/// A word carries the difficulty itself. How often a word is shown is worked
/// out from it when a card is picked, so that can change without touching
/// saved words.
abstract final class WordDifficulty {
  static const int easiest = 1;
  static const int hardest = 5;

  /// A word that was never reviewed.
  static const int initial = 3;

  /// Reads a persisted value: [initial] when it is missing or not a number,
  /// and the nearest valid level when it is out of range.
  static int parse(dynamic value) =>
      value is num && value.isFinite
          ? value.round().clamp(easiest, hardest)
          : initial;

  /// The difficulty after a review of a word at [current].
  static int after(int current, {required bool recognized}) =>
      (recognized ? current - 1 : current + 1).clamp(easiest, hardest);
}
