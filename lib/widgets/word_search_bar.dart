import 'package:flutter/material.dart';

/// Search field for words, with a button to clear it once it has text.
class WordSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;

  const WordSearchBar({
    required this.controller,
    required this.hintText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder:
          (context, value, _) => SearchBar(
            controller: controller,
            hintText: hintText,
            leading: const Icon(Icons.search),
            trailing: [
              if (value.text.isNotEmpty)
                IconButton(
                  tooltip: 'Clear',
                  onPressed: controller.clear,
                  icon: const Icon(Icons.clear),
                ),
            ],
          ),
    );
  }
}
