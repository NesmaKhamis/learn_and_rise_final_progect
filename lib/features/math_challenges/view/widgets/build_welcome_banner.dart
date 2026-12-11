import '../../../../core/imports/common_imports.dart';
import '../../../../data/services/app_progress_service.dart';

Widget buildWelcomeBanner() {
  return Container(
    margin: EdgeInsets.zero,
    height: 120.h,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 85.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(25.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.brown.withValues(alpha: 0.8),
                  blurRadius: 15.r,
                  offset: const Offset(0, 9),
                ),
              ],
            ),
            padding: EdgeInsets.only(right: 20.w),
            alignment: Alignment.centerRight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                PrimaryText(
                  'مرحبا ${AppProgressService.instance.activeStudentDisplayName} !',
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.brown1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                PrimaryText(
                  'مستعد لتحدي اليوم؟',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.normal,
                  color: AppColors.black,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: -5.w,
          top: 0,
          child: Image.asset(
            AppImagesConstants.kidsRunning,
            height: 144.h,
            fit: BoxFit.contain,
          ),
        ),
      ],
    ),
  );
}
