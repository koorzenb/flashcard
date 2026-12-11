import 'package:flashcard/models/gender.dart';
import 'package:flashcard/models/word.dart';
import 'package:flashcard/models/word_attributes.dart';
import 'package:flashcard/models/word_group.dart';
import 'package:flutter_test/flutter_test.dart';

Word _word(
  String id,
  String translation, {
  String groupId = '',
  Gender? gender,
}) => Word(
  id: id,
  native: id,
  pronunciation: '',
  translation: translation,
  groupId: groupId,
  attributes: WordAttributes(gender: gender, isPlural: false),
);

void main() {
  final masculine = _word('m1', '(he) is reading', gender: Gender.male);
  final feminine = _word(
    'f1',
    '(she) is reading',
    groupId: 'm1',
    gender: Gender.female,
  );
  final sleep = _word('s1', '(to) sleep');
  final yeshua = _word('y1', 'God saves', gender: Gender.male);

  group('WordGroup.fromWords', () {
    test('links forms that share a group key', () {
      final groups = WordGroup.fromWords([masculine, feminine, sleep]);

      expect(groups.length, 2, reason: 'the two reading forms are one group');
      expect(
        groups.first.forms,
        [masculine, feminine],
        reason: 'forms keep their list order within the group',
      );
      expect(groups.last.forms, [sleep], reason: 'unlinked word stands alone');
    });

    test('works when the feminine form was entered first', () {
      final first = _word('f2', '(she) is writing', gender: Gender.female);
      final second = _word(
        'm2',
        '(he) is writing',
        groupId: 'f2',
        gender: Gender.male,
      );

      final groups = WordGroup.fromWords([first, second]);

      expect(
        groups.single.forms,
        [first, second],
        reason: 'no gender is assumed to come first',
      );
    });

    test('keeps forms together after the first form is deleted', () {
      final third = _word('x1', '(they) are reading', groupId: 'm1');

      final groups = WordGroup.fromWords([feminine, third]);

      expect(
        groups.single.forms.length,
        2,
        reason: 'remaining forms still share the groupId',
      );
    });
  });

  group('WordGroup.meaning', () {
    test('strips the leading pronoun when there are several forms', () {
      final group = WordGroup.fromWords([masculine, feminine]).single;

      expect(group.meaning, 'is reading', reason: 'shared meaning as heading');
    });

    test('keeps a single form as it is', () {
      expect(
        WordGroup.fromWords([sleep]).single.meaning,
        '(to) sleep',
        reason: 'single forms keep their translation',
      );
    });

    test('falls back to the translation when stripping leaves nothing', () {
      final a = _word('a', '(he)');
      final b = _word('b', '(she)', groupId: 'a');

      expect(
        WordGroup.fromWords([a, b]).single.meaning,
        '(he)',
        reason: 'never show an empty heading',
      );
    });
  });

  group('WordGroup.matching', () {
    test('a hit on one form brings in the whole group', () {
      final all = [masculine, feminine, sleep, yeshua];

      final groups = WordGroup.matching(all, [feminine]);

      expect(
        groups.single.forms,
        [masculine, feminine],
        reason: 'search shows every form of a matched meaning',
      );
    });

    test('no matches gives no groups', () {
      expect(
        WordGroup.matching([masculine, sleep], const <Word>[]),
        isEmpty,
        reason: 'nothing matched',
      );
    });
  });
}
