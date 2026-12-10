import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/word_controller.dart';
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
              return ListView.builder(
                itemCount: wordController.filteredWords.length,
                itemBuilder:
                    (context, index) => GestureDetector(
                      onTap:
                          () async => await Get.to(
                            () => WordDetailsScreen(
                              title: 'Update Word',
                              word: wordController.filteredWords[index],
                            ),
                          ),
                      child:
                          wordController.filteredWords.isEmpty
                              ? Center(
                                child: const Text(
                                  'No words here. Add some words!',
                                ),
                              ) // FIXME: this is not working
                              : Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8.0),
                                    child: GenderStripe(
                                      gender:
                                          wordController
                                              .filteredWords[index]
                                              .attributes
                                              .gender,
                                      child: ListTile(
                                        trailing: GenderPill(
                                          gender:
                                              wordController
                                                  .filteredWords[index]
                                                  .attributes
                                                  .gender,
                                        ),
                                        title: Text(
                                          wordController
                                              .filteredWords[index]
                                              .translation,
                                        ),
                                        subtitle: Wrap(
                                          spacing: 8,
                                          children: [
                                            Text(
                                              wordController
                                                  .filteredWords[index]
                                                  .native,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              wordController
                                                  .filteredWords[index]
                                                  .pronunciation,
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const Divider(
                                    thickness: 1,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                    ),
              );
            },
          ),
        ),
      ],
    );
  }
}
