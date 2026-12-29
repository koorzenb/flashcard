import 'package:flutter/material.dart';

import '../widgets/add_word_button.dart';
import '../widgets/word_list.dart';

class WordListScreen extends StatelessWidget {
  const WordListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Word List')),
      body: const Padding(padding: EdgeInsets.all(8.0), child: WordList()),
      floatingActionButton: const AddWordButton(),
    );
  }
}
