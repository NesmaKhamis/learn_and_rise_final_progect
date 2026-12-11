import 'package:flutter/widgets.dart';

/// Standardised spacing and corner radii used across the app.
///
/// Using these constants keeps gaps and card shapes consistent between screens.
class AppSpacing {
  AppSpacing._();

  // Spacing
  static const double screenPadding = 20.0;
  static const double sectionSpacing = 24.0;
  static const double cardSpacing = 16.0;
  static const double elementSpacing = 12.0;

  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;

  // Radii
  static const double radiusLarge = 20.0;
  static const double radiusMedium = 16.0;
  static const double radiusSmall = 12.0;
  static const double radiusPill = 100.0;

  // Ready-to-use edge insets
  static const EdgeInsets screenInsets = EdgeInsets.all(screenPadding);
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(
    horizontal: screenPadding,
  );
  static const EdgeInsets cardInsets = EdgeInsets.all(cardSpacing);
  static const EdgeInsets elementInsets = EdgeInsets.all(elementSpacing);

  // Ready-to-use border radii
  static const BorderRadius borderRadiusLarge = BorderRadius.all(
    Radius.circular(radiusLarge),
  );
  static const BorderRadius borderRadiusMedium = BorderRadius.all(
    Radius.circular(radiusMedium),
  );
  static const BorderRadius borderRadiusSmall = BorderRadius.all(
    Radius.circular(radiusSmall),
  );

  /// Rounded top corners used by the docked child navigation bar.
  static const BorderRadius topRounded = BorderRadius.vertical(
    top: Radius.circular(radiusMedium),
  );

  static const SizedBox verticalXs = SizedBox(height: xs);
  static const SizedBox verticalSm = SizedBox(height: sm);
  static const SizedBox verticalMd = SizedBox(height: md);
  static const SizedBox verticalLg = SizedBox(height: lg);

  static const SizedBox horizontalXs = SizedBox(width: xs);
  static const SizedBox horizontalSm = SizedBox(width: sm);
  static const SizedBox horizontalMd = SizedBox(width: md);
  static const SizedBox horizontalLg = SizedBox(width: lg);
}
