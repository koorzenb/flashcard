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

  /// Keeps a double tap from skipping the answer.
  static const _doubleTapGuard = Duration(milliseconds: 500);
  static const String _pluralLabel = 'Plural';
  static const double _emptyAttributesHeight = 12.0;
  static const double _attributesTopPadding = 4.0;
  static const double _attributesGap = 8.0;
  static const double _correctionGap = 16.0;

  /// Kept here because the card may outlive its registration in GetX.
  final WordController _wordController = WordController.instance;
  late final AppLifecycleListener _appLifecycleListener;

  /// The recognition of the word on display.
  CardReview _review = CardReview();

  /// Whether no other screen covers the card. Unknown until the first build.
  bool? _isOnTop;
  bool _isAppHidden = false;
  bool showTranslation = false;

  /// Whether a tap moves on to the next word.
  bool _canMoveOn = false;
  Timer? _showTranslationTimer;
  Timer? _enableTapTimer;

  @override
  void initState() {
    _initAnimationController();
    _appLifecycleListener = AppLifecycleListener(
      onHide: () => _onAppHidden(true),
      onShow: () => _onAppHidden(false),
    );
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    if (isOnTop == _isOnTop) return;
    _isOnTop = isOnTop;
    if (_review.isGuessing) {
      _startReview();
    } else if (!isOnTop && !_review.isRecognized) {
      // The user missed the word and opened another screen, or went back. A
      // recognized word can still be corrected, so it waits for [dispose].
      _afterFrame(_scoreReview);
    }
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
    if (!_review.isGuessing) {
      // The answer was shown, so the card must not offer this word again when
      // it is reopened.
      _afterFrame((review) {
        _scoreReview(review);
        _wordController.nextWord();
      });
    }
    _cancelTimers();
    _appLifecycleListener.dispose();
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WordController>(
      builder: (wordController) {
        final card = GestureDetector(
          onTap: _onTap,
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
                          opacity: _review.isGuessing ? 1 : 0.0,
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
                        if (!_review.isGuessing)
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
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            card,
            const SizedBox(height: _correctionGap),
            // Keeps its space while hidden, so the card stays in place.
            Visibility(
              visible: _review.isRecognized,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: TextButton.icon(
                onPressed: _onGotItWrong,
                icon: const Icon(Icons.close),
                label: const Text('I got it wrong'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onTap() {
    if (!_isVisible) return;
    if (_review.isGuessing) {
      _review.recognize();
      _showRecognized();
    } else if (_canMoveOn) {
      _moveOn();
    }
  }

  void _onGotItWrong() {
    if (!_isVisible) return;
    _review.reject();
    _moveOn();
  }

  void _moveOn() {
    _scoreReview(_review);
    _wordController.nextWord();
    // Needed when the only word is shown again.
    setState(_startReview);
  }

  void _scoreReview(CardReview review) {
    final recognized = review.takeResult();
    if (recognized != null) _wordController.reviewWord(recognized: recognized);
  }

  /// Runs [action] on the current review once the widgets are built, because
  /// the controller must not refresh the screens during a build.
  void _afterFrame(void Function(CardReview review) action) {
    final review = _review;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Signing out removes the controller along with the words.
      if (!_wordController.isClosed) action(review);
    });
  }

  bool get _isVisible => (_isOnTop ?? true) && !_isAppHidden;

  void _onAppHidden(bool isHidden) {
    _isAppHidden = isHidden;
    if (_review.isGuessing) _startReview();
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
  }

  /// Gives the user a fresh chance to recognize the word on display. While the
  /// card is not visible, the time does not start to run.
  void _startReview() {
    _cancelTimers();
    _review = CardReview();
    showTranslation = false;
    _canMoveOn = false;
    if (_isVisible) {
      animationController.forward(from: 0);
    } else {
      animationController.reset();
    }
  }

  /// Shows the translation at once, so the user can check their answer.
  void _showRecognized() {
    animationController.stop();
    setState(() => showTranslation = true);
    _enableTapTimer = Timer(
      _doubleTapGuard,
      () => setState(() => _canMoveOn = true),
    );
  }

  /// Fades the translation in, and only then lets the user move on.
  void _showUnrecognized() {
    setState(_review.runOut);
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
