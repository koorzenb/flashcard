import 'package:get/get.dart';

import 'controllers/word_controller.dart';
import 'controllers/writing_controller.dart';
import 'services/flashcard_auth_service.dart';
import 'storage/auth_storage.dart';
import 'storage/word_storage.dart';

void clearAppData() {
  WordStorage.disposeBox();
  AuthStorage.box.clear();
  Get.delete<WordController>();
  Get.delete<WritingController>();
  Get.until((route) => route.isFirst);
  Get.to(FlashcardAuthService.getOrPut.signIn);
}
