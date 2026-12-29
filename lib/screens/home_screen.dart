import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../controllers/word_controller.dart';
import '../logic/word_search.dart';
import '../storage/main_app_storage.dart';
import '../widgets/add_word_button.dart';
import '../widgets/main_drawer.dart';
import '../widgets/version_code_text.dart';
import '../widgets/word_list.dart';
import '../widgets/word_search_bar.dart';
import 'reading_screen.dart';
import 'word_list_screen.dart';

/// The start screen: look a word up straight away, or choose what to open.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _padding = 16.0;

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MainAppStorage.box.displayedWelcomeScreen) {
        AppController.instance.showWelcomeScreen();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      drawer: MainDrawer(),
      body: Stack(
        children: [
          const Positioned(bottom: 16, left: 16, child: VersionCodeText()),
          Padding(
            padding: const EdgeInsets.all(_padding),
            child: Column(
              children: [
                WordSearchBar(
                  controller: _searchController,
                  hintText: 'Look up a word',
                ),
                const SizedBox(height: _padding),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: const AddWordButton(),
    );
  }

  /// The matching words while the user is searching, otherwise the choices.
  Widget _buildBody() {
    return GetBuilder<WordController>(
      builder:
          (wordController) => ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, _) {
              if (value.text.trim().isEmpty) return const _StartChoices();
              if (wordController.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              return WordGroupList(
                groups: WordSearch.find(wordController.words, value.text),
              );
            },
          ),
    );
  }
}

class _StartChoices extends StatelessWidget {
  static const double _gap = 16.0;

  const _StartChoices();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StartButton(
              label: 'Flashcards',
              icon: Icons.style,
              onPressed: () => Get.to(() => const ReadingScreen()),
            ),
            const SizedBox(height: _gap),
            _StartButton(
              label: 'Word List',
              icon: Icons.list,
              onPressed: () => Get.to(() => const WordListScreen()),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  static const Size _size = Size(240, 72);
  static const double _fontSize = 20.0;

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _StartButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        fixedSize: _size,
        textStyle: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontSize: _fontSize),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
