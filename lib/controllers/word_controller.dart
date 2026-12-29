import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../logic/practice_queue.dart';
import '../logic/word_logic.dart';
import '../models/word.dart';
import '../screens/word_details_screen.dart';
import '../services/firebase_service.dart';
import '../services/flashcard_auth_service.dart';
import '../storage/word_storage.dart';
import 'sound_controller.dart';

class WordController extends GetxController {
  final PracticeQueue _queue = PracticeQueue();
  List<Word> _words = [];
  bool _isLoading = true;

  /// Completes once the words are loaded, or loading them has failed.
  late final Future<void> loaded;

  static WordController create() {
    return Get.put(
      WordController.from(
        WordStorage.box.words,
        FirebaseService(FlashcardAuthService.getOrPut.userId.value).getWords,
      ),
    );
  }

  static WordController get instance {
    return Get.find<WordController>();
  }

  /// Starts from [cachedWords], falling back to [fetchWords] when there are
  /// none. The app uses [create]; tests pass their own words.
  @visibleForTesting
  WordController.from(
    List<Word> cachedWords,
    Future<List<Word>> Function() fetchWords,
  ) {
    loaded = _load(cachedWords, fetchWords);
  }

  Future<void> _load(
    List<Word> cachedWords,
    Future<List<Word>> Function() fetchWords,
  ) async {
    try {
      // TODO: do search for audioFiles (will return a list of audio files) and update the words with their audioIds
      // TODO:  ListTiles in WordList widget should then have an audio icon if the word has an audio file
      _words = await WordLogic.initializeWords(cachedWords, fetchWords);
    } catch (e) {
      debugPrint('Loading words failed: ${e.runtimeType}');
    }
    _isLoading = false;
    _onWordsChanged();
  }

  List<Word> get words => _words;

  /// Whether the words are still being loaded, so an empty [words] does not
  /// yet mean that the user has none.
  bool get isLoading => _isLoading;

  /// The word on the flash card, or `null` when there are no words.
  Word? get currentWord => _queue.current;

  /// Keeps the flash card in step with the list, then refreshes the screens.
  void _onWordsChanged() {
    _queue.sync(_words);
    update();
  }

  Future<void> deleteWord(Word word) async {
    _words.removeWhere(
      (element) =>
          element.native == word.native &&
          element.translation == word.translation,
    );
    WordStorage.box.words = _words.toList();
    _onWordsChanged();

    try {
      final userId = FlashcardAuthService.getOrPut.userId.value;
      final collectionReference = FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('words');
      QuerySnapshot querySnapshot =
          await collectionReference
              .where('native', isEqualTo: word.native)
              .get();

      for (QueryDocumentSnapshot doc in querySnapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      print('error: $e');
    }

    Get.back();
  }

  /// Shows the next flash card. Returns `true` when every word has been shown
  /// and the round starts over.
  bool nextWord() {
    final startedOver = _queue.advance(_words);
    update();
    return startedOver;
  }

  Future<void> onLongPress() async {
    final word = currentWord;
    if (word == null) return;
    await Get.to(() => WordDetailsScreen(title: 'Update Word', word: word));
  }

  Future<void> saveWord(Word word) async {
    if (word.isNew) {
      final updatedWord = await _addWord(word);

      // update all audio file references to 'temp-id' with the new id received from Firebase
      if (updatedWord != null && word.audioId.isNotEmpty) {
        await updateAudioFileName(word, updatedWord);
        unawaited(SoundController.getOrPut.uploadAudioFile(updatedWord.id));
      }
    } else {
      final res = await _updateWord(word);

      if (!res) {
        await _addWord(word);
      }
    }
  }

  Future<void> updateAudioFileName(Word currentWord, Word updatedWord) async {
    await SoundController.getOrPut.updateStorageAudioFilename(
      currentWord.audioId,
      updatedWord.id,
    );
    updatedWord.audioId = updatedWord.id;
    await _updateWord(updatedWord); //  updated the Firebase audioId
  }

  Future<Word?>? _addWord(Word word) async {
    final updatedWord = await FirebaseService(
      FlashcardAuthService.getOrPut.userId.value,
    ).addWord(word);
    if (updatedWord != null) {
      WordLogic.addWord(updatedWord, _words);
      _onWordsChanged();
    }

    return updatedWord;
  }

  Future<bool> _updateWord(Word word) async {
    FirebaseService(
      FlashcardAuthService.getOrPut.userId.value,
    ).updateWord(word);
    final index = _words.indexWhere((element) => element.id == word.id);

    if (index == -1) {
      // scenario where words are out of sync with the server
      return false;
    } else {
      _words[index] = word;
      WordStorage.box.words = _words.toList();
      _onWordsChanged();
      return true;
    }
  }

  // TODO: method for downloading audio files
  downloadAudioFile(String id) {
    SoundController.getOrPut.downloadAudioFile(id);
  }
}
