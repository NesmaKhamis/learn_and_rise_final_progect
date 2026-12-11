import '../../../../core/imports/common_imports.dart';

class LessonCard extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;
  final String? videoUrl;

  /// Tapping the whole card (opens the lesson detail).
  final VoidCallback? onTap;

  /// Tapping «مشاهدة الشرح» (opens the in-app video player). Falls back to
  /// [onTap] when not provided.
  final VoidCallback? onWatchTap;

  const LessonCard({
    super.key,
    required this.title,
    required this.description,
    required this.imagePath,
    this.videoUrl,
    this.onTap,
    this.onWatchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24.r),
        child: Padding(
          padding: EdgeInsets.all(16.r),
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

                    // Opens the in-app lesson video player.
                    InkWell(
                      onTap: onWatchTap ?? onTap,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.green,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.play_circle_fill,
                              color: AppColors.white,
                              size: 16.sp,
                            ),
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
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16.w),
              Image.asset(
                imagePath,
                width: 80.w,
                height: 80.h,
                errorBuilder:
                    (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) => Icon(
                      Icons.auto_stories_rounded,
                      size: 56.sp,
                      color: AppColors.orange3,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
