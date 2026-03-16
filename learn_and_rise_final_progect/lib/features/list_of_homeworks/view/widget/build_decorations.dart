import '../../../../core/imports/common_imports.dart';

Widget buildDecorations() {
  return Stack(
    children: [
      Positioned(
        top: 10.h,
        left: 60.w,
        child: Icon(Icons.cloud_rounded, size: 75, color: AppColors.yellow2),
      ),
      Positioned(
        bottom: 40.h,
        left: 30.w,
        child: Transform.rotate(
          angle: -0.2,
          child: Icon(Icons.extension_rounded, size: 55, color: AppColors.yellow2),
        ),
      ),

      Positioned(
        top: 100,
        right: 30,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Icon(Icons.star_rounded, color:AppColors.yellow2, size: 55),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: AppColors.yellow2, size: 24),
                AppSizes.w5,
                const Icon(Icons.star_rounded, color:AppColors.yellow2, size: 28),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}