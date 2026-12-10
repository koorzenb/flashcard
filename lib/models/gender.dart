import 'package:flutter/material.dart';

/// Grammatical gender of a word.
///
/// A word without a grammatical gender stores `null` instead of a value, so
/// there is deliberately no "neutral" member.
enum Gender { male, female }

extension GenderDisplay on Gender {
  String get label {
    switch (this) {
      case Gender.male:
        return 'Masculine';
      case Gender.female:
        return 'Feminine';
    }
  }

  /// Single-letter abbreviation shown next to [symbol] in the gender pill.
  String get letter {
    switch (this) {
      case Gender.male:
        return 'M';
      case Gender.female:
        return 'F';
    }
  }

  String get symbol {
    switch (this) {
      case Gender.male:
        return '♂';
      case Gender.female:
        return '♀';
    }
  }

  Color get color {
    switch (this) {
      case Gender.male:
        return Colors.blue;
      case Gender.female:
        return Colors.pink.shade200;
    }
  }
}
