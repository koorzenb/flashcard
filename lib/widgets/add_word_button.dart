import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/word.dart';
import '../screens/word_details_screen.dart';

/// Opens a blank form for a new word.
Future<void> openAddWord() async {
  await Get.to(
    () => WordDetailsScreen(
      title: 'Add Word',
      word: Word(native: '', pronunciation: '', translation: '', isNew: true),
    ),
  );
}

/// The round "+" button that adds a word.
class AddWordButton extends StatelessWidget {
  const AddWordButton({super.key});

  @override
  Widget build(BuildContext context) {
    return const FloatingActionButton(
      onPressed: openAddWord,
      tooltip: 'Add Word',
      child: Icon(Icons.add, color: Colors.white),
    );
  }
}
