import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/word_controller.dart';
import '../logic/card_review.dart';
import '../logic/word_queue.dart';
import '../models/word.dart';
import '../models/word_attributes.dart';
import 'gender_marker.dart';

class FlashCardWidget extends StatefulWidget {
  final Word displayedWord;

  FlashCardWidget({required this.displayedWord, super.key});

  @override
  State<FlashCardWidget> createState() => _FlashCardWidgetState();
}

class _FlashCardWidgetState extends State<FlashCardWidget>
    with TickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<double> animation;
  static const _startOpacityAnimationDelay = Duration(milliseconds: 100);
  static const opacityAnimationDuration = 2;
  static const String _pluralLabel = 'Plural';
  static const double _emptyAttributesHeight = 12.0;
  static const double _attributesTopPadding = 4.0;
  static const double _attributesGap = 8.0;

  /// The recognition of the word on display.
  CardReview _review = CardReview();

  /// Whether the user still has time to recognize the word.
  bool _isGuessing = true;
  bool showTranslation = false;

  /// Whether a tap moves on to the next word.
  bool _canMoveOn = false;
  Timer? _showTranslationTimer;
  Timer? _enableTapTimer;

  @override
  void initState() {
    _initAnimationController();
    super.initState();
  }

  @override
  void didUpdateWidget(FlashCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another word also appears when the one on display is deleted.
    if (!WordQueue.isSame(oldWidget.displayedWord, widget.displayedWord)) {
      _startReview();
    }
  }

  @override
  void dispose() {
    _cancelTimers();
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WordController>(
      builder: (wordController) {
        return GestureDetector(
          onTap: () => _onTap(wordController),
          onLongPress: wordController.onLongPress,
          child: Card(
            elevation: 5,
            clipBehavior: Clip.antiAlias,
            child: StripedRow(
              stripe: GenderStripe(
                gender: widget.displayedWord.attributes.gender,
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.displayedWord.native,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    Text(
                      widget.displayedWord.pronunciation,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        // TODO: feature: scale by screenSize/cardSize -a Card doesn't have constrainst, so LayoutBuilder doesn't work here. At least check with GPT how a can get a sizebox to be a percentage of the current layout
                        Opacity(
                          opacity: _isGuessing ? 1 : 0.0,
                          child: SizedBox(
                            height: 48,
                            width: 48,
                            child: Center(
                              child: SizedBox(
                                height: 26,
                                width: 26,
                                child: CircularProgressIndicator(
                                  value: animation.value,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.lightBlue.shade300,
                                  ),
                                  strokeWidth: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (!_isGuessing)
                          AnimatedOpacity(
                            duration:
                                showTranslation && !_review.isRecognized
                                    ? Duration(
                                      seconds: opacityAnimationDuration,
                                    )
                                    : Duration.zero,
                            opacity: showTranslation ? 1.0 : 0.0,
                            child: Column(
                              children: [
                                Text(
                                  widget.displayedWord.translation,
                                  style: Theme.of(context).textTheme.bodySmall!
                                      .copyWith(color: Colors.grey),
                                ),
                                _attributesRow(
                                  context,
                                  widget.displayedWord.attributes,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _onTap(WordController wordController) {
    if (_isGuessing) {
      wordController.reviewWord(recognized: true);
      _showRecognized();
    } else if (_canMoveOn) {
      if (_review.countsAsMissed) wordController.reviewWord(recognized: false);
      wordController.nextWord();
      // Needed when the only word is shown again.
      setState(_startReview);
    }
  }

  /// Gender pill and plural marker, or a spacer when the word has neither.
  Widget _attributesRow(BuildContext context, WordAttributes attributes) {
    final gender = attributes.gender;
    if (gender == null && !attributes.isPlural) {
      return const SizedBox(height: _emptyAttributesHeight);
    }
    return Padding(
      padding: const EdgeInsets.only(top: _attributesTopPadding),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (gender != null) GenderPill(gender: gender),
          if (gender != null && attributes.isPlural)
            const SizedBox(width: _attributesGap),
          if (attributes.isPlural)
            Text(
              _pluralLabel,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  void _initAnimationController() {
    animationController = AnimationController(
      duration: CardReview.recognitionTime,
      vsync: this,
      // The circle is a time limit, so it must not speed up when the device is
      // set to reduce animations.
      animationBehavior: AnimationBehavior.preserve,
    );

    animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) _showUnrecognized();
    });
    animation = Tween<double>(begin: 0, end: 1).animate(animationController)
      ..addListener(() => setState(() {}));
    animationController.forward();
  }

  /// Gives the user a fresh chance to recognize the word on display.
  void _startReview() {
    _cancelTimers();
    _review = CardReview();
    _isGuessing = true;
    showTranslation = false;
    _canMoveOn = false;
    animationController.forward(from: 0);
  }

  /// Shows the translation at once, so the user can check their answer.
  void _showRecognized() {
    animationController.stop();
    setState(() {
      _review.recognize();
      _isGuessing = false;
      showTranslation = true;
      _canMoveOn = true;
    });
  }

  /// Fades the translation in, and only then lets the user move on.
  void _showUnrecognized() {
    setState(() => _isGuessing = false);
    _showTranslationTimer = Timer(
      _startOpacityAnimationDelay,
      () => setState(() => showTranslation = true),
    );
    _enableTapTimer = Timer(
      _startOpacityAnimationDelay +
          const Duration(seconds: opacityAnimationDuration),
      () => setState(() => _canMoveOn = true),
    );
  }

  void _cancelTimers() {
    _showTranslationTimer?.cancel();
    _enableTapTimer?.cancel();
  }
}

// TODO: add ability to swop translation with native word
