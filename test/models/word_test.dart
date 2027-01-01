import 'package:flashcard/models/gender.dart';
import 'package:flashcard/models/word.dart';
import 'package:flashcard/models/word_attributes.dart';
import 'package:flashcard/models/word_difficulty.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Word JSON round trip', () {
    test(
      'toJson() then fromJson() preserves all fields including attributes',
      () {
        final word = Word(
          id: 'abc123',
          native: 'der Hund',
          pronunciation: 'dehr hhoont',
          translation: 'dog',
          attributes: const WordAttributes(
            gender: Gender.male,
            isPlural: false,
          ),
          audioId: 'abc123',
          isNew: true,
        );

        final restored = Word.fromJson(word.toJson());

        expect(restored.id, word.id);
        expect(restored.native, word.native);
        expect(restored.pronunciation, word.pronunciation);
        expect(restored.translation, word.translation);
        expect(restored.attributes, word.attributes);
        expect(restored.audioId, word.audioId);
        expect(restored.isNew, word.isNew);
      },
    );

    test('fromJson() reads the nested attributes map', () {
      final json = {
        'id': 'doc1',
        'native': 'die Katze',
        'pronunciation': 'dee kaat-zeh',
        'translation': 'cat',
        'attributes': {'gender': 'female', 'isPlural': true},
        'audioId': '',
        'isNew': false,
      };

      final word = Word.fromJson(json);

      expect(word.attributes.gender, Gender.female);
      expect(word.attributes.isPlural, isTrue);
    });

    test('blank attributes default to no gender + singular', () {
      final word = Word(native: 'x', pronunciation: '', translation: '');

      expect(word.attributes, const WordAttributes.blank());
      expect(word.attributes.gender, isNull);
      expect(word.attributes.isPlural, isFalse);
      expect(
        Word.fromJson(word.toJson()).attributes,
        const WordAttributes.blank(),
      );
    });
  });

  group('Word.fromJson is null-safe', () {
    test('defaults every missing string field to an empty string', () {
      final word = Word.fromJson({'native': 'x'});

      expect(word.id, '');
      expect(word.native, 'x');
      expect(word.pronunciation, '');
      expect(word.translation, '');
      expect(word.audioId, '');
      expect(word.isNew, isFalse);
      expect(word.attributes, const WordAttributes.blank());
    });

    test('defaults an entirely empty record to a blank word', () {
      final word = Word.fromJson({});

      expect(word.id, '');
      expect(word.native, '');
      expect(word.pronunciation, '');
      expect(word.translation, '');
      expect(word.audioId, '');
      expect(word.isNew, isFalse);
      expect(word.attributes, const WordAttributes.blank());
    });

    test('treats explicit null values as empty strings', () {
      final word = Word.fromJson({
        'id': null,
        'native': null,
        'pronunciation': null,
        'translation': null,
        'audioId': null,
        'attributes': null,
        'isNew': null,
      });

      expect(word.id, '');
      expect(word.native, '');
      expect(word.pronunciation, '');
      expect(word.translation, '');
      expect(word.audioId, '');
      expect(word.isNew, isFalse);
      expect(word.attributes, const WordAttributes.blank());
    });

    test('treats non-string values as empty strings', () {
      final word = Word.fromJson({
        'id': 42,
        'native': ['a'],
        'pronunciation': {'b': 1},
        'translation': true,
        'audioId': 7,
      });

      expect(word.id, '');
      expect(word.native, '');
      expect(word.pronunciation, '');
      expect(word.translation, '');
      expect(word.audioId, '');
    });

    test('treats a non-boolean isNew as false', () {
      expect(Word.fromJson({'isNew': 'yes'}).isNew, isFalse);
      expect(Word.fromJson({'isNew': 1}).isNew, isFalse);
      expect(Word.fromJson({'isNew': true}).isNew, isTrue);
    });

    test('routes attributes through the tolerant parser', () {
      final legacy = Word.fromJson({
        'native': 'der Hund',
        'attributes': 'masculine',
      });
      expect(legacy.attributes.gender, Gender.male);
      expect(legacy.attributes.isPlural, isFalse);

      final current = Word.fromJson({
        'native': 'die Katze',
        'attributes': {'gender': 'female', 'isPlural': true},
      });
      expect(current.attributes.gender, Gender.female);
      expect(current.attributes.isPlural, isTrue);
    });

    test('ignores unknown fields written by a newer build', () {
      final word = Word.fromJson({
        'native': 'x',
        'translation': 'y',
        'someFutureField': 'ignored',
        'media': {'recordingId': 'abc'},
      });

      expect(word.native, 'x');
      expect(word.translation, 'y');
    });

    test('never throws on a hostile record', () {
      expect(
        () => Word.fromJson({
          'id': null,
          'attributes': <dynamic>[],
          'isNew': 'nope',
        }),
        returnsNormally,
      );
    });
  });

  group('Word.listFromJsonList parses record by record', () {
    test('keeps the valid records when one record is malformed', () {
      final words = Word.listFromJsonList([
        {'native': 'der Hund', 'translation': 'dog'},
        'not a map',
        {'native': 'die Katze', 'translation': 'cat'},
      ]);

      expect(words.length, 2);
      expect(words[0].native, 'der Hund');
      expect(words[1].native, 'die Katze');
    });

    test('does not collapse the whole list to empty for one bad element', () {
      final words = Word.listFromJsonList([
        {'native': 'a'},
        null,
        {'native': 'b'},
        42,
      ]);

      expect(words.length, 2);
      expect(words.map((w) => w.native), ['a', 'b']);
    });

    test('returns an empty list only when every record is malformed', () {
      expect(Word.listFromJsonList(['a', 1, null, true]), isEmpty);
    });

    test('returns an empty list for an empty input', () {
      expect(Word.listFromJsonList([]), isEmpty);
    });

    test('accepts a legacy attributes string inside a list record', () {
      final words = Word.listFromJsonList([
        {'native': 'der Hund', 'attributes': 'masculine'},
      ]);

      expect(words.length, 1);
      expect(words.first.attributes.gender, Gender.male);
    });

    test('accepts a list of Map<String, dynamic> records', () {
      final words = Word.listFromJsonList([
        {'native': 'x', 'translation': 'y'},
        {'native': 'z', 'translation': 'w'},
      ]);

      expect(words.length, 2);
      expect(words[1].native, 'z');
    });
  });

  group('Word groupId', () {
    test('toJson() then fromJson() preserves groupId', () {
      final word = Word(
        id: 'f1',
        native: 'קוראת',
        pronunciation: 'ko-REH-t',
        translation: '(she) is reading',
        groupId: 'm1',
      );

      final restored = Word.fromJson(word.toJson());

      expect(
        restored.groupId,
        'm1',
        reason: 'groupId links forms and must survive storage',
      );
      expect(restored, word, reason: 'equality must include groupId');
    });

    test('a record without groupId loads as a standalone word', () {
      final word = Word.fromJson({'id': 'doc1', 'native': 'x'});

      expect(
        word.groupId,
        isEmpty,
        reason: 'records saved before groupId existed have no group',
      );
      expect(
        word.groupKey,
        'doc1',
        reason: 'a standalone word is grouped under its own id',
      );
    });

    test('groupKey prefers groupId over id', () {
      final word = Word(
        id: 'f1',
        native: '',
        pronunciation: '',
        translation: '',
        groupId: 'm1',
      );

      expect(
        word.groupKey,
        'm1',
        reason: 'a linked form is grouped under the shared groupId',
      );
    });
  });

  group('Word difficulty', () {
    Word load(dynamic value) => Word.fromJson({'id': 'a', 'difficulty': value});

    test('survives a JSON round trip', () {
      final word = load(5);

      expect(Word.fromJson(word.toJson()).difficulty, 5);
    });

    test('a word saved before difficulty existed gets the initial one', () {
      expect(Word.fromJson({'id': 'a'}).difficulty, WordDifficulty.initial);
    });

    test('bad values never throw', () {
      expect(load('5').difficulty, WordDifficulty.initial, reason: 'text');
      expect(load(double.nan).difficulty, WordDifficulty.initial);
      expect(load(0).difficulty, WordDifficulty.easiest, reason: 'too low');
      expect(load(99).difficulty, WordDifficulty.hardest, reason: 'too high');
      expect(load(4.0).difficulty, 4, reason: 'whole number as a double');
    });

    test('withDifficulty changes nothing else', () {
      final word = Word(
        id: 'a',
        native: 'n',
        pronunciation: 'p',
        translation: 't',
        attributes: const WordAttributes(gender: Gender.male, isPlural: true),
        attributesRaw: 'raw',
        audioId: 'audio',
        isNew: true,
        groupId: 'g',
      );

      final harder = word.withDifficulty(5);

      expect(harder.toJson(), {...word.toJson(), 'difficulty': 5});
      expect(harder, isNot(word), reason: 'difficulty is part of equality');
      expect(harder.withDifficulty(word.difficulty), word);
    });
  });
}
