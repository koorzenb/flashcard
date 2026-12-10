import 'package:flutter/material.dart';

import '../models/gender.dart';

/// A soft-coloured pill showing a gender's symbol and letter, e.g. "♂ M".
///
/// Renders nothing when [gender] is `null`, so words without a grammatical
/// gender stay unmarked.
class GenderPill extends StatelessWidget {
  static const double _backgroundAlpha = 0.15;
  static const double _horizontalPadding = 10.0;
  static const double _verticalPadding = 4.0;
  static const double _radius = 16.0;
  static const double _gap = 4.0;
  static const double _symbolFontSize = 16.0;
  static const double _letterFontSize = 13.0;

  final Gender? gender;

  const GenderPill({required this.gender, super.key});

  @override
  Widget build(BuildContext context) {
    final gender = this.gender;
    if (gender == null) {
      return const SizedBox.shrink();
    }
    return Semantics(
      label: gender.label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: _horizontalPadding,
          vertical: _verticalPadding,
        ),
        decoration: BoxDecoration(
          color: gender.color.withValues(alpha: _backgroundAlpha),
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              gender.symbol,
              style: TextStyle(
                color: gender.color,
                fontSize: _symbolFontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: _gap),
            Text(
              gender.letter,
              style: TextStyle(
                color: gender.color,
                fontSize: _letterFontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wraps [child] with a thin coloured stripe along its leading edge.
///
/// When [gender] is `null` the child is returned untouched: no stripe and no
/// reserved space.
class GenderStripe extends StatelessWidget {
  static const double stripeWidth = 4.0;

  final Gender? gender;
  final Widget child;

  const GenderStripe({required this.gender, required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    final gender = this.gender;
    if (gender == null) {
      return child;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: gender.color, width: stripeWidth),
        ),
      ),
      child: child,
    );
  }
}
