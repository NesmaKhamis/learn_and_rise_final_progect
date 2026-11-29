import '../../../../core/imports/common_imports.dart';

/// [itemCount] موجود للمحافظة على التوافق مع الملفات الأخرى.
/// [imagePath] هو المسار الديناميكي الذي يأتي من الفايربيز لكل سؤال.
Widget buildGameCard({int itemCount = 1, String? imagePath}) {
  return Container(
    // الـ Key هنا يخبر فلاتر بإعادة بناء الحاوية عند تغير المسار
    key: ValueKey(imagePath),
    margin: EdgeInsets.symmetric(horizontal: 20.w),
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
    width: double.infinity,
    decoration: BoxDecoration(
      color: AppColors.ghostWhite3,
      borderRadius: BorderRadius.circular(30.r),
      boxShadow: [
        BoxShadow(
          color: AppColors.archColor.withValues(alpha: 0.4),
          blurRadius: 16.r,
          offset: Offset(0, 6.h),
        ),
      ],
    ),
    child: Center(
      child: _buildDynamicImage(imagePath),
    ),
  );
}

/// دالة بناء الصورة مع معالجة الخطأ والتحقق من المسار
Widget _buildDynamicImage(String? path) {
  if (path != null && path.isNotEmpty) {
    return Image.asset(
      path,
      // استخدمنا Key للصورة أيضاً لضمان التحديث اللحظي
      key: ValueKey(path),
      height: 200.h,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // في حال فشل تحميل المسار من الفايربيز، يعرض صورة القلم
        return Image.asset(
          'assets/images/7pen.png',
          height: 200.h,
          fit: BoxFit.contain,
        );
      },
    );
  }

  // الحالة الافتراضية إذا كان المسار Null أو فارغ
  return Image.asset(
    'assets/images/7pen.png',
    height: 200.h,
    fit: BoxFit.contain,
  );
}