import 'package:flutter/material.dart';

/// The meaning of an arrow, independent of the reading direction.
///
///  * [back] points toward the start of the reading direction.
///  * [forward] points toward the end of the reading direction (next/CTA).
enum AppArrowDirection { back, forward }

/// Shared arrow icon sizes so every screen uses the same visual weight.
abstract final class AppArrowSizes {
  static const double xs = 14;
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 22;
  static const double xl = 26;
}

/// Locale-aware directional arrows.
///
/// Arabic (RTL): back points right, forward/next points left.
/// English (LTR): back points left, forward/next points right.
abstract final class AppArrows {
  AppArrows._();

  static IconData iconFor(
    BuildContext context, {
    required AppArrowDirection direction,
  }) {
    return iconForDirection(Directionality.of(context), direction: direction);
  }

  static IconData iconForDirection(
    TextDirection textDirection, {
    required AppArrowDirection direction,
  }) {
    final bool isRtl = textDirection == TextDirection.rtl;
    final bool isBack = direction == AppArrowDirection.back;
    if (isRtl) {
      return isBack ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded;
    }
    return isBack ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded;
  }
}

/// A single, consistently styled directional arrow.
///
/// Use this everywhere an arrow conveys back/next direction so the icon,
/// weight, size and orientation always follow the active app language.
class AppArrowIcon extends StatelessWidget {
  const AppArrowIcon({
    super.key,
    required this.direction,
    this.size = AppArrowSizes.md,
    this.color,
    this.semanticLabel,
  });

  final AppArrowDirection direction;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(
      AppArrows.iconFor(context, direction: direction),
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
