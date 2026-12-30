import 'package:flashcard/logic/card_review.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late CardReview review;

  setUp(() {
    now = DateTime(2026);
    review = CardReview(now: () => now);
  });

  void wait(Duration duration) => now = now.add(duration);

  test('moving on after the time ran out counts as missed', () {
    wait(const Duration(seconds: 7));

    expect(review.countsAsMissed, isTrue, reason: 'not tapped in time');
  });

  test('a recognized word is never missed', () {
    wait(const Duration(seconds: 2));
    review.recognize();
    wait(const Duration(seconds: 10));

    expect(review.isRecognized, isTrue);
    expect(review.countsAsMissed, isFalse, reason: 'it was tapped in time');
  });

  test('a card left alone for over 30 seconds does not count', () {
    wait(const Duration(seconds: 34));
    expect(review.countsAsMissed, isTrue, reason: '30 s after the 4 s circle');

    wait(const Duration(seconds: 1));
    expect(review.countsAsMissed, isFalse, reason: 'the user stepped away');
  });
}
