# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

FlashCard is an Android-only Flutter app for practising vocabulary (primarily Hebrew → English), backed by Firebase and a local Hive cache. `PRD.md` is the fuller product/architecture reference, but parts of it lag the code (SDK version, gender values, storage format); trust the code. `PLAN.md` lists known technical debt.

## Commands

Flutter is managed with FVM. The tracked pin is `dart.flutterSdkPath` in `.vscode/settings.json` (the README points there), and `.github/workflows/flutter-cdci.yml` hard-codes the same version; change both together. `.fvmrc` and `.fvm/` are gitignored, so a local `.fvmrc` can disagree with the tracked pin.

```bash
fvm flutter pub get
fvm flutter analyze                                   # CI runs this
fvm flutter test                                      # CI runs this
fvm flutter test test/models/word_group_test.dart     # one file
fvm flutter test test/models/word_group_test.dart --plain-name "matching"   # tests by name
fvm flutter run -t lib/main_prod.dart
```

- There is no `lib/main.dart`, so always pass `-t lib/main_prod.dart`. `main_dev.dart` is entirely commented out; the only runnable configuration talks to the **production** Firebase project.
- Android builds do not need `android/app/google-services.json`: the Google Services Gradle plugin is not applied, and Firebase is configured from `lib/firebase_options_prod.dart`.
- The Gradle wrapper is 9.1.0 (AGP 9.0.1, Kotlin 2.3.20), so builds run on Java 17-25, including the JDK 25 bundled with recent Android Studio. Gradle 8.x cannot run on Java 25.
- `build-prod-apk.bat` (Windows) builds the obfuscated release APK into `release/<version>/`. It takes the version from `set-build-env.bat`, so keep that in step with `version:` in `pubspec.yaml`. It calls plain `flutter`, not `fvm flutter`, and overwrites the tracked `flutter-doctor-win.txt`.
- The launcher icon and splash are generated from `assets/icons/` by `flutter_launcher_icons` / `flutter_native_splash` (config in `pubspec.yaml`; see the README). Never hand-edit the generated files under `android/app/src/main/res`.
- User-facing changes get an entry in `CHANGELOG.md`.

## Architecture

State management and navigation are GetX (`GetxController`, `GetBuilder`, `Get.to`). Layers: `screens`/`widgets` → `controllers` → `logic` (testable without Firebase) + `services` (Firebase) + `storage` (Hive wrappers with static `init`/`box`).

**Startup and session lifecycle.** `main_prod` → `commonInit` (Hive, then Firebase) → `AppController.initialize()`, which listens to auth state. `AppController._init(user)` is order-sensitive: open the per-user Hive box → run local migrations → start the Firestore backfill (not awaited) → create `WordController`/`WritingController` → init `SoundController`. Migrations must finish before any controller reads words. Sign-out goes through `clearAppData()` in `app_settings.dart`; new per-user state has to be torn down there.

**Word data.** Firestore `users/{uid}/words` is the source of truth; Hive holds the whole list as JSON under `wordListJson` in the box `{username}_WordStorage`. `WordLogic.initializeWords` only fetches from Firestore when the cache is empty, so changes made on another device do not appear while a cache exists. A word's id is always its Firestore document id.

**Adding a field to `Word`** means touching every place that copies words field by field: `Word` itself (`toJson`, `fromJson`, `==`, `hashCode`, `withDifficulty`), `FirebaseService.addWord`/`updateWord`, `FirestoreWordMigrationContext.wordToDocument`, `AttributesMigration.run`, and `WordDetailsScreen`. There is no general `copyWith`, and a missed spot silently drops the field.

**Word forms.** Masculine/feminine forms of one meaning are separate `Word`s linked by `groupId`, which holds the first word's id; the first word keeps an empty `groupId`. Always group by `Word.groupKey`, never `groupId`. `WordGroup` does the grouping for the list, and a search hit on one form returns the whole group. Search compares through `SearchText.matches`, which strips niqqud and case on both sides; route any new text comparison through it.

**Start screen.** `HomeScreen` holds a word search plus buttons for Flashcards (`ReadingScreen`) and the Word List. `WritingScreen` is deliberately not linked until recordings survive a refetch (see the `audioId` bug below). Search goes through `WordSearch.find`; each screen owns its own query.

**Difficulty.** `Word.difficulty` runs from 1 (easiest) to 5 (hardest); a missing value reads as 3, so it needs no migration. `CardReview` decides whether a card was recognized or missed and scores it at most once; `FlashCardWidget` only tells it about taps (including "I got it wrong"), the circle running out, and the card being left. A recognized word is scored on moving on or leaving, not on the tap, so it can still be corrected. Time does not run while the card is covered or the app is hidden. `CardReview.takeResult` gives the outcome, `WordDifficulty.after` works out the new level, and `WordController.reviewWord` saves it when it changed. Only `FirebaseService.updateDifficulty` writes it for an existing document: `updateWord` and `wordToDocument` leave it out on purpose, so edits and reviews never overwrite each other. Locally, `WordLogic.updateWord` keeps the difficulty from the list for the same reason. The weight is derived in `WeightedQueue`, never stored. Each review and save is logged under `REVIEW`, by word id only.

**Practice queue.** Each controller owns a `WordQueue`, which is given the live list on every call. `WordController` (Flashcards) uses `WeightedQueue`: a random word, harder ones more likely, never the same one twice in a row. `WritingController` uses `PracticeQueue`: every word once before any repeats. After any change to the word list, call `sync` (`WordController._onWordsChanged`) so the card follows. Writing only uses words with a non-empty `audioId`.

**Audio.** `SoundController` records to `{documents}/audio-clips/{id}.aac`. A new word has no id while recording, so the clip gets a temporary name and is renamed to the document id after saving. Despite its name, `FirestoreService` handles audio in Firebase *Storage*; word documents go through `FirebaseService`.

## Persisted data and migrations

Readers are deliberately total: `Word.fromJson`, `WordAttributes.fromJson` and `Word.listFromJsonList` never throw on bad data, and one malformed record must not lose the list. Keep that property. Log counts and error types only, never word content.

Schema changes go through `lib/logic/migrations/`, not ad-hoc code:

1. Add an idempotent `Migration` subclass and register it in `MigrationRegistry.steps`.
2. Bump `AppConstants.currentWordSchemaVersion`; steps above that version are rejected.
3. Never renumber or rename an existing step id.

`MigrationRunner` writes data, checks integrity, and only then advances the version. Steps use the storage-agnostic `MigrationContext`, so they can be tested with the fake in `test/logic/migrations/migration_test_helpers.dart`. The cloud side is different: `FirestoreBackfill` inspects document shapes on every sign-in rather than relying on the version. "Repair data" in the drawer re-runs all local steps with `force: true`, so old steps must also preserve fields added after they were written.

**Known bugs (remove once fixed):**

- Migrations write `wordListJson` as an envelope `{"schemaVersion", "words"}`, but `WordStorage.words` only accepts a bare list and its setter writes one. After a migration the cache therefore reads as empty and is refetched from Firestore.
- `FirebaseService.addWord`/`updateWord` do not write `audioId`, so any refetch from Firestore loses the link to recordings and Writing mode has no words to use.
- `SoundController.uploadAudioFile` constructs `FirestoreService(audioId)` where a user id is expected, so clips upload to `audio/{audioId}/...` instead of `audio/{userId}/...`. Download is not implemented.
