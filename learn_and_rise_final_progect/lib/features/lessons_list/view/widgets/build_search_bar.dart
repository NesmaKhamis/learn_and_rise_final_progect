import '../../../../core/imports/common_imports.dart';

Widget buildSearchBar() {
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
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: 'ابحث عن درس...',
        hintStyle: TextStyle(
          color: AppColors.gray,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(Icons.search, color: AppColors.orange3, size: 24.sp),
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
      ),
    ),
  );
}