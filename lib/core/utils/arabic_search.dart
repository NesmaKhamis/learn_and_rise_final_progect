/// Search helpers that make Arabic text matching forgiving and predictable.
library;

/// Normalizes Arabic text before comparison:
///  * trims and collapses repeated whitespace,
///  * lowercases Latin letters,
///  * unifies `أ/إ/آ` -> `ا`, `ة` -> `ه` and `ى` -> `ي`,
///  * drops tatweel (`ـ`) and vowel diacritics (`ًٌٍَُِّْ`).
///
/// The same normalization is applied to both the stored text and the query,
/// so typing `احمد` finds `أحمد` and `مدرسه` finds `مدرسة`.
String normalizeArabicForSearch(String input) {
  final String collapsed = input.trim().replaceAll(RegExp(r'\s+'), ' ');
  final StringBuffer buffer = StringBuffer();
  for (final int unit in collapsed.codeUnits) {
    switch (unit) {
      case 0x0623: // أ
      case 0x0625: // إ
      case 0x0622: // آ
        buffer.writeCharCode(0x0627); // ا
        break;
      case 0x0629: // ة
        buffer.writeCharCode(0x0647); // ه
        break;
      case 0x0649: // ى
        buffer.writeCharCode(0x064A); // ي
        break;
      case 0x0640: // tatweel ـ
        break;
      default:
        // Drop Arabic vowel marks/diacritics (064B–0652) and superscript alef.
        if ((unit >= 0x064B && unit <= 0x0652) || unit == 0x0670) break;
        buffer.writeCharCode(unit);
    }
  }
  return buffer.toString().toLowerCase();
}

/// Returns true when [haystack] contains [query] after Arabic normalization.
bool arabicSearchMatches(String haystack, String query) {
  final String normalizedQuery = normalizeArabicForSearch(query);
  if (normalizedQuery.isEmpty) return true;
  return normalizeArabicForSearch(haystack).contains(normalizedQuery);
}
