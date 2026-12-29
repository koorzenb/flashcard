import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FlashcardSnackbar {
  /// Shows [message], or does nothing while no screen is on display yet, as
  /// when words are loaded during startup.
  static void showSnackBar(String message, [int durationMs = 2000]) {
    final context = Get.context;
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(milliseconds: durationMs),
      ),
    );
  }
}
