import '../../../../core/imports/common_imports.dart';

class WelcomeBannerFixed extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final Color backgroundColor;
  final Color circleColor;
  final double? imageSize;
  final Color textColor;

  const WelcomeBannerFixed({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    this.backgroundColor = AppColors.green3,
    this.circleColor = AppColors.green4,
    this.imageSize,
    this.textColor = Colors.white, required bool isSubjectView,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [

          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: double.infinity,
              height: 135.h,
              margin: EdgeInsets.only(left: 45.w, right: 10.w, bottom: 40.h, top: 20.h),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(40.r),
              ),
              child: Padding(
                padding: EdgeInsets.only(right: 25.w, left: 30.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PrimaryText(
                      title,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      textAlign: TextAlign.start,
                    ),
                    AppSizes.h10,
                    PrimaryText(
                      subtitle,
                      textAlign: TextAlign.start,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: textColor.withValues(alpha: 0.85),
                      heightText: 1.2.h,
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            left: -5.w,
            bottom: 0,
            child: SizedBox(
              width: 160.r,
              height: 180.h,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 155.r,
                    height: 155.r,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                  ),

                  Positioned(
                    bottom: 10.h,
                    child: Container(
                      width: 135.r,
                      height: 135.r,
                      decoration: BoxDecoration(
                        color: circleColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  Positioned(
                    bottom: 15.h,
                    child: Image.asset(
                      imagePath,
                      height: imageSize ?? 150.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}