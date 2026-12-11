import 'package:flutter/material.dart';

import 'app_colors.dart';

/// One source of truth for subject names, colours and icons across the
/// teacher portal and parent notifications.
class SubjectPalette {
  SubjectPalette._();

  static const String arabic = 'arabic';
  static const String math = 'math';
  static const String science = 'science';
  static const String english = 'english';

  static const List<String> ids = <String>[arabic, math, science, english];

  static String normalize(Object? value) {
    final String raw = value?.toString().trim().toLowerCase() ?? '';
    if (raw.isEmpty) return arabic;
    if (raw.contains('arab') || raw.contains('عرب')) return arabic;
    if (raw.contains('math') || raw.contains('رياض')) return math;
    if (raw.contains('science') || raw.contains('علوم')) return science;
    if (raw.contains('english') ||
        raw.contains('إنجليز') ||
        raw.contains('انجليز')) {
      return english;
    }
    for (final String id in ids) {
      if (raw == id) return id;
    }
    return arabic;
  }

  static String label(Object? value) {
    switch (normalize(value)) {
      case math:
        return 'الرياضيات';
      case science:
        return 'العلوم';
      case english:
        return 'اللغة الإنجليزية';
      case arabic:
      default:
        return 'اللغة العربية';
    }
  }

  static Color color(Object? value) {
    switch (normalize(value)) {
      case math:
        return ChildColors.math;
      case science:
        return ChildColors.science;
      case english:
        return ChildColors.english;
      case arabic:
      default:
        return ChildColors.arabic;
    }
  }

  static Color surface(Object? value) {
    switch (normalize(value)) {
      case math:
        return ChildColors.mathPastel;
      case science:
        return ChildColors.sciencePastel;
      case english:
        return ChildColors.englishPastel;
      case arabic:
      default:
        return ChildColors.arabicPastel;
    }
  }

  static IconData icon(Object? value) {
    switch (normalize(value)) {
      case math:
        return Icons.calculate_rounded;
      case science:
        return Icons.science_rounded;
      case english:
        return Icons.translate_rounded;
      case arabic:
      default:
        return Icons.menu_book_rounded;
    }
  }
}
