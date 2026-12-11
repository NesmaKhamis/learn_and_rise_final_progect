import '../../../../core/imports/common_imports.dart';

Widget buildSectionHeader({int totalLessons = 0}) {
  return Row(
    children: [
      PrimaryText(
        'الدروس المتاحة',
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.gray6,
      ),
      AppSizes.h10,
      Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: AppColors.ghostWhite3,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: PrimaryText(
          '$totalLessons درس',
          color: AppColors.orange4,
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
