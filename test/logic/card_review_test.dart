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

  void letTimeRunOut() {
    wait(CardReview.recognitionTime);
    review.runOut();
  }

  test('a word tapped in time is recognized', () {
    review.recognize();
    wait(const Duration(minutes: 5));

    expect(review.isRecognized, isTrue);
    expect(review.takeResult(), isTrue, reason: 'however long it stays open');
  });

  test('a word is missed once the time ran out', () {
    letTimeRunOut();

    expect(review.isGuessing, isFalse, reason: 'the answer can be shown');
    expect(review.takeResult(), isFalse, reason: 'not tapped in time');
  });

  test('leaving while still guessing scores nothing', () {
    wait(const Duration(seconds: 2));

    expect(review.takeResult(), isNull, reason: 'the user had no full chance');
  });

  test('a word is scored only once', () {
    review.recognize();
    review.takeResult();
    expect(review.takeResult(), isNull, reason: 'recognized already counted');

    review = CardReview(now: () => now);
    letTimeRunOut();
    review.takeResult();
    expect(review.takeResult(), isNull, reason: 'missed already counted');
  });

  test('a recognized word can be corrected to missed', () {
    review.recognize();
    wait(const Duration(minutes: 5));
    review.reject();

    expect(
      review.takeResult(),
      isFalse,
      reason: 'the user said so, however long they looked at the answer',
    );
  });

  test('only a recognized word can be corrected', () {
    review.reject();

    expect(review.isGuessing, isTrue, reason: 'there is no answer to correct');
    expect(review.takeResult(), isNull, reason: 'nothing to score yet');
  });

  test('a tap after the time ran out does not count as recognized', () {
    letTimeRunOut();
    review.recognize();

    expect(review.takeResult(), isFalse, reason: 'the answer was visible');
  });

  test('a recognized word cannot run out of time', () {
    review.recognize();
    review.runOut();

    expect(review.takeResult(), isTrue, reason: 'it was tapped in time');
  });

  test('a card left alone for over 30 seconds does not count', () {
    letTimeRunOut();
    wait(CardReview.awayLimit + const Duration(seconds: 1));

    expect(review.takeResult(), isNull, reason: 'the user stepped away');
  });

  test('moving on exactly 30 seconds later still counts as missed', () {
    letTimeRunOut();
    wait(CardReview.awayLimit);

    expect(review.takeResult(), isFalse, reason: 'within the limit');
  });
}
