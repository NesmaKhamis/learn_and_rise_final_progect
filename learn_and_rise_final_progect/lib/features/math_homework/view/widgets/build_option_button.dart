import '../../../../core/imports/common_imports.dart';

Widget buildOptionButton(String text) {
  return Container(
    width: 100.w,
    height: 95.h,
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(28.r),
      border: Border.all(color: AppColors.ghostWhite4, width: 1.5),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 15.r,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    alignment: Alignment.center,
    child: PrimaryText(
      text,
      fontSize: 35.sp,
      fontWeight: FontWeight.w900,
      color: AppColors.black,
    ),
  );
}