import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/word_controller.dart';
import '../widgets/add_word_button.dart';
import '../widgets/flash_card.dart';

class ReadingScreen extends StatelessWidget {
  const ReadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WordController>(
      builder: (wordController) {
        final word = wordController.currentWord;
        return Scaffold(
          appBar: AppBar(title: const Text('Flashcards')),
          body: Center(
            child:
                wordController.isLoading
                    ? const CircularProgressIndicator()
                    : word == null
                    ? const _NoWords()
                    : FlashCardWidget(displayedWord: word),
          ),
          floatingActionButton: word == null ? null : const AddWordButton(),
        );
      },
    );
  }
}

/// Shown until the user has a word to practise. Saving the first word brings
/// the user back here, with the card in place of this message.
class _NoWords extends StatelessWidget {
  static const double _gap = 16.0;

  const _NoWords();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('You have no words to practise yet.'),
        const SizedBox(height: _gap),
        FilledButton.icon(
          onPressed: openAddWord,
          icon: const Icon(Icons.add),
          label: const Text('Add your first word'),
        ),
      ],
    );
  }
}
