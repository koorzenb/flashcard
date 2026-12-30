/// One showing of a flash card, from the moment the word appears.
///
/// A word is recognized when the card is tapped within [recognitionTime].
/// Otherwise it is missed, unless the card was left alone for so long that
/// the user has probably stepped away.
class CardReview {
  /// How long the user has to recognize the word.
  static const Duration recognitionTime = Duration(seconds: 4);

  /// How long after [recognitionTime] moving on still counts as a miss.
  static const Duration awayLimit = Duration(seconds: 30);

  CardReview({DateTime Function() now = DateTime.now})
    : _now = now,
      _shownAt = now();

  final DateTime Function() _now;
  final DateTime _shownAt;
  bool _isRecognized = false;

  bool get isRecognized => _isRecognized;

  /// The user tapped the card in time.
  void recognize() => _isRecognized = true;

  /// Whether moving on to the next card now makes this word a missed one.
  bool get countsAsMissed =>
      !_isRecognized &&
      _now().difference(_shownAt) <= recognitionTime + awayLimit;
}
