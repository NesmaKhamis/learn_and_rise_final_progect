import 'package:flutter/material.dart';

/// Central colour palettes for the two experiences in Learn & Rise.
///
/// The legacy `AppColors` class (see `lib/core/colors.dart`) is kept untouched
/// for backwards compatibility with the existing screens. New UI should use
/// [ChildColors] for the student/child experience and [ParentColors] for the
/// parent dashboard.
class ChildColors {
  ChildColors._();

  // ---------------------------------------------------------------------------
  // Brand / surfaces
  // ---------------------------------------------------------------------------
  static const Color primaryOrange = Color(0xFFFF8A00);
  static const Color skyBlue = Color(0xFF38BDF8);
  static const Color mintGreen = Color(0xFF22C55E);
  static const Color softCreamBg = Color(0xFFFFFDF9);
  static const Color cardWhite = Colors.white;

  // ---------------------------------------------------------------------------
  // Supporting accents
  // ---------------------------------------------------------------------------
  static const Color sunnyYellow = Color(0xFFFACC15);
  static const Color bubblegumPink = Color(0xFFF472B6);
  static const Color grapePurple = Color(0xFFA78BFA);
  static const Color coralRed = Color(0xFFFB7185);
  static const Color textDark = Color(0xFF1F2937);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color divider = Color(0xFFF1E7DA);

  // ---------------------------------------------------------------------------
  // Subject colours (vibrant + matching pastel surface)
  // ---------------------------------------------------------------------------
  static const Color arabic = Color(0xFF16A34A);
  static const Color arabicPastel = Color(0xFFDCFCE7);

  static const Color math = Color(0xFF2563EB);
  static const Color mathPastel = Color(0xFFDBEAFE);

  static const Color science = Color(0xFF9333EA);
  static const Color sciencePastel = Color(0xFFF3E8FF);

  static const Color english = Color(0xFFEA580C);
  static const Color englishPastel = Color(0xFFFFEDD5);
}

class ParentColors {
  ParentColors._();

  // ---------------------------------------------------------------------------
  // Brand / surfaces
  // ---------------------------------------------------------------------------
  static const Color deepNavy = Color(0xFF1E293B);
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color slateText = Color(0xFF475569);
  static const Color coolGrayBg = Color(0xFFF8FAFC);
  static const Color whiteCard = Colors.white;
  static const Color accentTeal = Color(0xFF0D9488);

  // ---------------------------------------------------------------------------
  // Supporting accents
  // ---------------------------------------------------------------------------
  static const Color border = Color(0xFFE2E8F0);
  static const Color mutedText = Color(0xFF94A3B8);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFDC2626);
  static const Color info = Color(0xFF0EA5E9);

  // ---------------------------------------------------------------------------
  // Dashboard charts
  // ---------------------------------------------------------------------------
  static const Color chartBlue = Color(0xFF60A5FA);
  static const Color chartTeal = Color(0xFF2DD4BF);
  static const Color chartAmber = Color(0xFFFBBF24);
  static const Color chartViolet = Color(0xFFA78BFA);
}
