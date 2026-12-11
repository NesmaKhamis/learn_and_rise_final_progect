import '../../../../core/imports/common_imports.dart';
import '../../../../core/theme/app_spacing.dart';

Widget buildChallengeCard({
  required String title,
  required String subtitle,
  required int stars,
  required String points,
  required Color borderColor,
}) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: AppSpacing.xs),
    padding: EdgeInsets.fromLTRB(20.w, 16.h, 16.w, 15.h),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(25.r),
      border: Border(bottom: BorderSide(color: borderColor, width: 5)),
      boxShadow: [
        BoxShadow(
          color: borderColor.withValues(alpha: 0.2),
          blurRadius: 12.r,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Row(
      children: [
        Column(
          children: [
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  Icons.star_rounded,
                  size: 22.sp,
                  color: index < stars
                      ? AppColors.orange11
                      : AppColors.ghostWhite4,
                );
              }),
            ),
            AppSizes.h16,
            Container(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.orange11,
                borderRadius: BorderRadius.circular(19.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.orange11.withValues(alpha: 0.4),
                    blurRadius: 8.r,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  PrimaryText(
                    'ابدأ الان',
                    color: AppColors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16.sp,
                  ),
                  AppSizes.w6,
                  Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.white,
                    size: 22.sp,
                  ),
                ],
              ),
            ),
          ],
        ),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryText(
                title,
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.black,
                heightText: 1.0,
              ),
              AppSizes.h2,
              PrimaryText(
                subtitle,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
                heightText: 1.0,
              ),
              AppSizes.h8,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryText(
                    points,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColors.yellow4,
                    heightText: 1.0,
                  ),
                  Icon(
                    Icons.star_rounded,
                    color: AppColors.yellow4,
                    size: 20.sp,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
