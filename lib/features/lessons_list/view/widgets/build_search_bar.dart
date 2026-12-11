import '../../../../core/imports/common_imports.dart';

/// Normalizes Arabic text for forgiving search matching: strips diacritics,
/// unifies alef forms (أ إ آ → ا), alef-maqsura (ى → ي), teh-marbuta
/// (ة → ه), lowercases Latin, and collapses whitespace.
String normalizeLessonSearchText(String input) {
  String text = input.toLowerCase();
  text = text.replaceAll(RegExp(r'[\u064B-\u0652\u0670]'), '');
  text = text.replaceAll(RegExp(r'[أإآ]'), 'ا');
  text = text.replaceAll('ى', 'ي').replaceAll('ة', 'ه');
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// True when every query token appears in at least one of [fields]
/// (all compared after [normalizeLessonSearchText]). An empty query
/// matches everything.
bool matchesLessonQuery(String query, Iterable<String> fields) {
  final String normalizedQuery = normalizeLessonSearchText(query);
  if (normalizedQuery.isEmpty) return true;

  final List<String> haystacks = fields.map(normalizeLessonSearchText).toList();
  return normalizedQuery
      .split(' ')
      .every(
        (String token) =>
            token.isEmpty ||
            haystacks.any((String field) => field.contains(token)),
      );
}

/// Lesson search field. When [controller]/[onChanged] are provided it
/// filters live; [showClear]/[onClear] render a reset (×) button.
Widget buildSearchBar({
  TextEditingController? controller,
  ValueChanged<String>? onChanged,
  bool showClear = false,
  VoidCallback? onClear,
}) {
  return Container(
    height: 50.h,
    padding: EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(15.r),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.03),
          blurRadius: 10.r,
          offset: Offset(0, 4.h),
        ),
      ],
    ),
    child: TextField(
      controller: controller,
      onChanged: onChanged,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: 'ابحث عن درس...',
        hintStyle: TextStyle(
          color: AppColors.gray,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(Icons.search, color: AppColors.blue3, size: 24.sp),
        suffixIcon: showClear
            ? IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.gray3,
                  size: 20.sp,
                ),
                tooltip: 'مسح البحث',
                onPressed: onClear,
              )
            : null,
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
      ),
    ),
  );
}
