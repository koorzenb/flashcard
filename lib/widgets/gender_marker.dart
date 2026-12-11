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

/// A thin vertical bar in the gender's colour.
///
/// A leaf: it only paints, and it has no child. It always takes
/// [stripeWidth], drawing nothing visible when [gender] is `null`, so rows
/// with and without a gender line up. Place it with [StripedRow].
class GenderStripe extends StatelessWidget {
  static const double stripeWidth = 4.0;

  /// Space kept clear above and below the bar.
  static const double verticalInset = 4.0;

  final Gender? gender;

  const GenderStripe({required this.gender, super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          verticalInset,
          verticalInset,
          0,
          verticalInset,
        ),
        child: SizedBox(
          width: stripeWidth,
          child: ColoredBox(color: gender?.color ?? Colors.transparent),
        ),
      ),
    );
  }
}

/// Lays out a [stripe] along the leading edge of [child], stretched to the
/// child's height.
///
/// Owns the layout only: neither the stripe nor the content knows about the
/// other. The row is only as wide as its content needs, so a shrink-wrapped
/// card stays compact, while a list tile still fills the width it is given.
class StripedRow extends StatelessWidget {
  final Widget stripe;
  final Widget child;

  const StripedRow({required this.stripe, required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [stripe, Flexible(child: child)],
      ),
    );
  }
}
