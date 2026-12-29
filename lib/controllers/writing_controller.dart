import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../logic/practice_queue.dart';
import '../logic/word_logic.dart';
import '../logic/writing_logic.dart';
import '../models/word.dart';
import '../services/firebase_service.dart';
import '../services/flashcard_auth_service.dart';
import '../storage/word_storage.dart';
import '../widgets/flashcard_snackbar.dart';

class WritingController extends GetxController {
  late List<Word> _filteredWords = [];
  final PracticeQueue _queue = PracticeQueue();
  Icon? _resultsIcon;
  int _attemptsRemaining = 2;
  int _score = 0;
  String _resultTranslation = '';

  Icon? get resultsIcon => _resultsIcon;
  Word get currentWord =>
      _queue.current ?? Word(native: '', pronunciation: '', translation: '');
  int get attemptsRemaining => _attemptsRemaining;
  int get score => _score;
  get resultTranslation => _resultTranslation;

  static WritingController create() {
    return Get.put(WritingController._());
  }

  static WritingController get instance {
    return Get.find<WritingController>();
  }

  WritingController._() {
    WordLogic.initializeWords(
      WordStorage.box.words,
      FirebaseService(FlashcardAuthService.getOrPut.userId.value).getWords,
    ).then((words) {
      if (words.isNotEmpty) {
        updateCurrentWord(words);
      }
    });
  }

  Future<bool> onCheckWord(String enteredText) async {
    final result = WritingLogic.checkWord(
      enteredText,
      currentWord,
      _attemptsRemaining,
      _score,
    );

    _resultsIcon = result.icon;
    _attemptsRemaining = result.attemptsRemaining;
    _score = result.score;
    _resultTranslation = result.translation;
    update(); // updating icon

    await Future.delayed(const Duration(seconds: 2), () {});

    _resultsIcon = null;

    if (result.updateCurrentWord) {
      if (_queue.advance(_filteredWords)) {
        FlashcardSnackbar.showSnackBar(
          'All words have been read. Starting over.',
        );
      }
    }

    update(); // reset icon and update current word
    return result.isCorrect;
  }

  void updateCurrentWord(List<Word> words) {
    _filteredWords = words.where((word) => word.audioId.isNotEmpty).toList();

    // for (var word in words) {
    // print('Native: ${word.native}, audioId: ${word.audioId}');
    // }

    _queue.sync(_filteredWords);
    update();
  }
}
