import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/word_controller.dart';
import '../models/word.dart';
import '../models/word_group.dart';
import '../screens/word_details_screen.dart';
import 'gender_marker.dart';

class WordList extends StatelessWidget {
  final textEditingController = TextEditingController();

  WordList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SearchBar(
          controller: textEditingController,
          onChanged: (value) => WordController.instance.onSearchChange(value),
          hintText: 'Search...',
        ),
        Expanded(
          child: GetBuilder<WordController>(
            builder: (wordController) {
              final groups = wordController.filteredGroups;
              return ListView.builder(
                itemCount: groups.length,
                itemBuilder:
                    (context, index) => Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: WordGroupTile(group: groups[index]),
                        ),
                        const Divider(thickness: 1, color: Colors.grey),
                      ],
                    ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// One meaning in the word list.
///
/// A single form keeps the familiar look: translation as the title, the
/// Hebrew below it, and the gender stripe and pill. Several forms show the
/// shared meaning once as a heading, then one line per form, each with its
/// own gender stripe and pill, so the user sees at a glance which forms
/// exist.
class WordGroupTile extends StatelessWidget {
  static const double _headingTopPadding = 12.0;
  static const double _formIndent = 8.0;

  final WordGroup group;

  const WordGroupTile({required this.group, super.key});

  @override
  Widget build(BuildContext context) {
    if (!group.hasMultipleForms) {
      final word = group.forms.first;
      return StripedRow(
        stripe: GenderStripe(gender: word.attributes.gender),
        child: ListTile(
          onTap: () => _openDetails(word),
          trailing: GenderPill(gender: word.attributes.gender),
          title: Text(word.translation),
          subtitle: _FormText(word: word),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, _headingTopPadding, 16, 0),
          child: Text(
            group.meaning,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        for (final word in group.forms)
          Padding(
            padding: const EdgeInsets.only(left: _formIndent),
            child: StripedRow(
              stripe: GenderStripe(gender: word.attributes.gender),
              child: ListTile(
                dense: true,
                onTap: () => _openDetails(word),
                trailing: GenderPill(gender: word.attributes.gender),
                title: _FormText(word: word),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openDetails(Word word) async {
    await Get.to(() => WordDetailsScreen(title: 'Update Word', word: word));
  }
}

/// The Hebrew form followed by its pronunciation.
class _FormText extends StatelessWidget {
  final Word word;

  const _FormText({required this.word});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        Text(word.native),
        const SizedBox(width: 8),
        Text(
          word.pronunciation,
          style: const TextStyle(
            color: Colors.grey,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}
