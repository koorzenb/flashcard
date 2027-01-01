/// One showing of a flash card, from the moment the word appears.
///
/// A word is recognized when the card is tapped within [recognitionTime],
/// unless the user then sees from the answer that they had it wrong.
/// Otherwise it is missed, unless the card was left alone for so long that
/// the user has probably stepped away.
class CardReview {
  /// How long the user has to recognize the word.
  static const Duration recognitionTime = Duration(seconds: 4);

  /// How long after [recognitionTime] moving on still counts as a miss.
  static const Duration awayLimit = Duration(seconds: 30);

  /// How long taps are ignored after the card changed, so that the second tap
  /// of a double tap does not answer a new word or skip the answer.
  static const Duration doubleTapGuard = Duration(milliseconds: 500);

  CardReview({DateTime Function() now = DateTime.now})
    : _now = now,
      _shownAt = now();

  final DateTime Function() _now;
  final DateTime _shownAt;
  _Stage _stage = _Stage.guessing;
  bool _isScored = false;

  /// Whether the user still has time to recognize the word.
  bool get isGuessing => _stage == _Stage.guessing;

  bool get isRecognized => _stage == _Stage.recognized;

  /// The user tapped the card. Only counts while there is still time, and not
  /// within [doubleTapGuard] of the word appearing.
  void recognize() {
    if (!isGuessing || _now().difference(_shownAt) < doubleTapGuard) return;
    _stage = _Stage.recognized;
  }

  /// The user thought they recognized the word, but the answer shows they had
  /// it wrong.
  void reject() {
    if (isRecognized) _stage = _Stage.rejected;
  }

  /// The time to recognize the word ran out.
  void runOut() {
    if (isGuessing) _stage = _Stage.ranOut;
  }

  /// What to score the word as now that the user moves on or leaves the card:
  /// `true` for recognized, `false` for missed.
  ///
  /// Returns `null` when there is nothing to score: the user is still
  /// guessing, has stepped away, or the word was already scored. So a word is
  /// scored at most once, however often this is called.
  bool? takeResult() {
    if (_isScored || isGuessing) return null;
    if (_stage == _Stage.ranOut &&
        _now().difference(_shownAt) > recognitionTime + awayLimit) {
      return null;
    }
    _isScored = true;
    return isRecognized;
  }
}

enum _Stage { guessing, recognized, rejected, ranOut }
