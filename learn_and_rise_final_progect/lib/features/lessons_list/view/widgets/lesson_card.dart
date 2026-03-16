import '../../../../core/imports/common_imports.dart';

class LessonCard extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;

  const LessonCard({
    super.key,
    required this.title,
    required this.description,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PrimaryText(
                  title,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.orange3,

                ),
                AppSizes.h5,
                PrimaryText(
                  'هيا يا أبطال لنبدأ التعلم',

                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.gray6,
                ),
                AppSizes.h5,
                PrimaryText(
                  description,
                    fontSize: 12.sp,
                    color: AppColors.gray2,
                    heightText: 1.4,
                ),
                AppSizes.h10,
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_circle_fill, color: AppColors.white, size: 16.sp),
                      AppSizes.h10,
                      PrimaryText(
                        'مشاهدة الشرح',
                          color: AppColors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,

                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          Image.asset(imagePath, width: 80.w, height: 80.h),

        ],
      ),
    );
  }
}